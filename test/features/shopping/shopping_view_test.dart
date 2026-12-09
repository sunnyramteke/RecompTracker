import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/app/providers.dart';
import 'package:recomp_tracker/content/content.dart';
import 'package:recomp_tracker/core/clock.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/data/shopping_queries.dart';
import 'package:recomp_tracker/engine/shopping.dart';
import 'package:recomp_tracker/features/shopping/shopping_providers.dart';
import 'package:recomp_tracker/features/shopping/shopping_screen.dart';
import 'package:recomp_tracker/features/shopping/shopping_view.dart';
import 'package:recomp_tracker/features/shopping/shopping_topup_card.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

final period = ShoppingPeriod(
  type: PeriodType.week,
  start: DateTime.utc(2026, 12, 13),
  end: DateTime.utc(2026, 12, 19),
  startWeek: 2,
  weeks: 1,
);

const labels = {'produce': 'Produce', 'dairy_fresh': 'Dairy & fresh'};

const ingredients = {
  'onion': Ingredient(
    id: 'onion',
    name: 'Onion (kanda)',
    category: 'produce',
    unit: 'g',
  ),
  'tomato': Ingredient(
    id: 'tomato',
    name: 'Tomato',
    category: 'produce',
    unit: 'g',
  ),
  'paneer': Ingredient(
    id: 'paneer',
    name: 'Paneer (cottage cheese, low fat)',
    category: 'dairy_fresh',
    unit: 'g',
  ),
  'chicken_breast': Ingredient(
    id: 'chicken_breast',
    name: 'Chicken breast, boneless',
    category: 'meat_fish',
    unit: 'g',
  ),
  'turmeric': Ingredient(
    id: 'turmeric',
    name: 'Turmeric',
    category: 'spices',
    unit: 'g',
  ),
};

ShopLine line(
  String id,
  ShopSection section,
  String text, {
  bool lowUse = false,
  Map<String, List<String>> usedIn = const {},
}) => ShopLine(
  ingredientId: id,
  name: ingredients[id]!.name,
  category: ingredients[id]!.category,
  section: section,
  qtyNeeded: 1,
  qtyToBuy: 1,
  displayText: text,
  lowUse: lowUse,
  usedIn: usedIn,
);

final built = ShopList(
  period: period,
  lines: [
    line(
      'onion',
      ShopSection.buyNow,
      '1.25 kg',
      usedIn: {
        'Chicken curry': ['Mon', 'Thu'],
      },
    ),
    line('tomato', ShopSection.buyNow, '1.5 kg'),
    line('paneer', ShopSection.buyNow, '1 × 200 g', lowUse: true),
    line(
      'chicken_breast',
      ShopSection.topup1w,
      'wk 29–30: 750 g loose · wk 31: 750 g loose · wk 32: 1 kg loose',
    ),
    line('turmeric', ShopSection.pantry, '35 g'),
  ],
);

