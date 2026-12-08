import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/engine/shopping.dart';

import 'shopping_golden_test.dart' show plan, recipes, weeksPeriod;

List<int> sizes(String id) => recipes.ingredients[id]!.packSizes!;
String packs(num qty, String id) =>
    bestPacks(qty, sizes(id)).map((p) => '${p.count}x${p.size}').join('+');

ShopList build(
  int start,
  int weeks, {
  ShoppingSettings settings = const ShoppingSettings(),
  Map<String, HaveMark> have = const {},
}) => buildShoppingList(
  plan,
  recipes,
  weeksPeriod(start, weeks),
  settings: settings,
  have: have,
);

ShopLine? find(ShopList l, String id) =>
    l.lines.where((x) => x.ingredientId == id).firstOrNull;

void main() {
  group('packs: least waste, then fewest packs', () {
    test('eggs 20 / 40 / 7', () {
      expect(packs(20, 'egg'), '2x12');
      expect(packs(40, 'egg'), '1x12+1x30');
      expect(packs(7, 'egg'), '1x12'); // 2 × 6 wastes the same with more packs
    });
    test('milk 1.7 L, hung curd 500 g', () {
      expect(packs(1700, 'milk'), '2x1000');
      expect(packs(500, 'hung_curd'), '1x100+1x400');
    });
  });

  test('formatQty follows the reference', () {
    expect(formatQty(1220, 'g'), '1.22 kg');
    expect(formatQty(5000, 'g'), '5 kg');
    expect(formatQty(1700, 'ml'), '1.70 L');
    expect(formatQty(2.5, 'g'), '2 g'); // Python rounds halves to even
    expect(formatQty(8.3, 'pc'), '9 pc');
  });

  test('spices only under pantry check, with no pack maths', () {
    for (final weeks in [1, 2, 4]) {
      for (final l in build(1, weeks).lines) {
        final spice = l.category == 'spices';
        expect(l.section == ShopSection.pantry, spice, reason: l.name);
        if (spice) {
          expect(l.qtyToBuy, 0);
          expect(l.displayText, isNot(contains('×')));
        }
      }
    }
  });

  test('lines sorted by section, then shop-section order', () {
    final lines = build(1, 4).lines;
    const order = [
      'produce', 'fruit', 'meat_fish', 'eggs', 'dairy_fresh', 'bakery', //
      'grains', 'pulses', 'nuts', 'oils', 'pantry', 'supplements', 'spices',
    ];
    for (var i = 1; i < lines.length; i++) {
      final a = lines[i - 1], b = lines[i];
      final s = a.section.index.compareTo(b.section.index);
      expect(s <= 0, isTrue);
      if (s == 0) {
        expect(
          order.indexOf(a.category) <= order.indexOf(b.category),
          isTrue,
          reason: '${a.name} before ${b.name}',
        );
      }
    }
    expect(shopSectionLabel('dairy_fresh'), 'Dairy & fresh');
    expect(shopSectionLabel('spices'), 'Spices (pantry check)');
  });

  test('freezer moves chicken and fish to 2-week top-ups in month mode', () {
    for (final id in ['chicken_breast', 'fish']) {
      expect(find(build(1, 4), id)!.section, ShopSection.topup1w);
      final frozen = find(
        build(1, 4, settings: const ShoppingSettings(freezer: true)),
        id,
      )!;
      expect(frozen.section, ShopSection.topup2w);
      expect(frozen.blocks, hasLength(2));
    }
    expect(
      find(
        build(1, 4, settings: const ShoppingSettings(freezer: true)),
        'chicken_breast',
      )!.qtyNeeded,
      closeTo(1440, 1e-6),
    );
  });

  test(
    'home-made curd: hung curd and curd go, milk rises by 2×hung + curd',
    () {
      final base = build(1, 1);
      final home = build(
        1,
        1,
        settings: const ShoppingSettings(homeCurd: true),
      );
      expect(find(home, 'hung_curd'), isNull);
      expect(find(home, 'curd'), isNull);
      final expected =
          find(base, 'milk')!.qtyNeeded +
          2 * find(base, 'hung_curd')!.qtyNeeded +
          find(base, 'curd')!.qtyNeeded;
      expect(find(home, 'milk')!.qtyNeeded, closeTo(expected, 1e-6));
      expect(
        find(home, 'milk')!.usedIn.keys,
        containsAll(find(base, 'hung_curd')!.usedIn.keys),
      );
    },
  );

  test('people count multiplies the need', () {
    expect(
      find(
        build(1, 1, settings: const ShoppingSettings(people: 3)),
        'egg',
      )!.qtyNeeded,
      60,
    );
  });

  group('have at home', () {
    test('have enough removes the item', () {
      final l = build(1, 1, have: {'egg': const HaveMark(haveEnough: true)});
      expect(find(l, 'egg'), isNull);
    });
    test('an amount reduces the need before rounding', () {
      final egg = find(
        build(1, 1, have: {'egg': const HaveMark(qty: 10)}),
        'egg',
      )!;
      expect(egg.qtyNeeded, 10);
      expect(egg.displayText, '1 × 12 pc');
      expect(
        find(build(1, 1, have: {'egg': const HaveMark(qty: 25)}), 'egg'),
        isNull,
      );
    });
    test('top-ups use what is at home in the first blocks', () {
      final chicken = find(
        build(1, 4, have: {'chicken_breast': const HaveMark(qty: 720)}),
        'chicken_breast',
      )!;
      expect(chicken.blocks.map((b) => b.qtyNeeded), [0, 720, 720, 720]);
      expect(chicken.qtyToBuy, 0);
      expect(
        chicken.displayText,
        'wk 1: none · wk 2: 750 g loose · '
        'wk 3: 750 g loose · wk 4: 750 g loose',
      );
    });
  });

  test('used in: food name → weekdays', () {
    final used = find(build(1, 1), 'chicken_breast')!.usedIn;
    final days = used.values.expand((d) => d).toSet();
    expect(days, containsAll(['Mon', 'Wed', 'Thu', 'Sat', 'Sun']));
    expect(days.every(weekdayShort.contains), isTrue);
    expect(
      used.keys.first,
      isNot(startsWith('chicken1')),
    ); // plan food names, not ids
  });

  group('shoppingPeriod', () {
    final mon = DateTime.utc(2026, 12, 7); // week 1, day 1

    test(
      'next Sunday on or after today; a Sunday shop covers the next plan week',
      () {
        final p = shoppingPeriod(plan, mon, PeriodType.week);
        expect(p.start, DateTime.utc(2026, 12, 13));
        expect(p.end, DateTime.utc(2026, 12, 19));
        expect((p.startWeek, p.weeks), (2, 1));
        final same = shoppingPeriod(
          plan,
          DateTime.utc(2026, 12, 13),
          PeriodType.twoWeeks,
        );
        expect(same.start, DateTime.utc(2026, 12, 13));
        expect(same.end, DateTime.utc(2026, 12, 26));
        expect((same.startWeek, same.weeks), (2, 2));
      },
    );

    test('Monday shopping day starts in the current plan week', () {
      final p = shoppingPeriod(
        plan,
        mon,
        PeriodType.month,
        settings: const ShoppingSettings(shoppingWeekday: DateTime.monday),
      );
      expect(p.start, mon);
      expect(p.end, DateTime.utc(2027, 1, 3));
      expect((p.startWeek, p.weeks), (1, 4));
    });

    test('before the plan starts the list covers week 1', () {
      final p = shoppingPeriod(
        plan,
        DateTime.utc(2026, 11, 20),
        PeriodType.week,
      );
      expect(p.start, DateTime.utc(2026, 11, 22));
      expect(p.startWeek, 1);
    });

    test(
      'calendar month: same date next month, last week pro-rated by days',
      () {
        final p = shoppingPeriod(plan, mon, PeriodType.calendarMonth);
        expect(p.start, DateTime.utc(2026, 12, 13));
        expect(p.end, DateTime.utc(2027, 1, 12)); // 31 days
        expect((p.startWeek, p.weeks), (2, 5));
        final whey = find(buildShoppingList(plan, recipes, p), 'whey')!;
        expect(whey.qtyNeeded, closeTo(180 * (4 + 3 / 7), 1e-6));
        final chicken = find(
          buildShoppingList(plan, recipes, p),
          'chicken_breast',
        )!;
        expect(chicken.blocks.last.qtyNeeded, closeTo(720 * 3 / 7, 1e-6));

        final feb = shoppingPeriod(
          plan,
          DateTime.utc(2027, 1, 31),
          PeriodType.calendarMonth,
        );
        expect(feb.end, DateTime.utc(2027, 2, 27));
        expect(feb.weeks, 4);
      },
    );
  });
}
