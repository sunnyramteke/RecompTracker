import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/range.dart';
import 'package:recomp_tracker/plan/plan_loader.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

final fixture = File('test/fixtures/plan.json').readAsStringSync();

/// The fixture with [edit] applied to its decoded JSON, re-encoded.
String edited(void Function(Map<String, dynamic> json) edit) {
  final json = jsonDecode(fixture) as Map<String, dynamic>;
  edit(json);
  return jsonEncode(json);
}

Matcher throwsPlanError(String fragment) => throwsA(
  isA<PlanException>().having(
    (e) => e.errors.join('\n'),
    'errors',
    contains(fragment),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Range', () {
    test('scalar, pair and rpe string', () {
      expect(Range.fromJson(5), const Range(5, 5));
      expect(Range.fromJson([5, 8]), const Range(5, 8));
      expect(Range.fromJson('7-8'), const Range(7, 8));
      expect(Range.fromJson('7'), const Range(7, 7));
      expect(Range.fromJson(3.0).toString(), '3');
      expect(const Range(1900, 1950).toString(), '1900–1950');
    });

    test('rejects other shapes', () {
      for (final bad in [
        <int>[],
        [1, 2, 3],
        'easy',
        true,
      ]) {
        expect(
          () => Range.fromJson(bad),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });
  });

  group('validation', () {
    test('fixture is valid and matches the bundled asset', () {
      expect(parsePlan(fixture).meta.version, 4);
      expect(File('assets/plan/plan.json').readAsStringSync(), fixture);
    });

    test('exercise defaults and AMRAP/rpe', () {
      final p = parsePlan(fixture);
      final circuit = p.workouts['P1_UPPER_CIRCUIT']!.exercises;
      expect(
        (circuit[0].isAmrap, circuit[0].perSide, circuit[1].substitutes.length),
        (true, false, 0),
      );
      expect(p.workouts['P1_FBA']!.exercises.first.rpeRange, const Range(7, 8));
    });

    test(
      'not JSON',
      () => expect(() => parsePlan('{'), throwsPlanError('Does not parse')),
    );

    test(
      'missing required key',
      () => expect(
        () => parsePlan(edited((j) => j.remove('workouts'))),
        throwsPlanError('Does not parse'),
      ),
    );

    test(
      'unknown workout id in schedule',
      () => expect(
        () => parsePlan(
          edited((j) => j['schedule']['1']['Mon'] = 'P1_FBA|P1_FBZ'),
        ),
        throwsPlanError('unknown token "P1_FBZ"'),
      ),
    );

    test(
      'unknown food id in mealPlan',
      () => expect(
        () => parsePlan(
          edited((j) => (j['mealPlan']['Tue']['bf'] as List).add('pizza')),
        ),
        throwsPlanError('unknown food "pizza"'),
      ),
    );

    test(
      'mealPlanTotals off by more than 1',
      () => expect(
        () =>
            parsePlan(edited((j) => j['mealPlanTotals']['Wed']['kcal'] = 1925)),
        throwsPlanError('mealPlanTotals[Wed].kcal'),
      ),
    );

    test(
      'nutrition targets must cover every week',
      () => expect(
        () => parsePlan(
          edited((j) => (j['nutritionTargets'] as List).removeLast()),
        ),
        throwsPlanError('nutritionTargets: no entry for week 31'),
      ),
    );
  });

  group('loader', () {
    late Directory docs;
    setUp(() => docs = Directory.systemTemp.createTempSync('plan_test'));
    tearDown(() => docs.deleteSync(recursive: true));

    test('uses the bundled asset when no import exists', () async {
      expect((await loadPlan(docs, rootBundle)).meta.version, 4);
    });

    test('documents-folder plan.json wins', () async {
      File('${docs.path}/plan.json')
          .writeAsStringSync(edited((j) => j['meta']['version'] = 5));
      expect((await loadPlan(docs, rootBundle)).meta.version, 5);
    });

    test('import rejects same or older version and leaves no file', () async {
      await expectLater(
        importPlan(docs, fixture, 4),
        throwsPlanError('not newer than the current 4'),
      );
      expect(File('${docs.path}/plan.json').existsSync(), isFalse);
    });

    test('import rejects an invalid plan', () async {
      final bad = edited((j) {
        j['meta']['version'] = 5;
        j['schedule']['1']['Mon'] = 'P1_FBZ';
      });
      await expectLater(
        importPlan(docs, bad, 4),
        throwsPlanError('unknown token "P1_FBZ"'),
      );
    });

    test('import saves a newer valid plan, which then loads', () async {
      final newer = edited((j) => j['meta']['version'] = 5);
      expect((await importPlan(docs, newer, 4)).meta.version, 5);
      expect((await loadPlan(docs, rootBundle)).meta.version, 5);
    });

    test('an invalid imported plan fails loudly', () async {
      File('${docs.path}/plan.json').writeAsStringSync('nope');
      expect(loadPlan(docs, rootBundle), throwsA(isA<PlanException>()));
    });
  });
}
