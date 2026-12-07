import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/data/database.dart';
import 'package:recomp_tracker/data/shopping_queries.dart';
import 'package:recomp_tracker/engine/shopping.dart';

final period = ShoppingPeriod(
  type: PeriodType.week,
  start: DateTime.utc(2026, 12, 13),
  end: DateTime.utc(2026, 12, 19),
  startWeek: 2,
  weeks: 1,
);

ShopLine line(String id, num qty, String text) => ShopLine(
  ingredientId: id,
  name: id,
  category: 'produce',
  section: ShopSection.buyNow,
  qtyNeeded: qty,
  qtyToBuy: qty,
  displayText: text,
);

final today = DateTime.utc(2026, 12, 13);

Future<StoredShopList> latest(AppDatabase db) async =>
    (await db.watchShoppingList(PeriodType.week, today).first)!;

Future<int> save(AppDatabase db, List<ShopLine> lines) => db.saveShoppingList(
  ShopList(period: period, lines: lines),
  settings: const ShoppingSettings(),
  createdAt: DateTime.utc(2026, 12, 13, 2),
);

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('save, tick, tick survives re-open', () async {
    await save(db, [line('onion', 1250, '1.25 kg'), line('egg', 24, '2 × 12')]);
    final s = await latest(db);
    expect(s.items.map((i) => i.ingredientId), ['onion', 'egg']);
    await db.setShoppingTicked(s.items.first.id, true);
    expect((await latest(db)).items.first.ticked, isTrue);
    expect(
      await db.watchShoppingList(PeriodType.twoWeeks, today).first,
      isNull,
    );
    // The period has ended.
    expect(
      await db
          .watchShoppingList(PeriodType.week, DateTime.utc(2026, 12, 20))
          .first,
      isNull,
    );
  });

  test(
    'regenerate keeps ticks of unchanged items, drops changed ones',
    () async {
      await save(db, [
        line('onion', 1250, '1.25 kg'),
        line('egg', 24, '2 × 12'),
        line('milk', 2000, '2 × 1 L'),
      ]);
      final first = await latest(db);
      for (final i in first.items) {
        await db.setShoppingTicked(i.id, true);
      }
      await db.addRunningLow(first.list.id, 'turmeric');
      await db.addRunningLow(first.list.id, 'turmeric'); // once only
      await save(db, [
        line('onion', 1250, '1.25 kg'),
        line('egg', 30, '1 × 30'),
        line('milk', 2000, '2 × 1 L'),
      ]);
      final s = await latest(db);
      expect(s.list.id, isNot(first.list.id));
      expect(await db.select(db.shoppingList).get(), hasLength(1));
      expect(
        {for (final i in s.items) i.ingredientId: i.ticked},
        {'onion': true, 'egg': false, 'milk': true, 'turmeric': false},
      );
      expect(s.items.last.displayText, runningLow);
    },
  );

  test(
    'have at home: valid until the end of the period, cleared when empty',
    () async {
      await db.putHave('paneer', haveEnough: true, until: period.end);
      await db.putHave('rice', haveEnough: false, qty: 500, until: period.end);
      var marks = await db.haveMarks(today);
      expect(marks['paneer']!.haveEnough, isTrue);
      expect(marks['rice']!.qty, 500);
      final row = await (db.select(
        db.shoppingHave,
      )..where((t) => t.ingredientId.equals('paneer'))).getSingle();
      expect(row.validUntil, '2026-12-19');
      expect(await db.haveMarks(DateTime.utc(2026, 12, 20)), isEmpty);
      await db.putHave('paneer', haveEnough: false, until: period.end);
      marks = await db.haveMarks(today);
      expect(marks.keys, ['rice']);
    },
  );
}
