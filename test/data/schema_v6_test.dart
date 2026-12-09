import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/data/stop_card_queries.dart';
import 'package:recomp_tracker/data/timeline_queries.dart';

void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test(
    'v5 -> v6 keeps rows, adds empty dismissal table, null end_reason',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute('''
            CREATE TABLE workout_session (id INTEGER PRIMARY KEY AUTOINCREMENT,
              date TEXT NOT NULL, workout_id TEXT NOT NULL, phase INTEGER NOT NULL,
              week INTEGER NOT NULL, is_deload INTEGER NOT NULL DEFAULT 0,
              is_light_day INTEGER NOT NULL DEFAULT 0, started_at INTEGER NOT NULL,
              finished_at INTEGER, notes TEXT, energy INTEGER);
            INSERT INTO workout_session (date, workout_id, phase, week, started_at, finished_at, energy)
              VALUES ('2026-12-08', 'P0_LIGHT', 0, 1, 1796700000, 1796703000, 4);
            CREATE TABLE timeline_log (date TEXT NOT NULL, item_key TEXT NOT NULL,
              state TEXT NOT NULL, reason TEXT, snooze_until INTEGER,
              PRIMARY KEY (date, item_key));
            INSERT INTO timeline_log VALUES ('2026-12-08', 'weighin', 'done', NULL, NULL);
            PRAGMA user_version = 5;
          ''');
          },
        ),
      );
      addTearDown(db.close);
      final s = await db.select(db.workoutSession).getSingle();
      expect((s.workoutId, s.energy, s.endReason), ('P0_LIGHT', 4, null));
      expect((await db.timelineFor('2026-12-08')).single.itemKey, 'weighin');
      expect(await db.select(db.stopCardDismissal).get(), isEmpty);
    },
  );

  group('v6', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('stop card dismissal expires by date', () async {
      expect(await db.isStopCardDismissed('sleep', '2026-12-09'), isFalse);
      await db.dismissStopCard(
        'sleep',
        '2026-12-09',
        at: DateTime(2026, 12, 9, 8),
      );
      expect(await db.isStopCardDismissed('sleep', '2026-12-09'), isTrue);
      expect(await db.isStopCardDismissed('sleep', '2026-12-10'), isFalse);
      expect(await db.isStopCardDismissed('pain', '2026-12-09'), isFalse);
      final x = await db.exportAll();
      expect(x['stop_card_dismissal']!.single['trigger'], 'sleep');
    });

    test('end reason setter and stale auto-close', () async {
      final t = DateTime(2026, 12, 9, 8);
      final a = await db.startSession(
        WorkoutSessionCompanion.insert(
          date: '2026-12-09',
          workoutId: 'P0_LIGHT',
          phase: 0,
          week: 1,
          startedAt: t,
        ),
      );
      await db.setSessionEndReason(a, SessionEndReason.stopped);
      expect(
        (await db.select(db.workoutSession).getSingle()).endReason,
        'stopped',
      );
      final b = await db.startSession(
        WorkoutSessionCompanion.insert(
          date: '2026-12-09',
          workoutId: 'P0_LIGHT',
          phase: 0,
          week: 1,
          startedAt: t,
        ),
      );
      await db.closeStaleSessions(t.add(const Duration(hours: 5)));
      final rows = await db.select(db.workoutSession).get();
      expect(rows.firstWhere((r) => r.id == b).endReason, 'autoClosed');
    });

    test('snooze in 30 min multiples, capped at 180', () async {
      final p = DateTime(2026, 12, 9, 15);
      expect(
        await db.snoozeTimeline('2026-12-09', 'walk:1400', p),
        p.add(const Duration(minutes: 30)),
      );
      expect(
        await db.snoozeTimeline('2026-12-09', 'walk:1400', p, minutes: 60),
        p.add(const Duration(minutes: 90)),
      );
      await db.snoozeTimeline('2026-12-09', 'walk:1400', p, minutes: 90);
      expect(
        () => db.snoozeTimeline('2026-12-09', 'walk:1400', p),
        throwsStateError,
      );
      expect(
        () => db.snoozeTimeline('2026-12-09', 'x', p, minutes: 20),
        throwsArgumentError,
      );
    });

    test(
      'skip reason <= 80 chars, undo restores previous row or absence',
      () async {
        const d = '2026-12-09', k = 'meal:snack_pm';
        final before = await db.timelineRow(d, k);
        await db.skipTimeline(d, k, reason: '  Late meeting ');
        expect((await db.timelineRow(d, k))!.reason, 'Late meeting');
        await db.restoreTimeline(d, k, before);
        expect(await db.timelineRow(d, k), isNull);

        await db.markTimeline(d, k, TimelineMark.done);
        final prev = await db.timelineRow(d, k);
        await db.skipTimeline(d, k);
        await db.restoreTimeline(d, k, prev);
        expect((await db.timelineRow(d, k))!.state, 'done');
        expect(
          () => db.skipTimeline(d, k, reason: 'x' * 81),
          throwsArgumentError,
        );
        await db.skipTimeline(d, k, reason: 'x' * 80);
      },
    );
  });
}