Future<void> pump(
  WidgetTester tester,
  AppDatabase db, [
  Brightness b = Brightness.light,
]) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(
    () => db.saveShoppingList(
      built,
      settings: const ShoppingSettings(),
      createdAt: DateTime.utc(2026, 12, 13),
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(
          FixedClock(DateTime.parse('2026-12-13T07:00:00+05:30')),
        ),
        databaseProvider.overrideWithValue(db),
        shoppingBuildProvider.overrideWith((ref, _) async => built),
        shoppingPeriodProvider.overrideWith((ref, _) async => period),
        ingredientsProvider.overrideWith((ref) async => ingredients),
        shopLabelProvider.overrideWithValue((c) => labels[c] ?? 'Other'),
      ],
      child: MaterialApp(
        theme: buildTheme(b),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: const Scaffold(body: ShoppingView()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Vertical positions of the Produce rows, top to bottom.
List<String> produceOrder(WidgetTester tester) {
  final names = ['Onion (kanda)', 'Tomato'];
  return names..sort(
    (a, b) => tester
        .getTopLeft(find.text(a))
        .dy
        .compareTo(tester.getTopLeft(find.text(b)).dy),
  );
}

void main() {
  late AppDatabase db;
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });

  testWidgets('130% text: no overflow; sections, warning, top-up, pantry', (
    tester,
  ) async {
    await pump(tester, db);
    expect(find.text('Sun 13 – Sat 19 Dec · 5 items'), findsOneWidget);
    expect(find.text('BUY NOW'), findsOneWidget);
    expect(find.text('Produce'), findsOneWidget);
    expect(find.text('Dairy & fresh'), findsOneWidget);
    expect(find.text(lowUseWarning), findsOneWidget);
    await tester.scrollUntilVisible(find.text('PANTRY CHECK'), 200);
    expect(find.text('FRESH TOP-UP · EVERY WEEK'), findsOneWidget);
    expect(find.text('Chicken breast, boneless'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('tick moves the item down, struck through; long-press: Used in', (
    tester,
  ) async {
    await pump(tester, db);
    expect(produceOrder(tester), ['Onion (kanda)', 'Tomato']);
    await tester.tap(find.text('Onion (kanda)'));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(produceOrder(tester), ['Tomato', 'Onion (kanda)']);
    final style = tester.widget<Text>(find.text('Onion (kanda)')).style!;
    expect(style.decoration, TextDecoration.lineThrough);

    await tester.longPress(find.text('Onion (kanda)'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken curry (Mon, Thu)'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('paneer warning: icon + text; bread-free rows have none', (
    tester,
  ) async {
    await pump(tester, db);
    expect(find.text(lowUseWarning), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('tick survives restart; 1 wk chip stays selected', (
    tester,
  ) async {
    await pump(tester, db);
    await tester.tap(find.text('Onion (kanda)'));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 50)),
    );
    await unmount(tester);
    await pump(tester, db);
    expect(produceOrder(tester), ['Tomato', 'Onion (kanda)']);
    expect(find.text('1 ticked'), findsOneWidget);
    await unmount(tester);
  });

  for (final b in Brightness.values) {
    testWidgets('golden shopping ${b.name}', (tester) async {
      await pump(tester, db, b);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/shopping_${b.name}.png'),
      );
      await unmount(tester);
    });
  }

  test('share text: unticked items only, grouped by section', () {
    ShoppingItemData item(String id, String section, String text, bool t) =>
        ShoppingItemData(
          id: 0,
          listId: 1,
          ingredientId: id,
          section: section,
          qtyNeeded: 1,
          qtyToBuy: 1,
          displayText: text,
          lowUse: false,
          ticked: t,
        );
    final rows = shopRows(
      [
        item('onion', 'buyNow', '1.25 kg', false),
        item('tomato', 'buyNow', '1.5 kg', true),
        item('paneer', 'buyNow', '1 × 200 g', false),
        item('chicken_breast', 'topup1w', '750 g loose', false),
      ],
      ingredients,
      (c) => labels[c] ?? 'Other',
    );
    expect(
      shoppingShareText(period.start, period.end, rows),
      '🛒 Shopping 13–19 Dec\n'
      'PRODUCE\n'
      '- Onion (kanda) 1.25 kg\n'
      'DAIRY & FRESH\n'
      '- Paneer (cottage cheese, low fat) 1 × 200 g\n'
      'EVERY WEEK\n'
      '- Chicken breast, boneless 750 g loose',
    );
    expect(
      shortRange(DateTime.utc(2026, 12, 28), DateTime.utc(2027, 1, 3)),
      '28 Dec – 3 Jan',
    );
  });

  test('top-ups due: weekly always, 2-weekly in weeks 1 and 3', () {
    ShoppingItemData item(String section, bool t) => ShoppingItemData(
      id: 0,
      listId: 1,
      ingredientId: 'x',
      section: section,
      qtyNeeded: 1,
      qtyToBuy: 1,
      displayText: '',
      lowUse: false,
      ticked: t,
    );
    final items = [
      item('topup1w', false),
      item('topup1w', true),
      item('topup2w', false),
      item('buyNow', false),
    ];
    expect(topUpsDue('2026-12-13', items, DateTime.utc(2026, 12, 13)), 2);
    expect(topUpsDue('2026-12-13', items, DateTime.utc(2026, 12, 20)), 1);
    expect(topUpsDue('2026-12-13', items, DateTime.utc(2026, 12, 27)), 2);
  });
}

/// Drift closes stream queries on a zero timer: unmount and let it run.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}
