import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/engine/shopping.dart';
import 'package:recomp_tracker/plan/plan_parser.dart';

// Golden tests: the Dart port must print exactly what
// docs/phase2/reference/shopping_reference.py prints on the bundled data.
// Fixtures in test/fixtures/shopping/ are that script's output.

final plan = parsePlan(File('assets/plan/plan.json').readAsStringSync());
final recipes = Recipes.fromJson(
  jsonDecode(File('assets/content/recipes.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// A period covering plan weeks [startWeek]..[startWeek]+[weeks]-1.
ShoppingPeriod weeksPeriod(int startWeek, int weeks) {
  final start = plan.startDate.add(Duration(days: 7 * (startWeek - 1)));
  return ShoppingPeriod(
    type: switch (weeks) {
      1 => PeriodType.week,
      2 => PeriodType.twoWeeks,
      _ => PeriodType.month,
    },
    start: start,
    end: start.add(Duration(days: 7 * weeks - 1)),
    startWeek: startWeek,
    weeks: weeks,
  );
}

/// Our "2 × 12 pc + 1 × 30 pc" (largest first) as the reference prints it.
String refPacks(String text) =>
    text.split(' + ').reversed.join(' + ').replaceAll(' × ', ' x ');

/// Renders [list] in the reference script's text format.
String toReference(ShopList list) {
  const flag = '  <-- low use: consider swapping';
  final p = list.period;
  String unit(ShopLine l) => recipes.ingredients[l.ingredientId]!.unit;
  int byCatName(ShopLine a, ShopLine b) {
    final c = a.category.compareTo(b.category);
    return c != 0 ? c : a.name.compareTo(b.name);
  }

  List<ShopLine> of(bool Function(ShopSection) test) =>
      list.lines.where((l) => test(l.section)).toList()..sort(byCatName);
  final buyNow = of((s) => s == ShopSection.buyNow);
  final topups = of(
    (s) => s == ShopSection.topup1w || s == ShopSection.topup2w,
  );
  final pantry = of((s) => s == ShopSection.pantry);
  final out = [
    '# Weeks ${p.startWeek}-${p.startWeek + p.weeks - 1} (${p.weeks} wk)',
    '## Buy now',
    for (final l in buyNow)
      ' | ${l.category} ${l.name} ${formatQty(l.qtyNeeded, unit(l))} '
          '${refPacks(l.displayText)}${l.lowUse ? flag : ''}',
    if (topups.isNotEmpty) '## Fresh top-ups',
    for (final l in topups)
      () {
        final parts = [
          for (final b in l.blocks)
            b.qtyToBuy == 0
                ? 'none'
                : '${formatQty(b.qtyNeeded, unit(l))} -> ${refPacks(b.buyText)}',
        ];
        final every = l.section == ShopSection.topup1w ? 1 : 2;
        final text = parts.toSet().length == 1
            ? parts.first
            : [
                for (var i = 0; i < parts.length; i++)
                  'wk ${l.blocks[i].firstWeek}: ${parts[i]}',
              ].join('; ');
        return ' | ${l.category} ${l.name} every $every wk: $text'
            '${l.lowUse ? flag : ''}';
      }(),
    '## Spices / pantry check',
    pantry
        .map((l) => '${l.name} (${formatQty(l.qtyNeeded, unit(l))})')
        .join(', '),
  ];
  return out.join('\n');
}

String fixture(String name) =>
    File('test/fixtures/shopping/$name.txt')
        .readAsStringSync()
        .replaceAll('\r\n', '\n')
        .trimRight();

void main() {
  for (final (name, start, weeks, settings) in [
    ('week_1', 1, 1, const ShoppingSettings()),
    ('two_weeks', 1, 2, const ShoppingSettings()),
    ('four_weeks', 1, 4, const ShoppingSettings()),
    ('four_weeks_from_week_29', 29, 4, const ShoppingSettings()),
    (
      'four_weeks_p2_freezer_curd',
      1,
      4,
      const ShoppingSettings(people: 2, freezer: true, homeCurd: true),
    ),
  ]) {
    test('matches reference $name', () {
      final list = buildShoppingList(
        plan,
        recipes,
        weeksPeriod(start, weeks),
        settings: settings,
      );
      expect(toReference(list), fixture(name));
    });
  }

  group('03 golden values', () {
    ShopLine line(int weeks, String id, {int start = 1}) => buildShoppingList(
      plan,
      recipes,
      weeksPeriod(start, weeks),
    ).lines.singleWhere((l) => l.ingredientId == id);

    test('1 week', () {
      final chicken = line(1, 'chicken_breast');
      expect(chicken.qtyNeeded, closeTo(720, 1e-6));
      expect(chicken.displayText, '750 g loose');
      final onion = line(1, 'onion');
      expect(formatQty(onion.qtyNeeded, 'g'), '1.22 kg');
      expect(onion.displayText, '1.25 kg loose');
      expect(line(1, 'egg').qtyNeeded, 20);
      expect(line(1, 'egg').displayText, '2 × 12 pc');
      expect(line(1, 'milk').qtyNeeded, closeTo(1700, 1e-6));
      expect(line(1, 'milk').displayText, '2 × 1 L');
      expect(line(1, 'hung_curd').qtyNeeded, closeTo(500, 1e-6));
      expect(line(1, 'hung_curd').displayText, '1 × 400 g + 1 × 100 g');
      for (final (id, qty) in [('bread_ww', 2), ('paneer', 75)]) {
        final l = line(1, id);
        expect(l.qtyNeeded, closeTo(qty, 1e-6), reason: id);
        expect(l.lowUse, isTrue, reason: id);
      }
      expect(line(1, 'onion').lowUse || line(1, 'egg').lowUse, isFalse);
    });

    test('2 weeks', () {
      final eggs = line(2, 'egg');
      expect(eggs.section, ShopSection.buyNow);
      expect(eggs.qtyNeeded, 40);
      expect(eggs.displayText, '1 × 30 pc + 1 × 12 pc');
      final chicken = line(2, 'chicken_breast');
      expect(chicken.section, ShopSection.topup1w);
      expect(chicken.qtyNeeded, closeTo(720, 1e-6));
      expect(chicken.displayText, '750 g loose');
    });

    test('4 weeks', () {
      final onion = line(4, 'onion');
      expect(onion.section, ShopSection.buyNow);
      expect(formatQty(onion.qtyNeeded, 'g'), '4.88 kg');
      expect(onion.displayText, '5 kg loose');
      final eggs = line(4, 'egg');
      expect(eggs.section, ShopSection.topup2w);
      expect(eggs.qtyNeeded, 40);
      expect(eggs.displayText, '1 × 30 pc + 1 × 12 pc');
      expect(eggs.blocks.map((b) => b.qtyNeeded), [40, 40]);
      final whey = line(4, 'whey');
      expect(whey.section, ShopSection.buyNow);
      expect(whey.qtyNeeded, closeTo(720, 1e-6));
      expect(whey.displayText, '1 × 1 kg');
    });

    test('4 weeks from week 29: bananas only in 31–32, atta 2.28 kg', () {
      final banana = line(4, 'banana', start: 29);
      expect(banana.section, ShopSection.topup1w);
      expect(banana.blocks.map((b) => b.qtyNeeded), [0, 0, 7, 7]);
      expect(
        banana.displayText,
        'wk 29–30: none · wk 31: 7 pc loose · wk 32: 7 pc loose',
      );
      expect(banana.usedIn.values.single, hasLength(7));
      final atta = line(4, 'atta', start: 29);
      expect(formatQty(atta.qtyNeeded, 'g'), '2.28 kg');
      expect(atta.displayText, '3 × 1 kg');
    });
  });
}
