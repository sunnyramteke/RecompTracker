import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/data/timeline_queries.dart';
import 'package:recomp_tracker/engine/day_timeline.dart';
import 'package:recomp_tracker/engine/nutrition.dart';
import 'package:recomp_tracker/features/today/today_snapshot.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

// Runs the real engine (US-42) through loadTodaySnapshot, as the home widget does.
void main() {
  final plan = parsePlan(File('test/fixtures/plan.json').readAsStringSync());

  test('loadTodaySnapshot reads rings and marks from the database', () async {
    final db = AppDatabase(NativeDatabase.memory());
    const date = '2026-12-21';
    await db.putMeal(date, 'lunch', const MealLogCompanion(eaten: Value(true)));
    await db.upsertDaily(
      date,
      const DailyLogCompanion(steps: Value(4200), waterL: Value(1.5)),
    );
    await db.markTimeline(date, 'walk:14:00', TimelineMark.done);

    final s = await loadTodaySnapshot(
      db,
      plan,
      DateTime.parse('2026-12-21T12:00:00+05:30'),
    );
    final t = resolveToday(plan, parseDate(date), const TodayRows());
    expect(
      s.protein.value,
      t.menu.firstWhere((m) => m.slot == 'lunch').macros.proteinG,
    );
    expect(s.protein.target, nutritionTargetFor(plan, 3).proteinG.min);
    expect((s.steps.value, s.water.value), (4200, 1.5));
    expect(
      s.timeline.firstWhere((i) => i.key == 'meal:lunch').status,
      TimelineStatus.done,
    );
    await db.close();
  });

  test('cold load with 90 days of logs is well under 500 ms', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final start = parseDate('2026-09-22');
    for (var d = 0; d < 90; d++) {
      final date = dateKey(start.add(Duration(days: d)));
      await db.upsertDaily(
        date,
        DailyLogCompanion(steps: Value(5000 + d), waterL: const Value(2.5)),
      );
      await db.putMeal(
        date,
        'lunch',
        const MealLogCompanion(eaten: Value(true)),
      );
      await db.markTimeline(date, 'walk:14:00', TimelineMark.done);
    }
    final sw = Stopwatch()..start();
    await loadTodaySnapshot(
      db,
      plan,
      DateTime.parse('2026-12-21T12:00:00+05:30'),
    );
    sw.stop();
    // Headless JIT proxy for the on-device profile-build check (US-57).
    expect(sw.elapsedMilliseconds, lessThan(500));
    // ignore: avoid_print
    print(
      'loadTodaySnapshot with 90 days of logs: ${sw.elapsedMilliseconds} ms',
    );
    await db.close();
  });
}
