import 'dart:convert';

import 'package:drift/drift.dart';

import '../engine/shopping.dart';
import 'database.dart';

typedef StoredShopList = ({
  ShoppingListData list,
  List<ShoppingItemData> items,
});

/// A pantry item the user marked "running low" (03 A): a Buy now line with no quantity.
const runningLow = 'running low';

/// Shopping list storage (03 Storage).
extension ShoppingQueries on AppDatabase {
  /// Stores [built]. A stored list for the same type and dates is replaced:
  /// ticks carry over for lines whose qty_to_buy and display text are unchanged,
  /// and "running low" lines carry over as they are.
  Future<int> saveShoppingList(
    ShopList built, {
    required ShoppingSettings settings,
    required DateTime createdAt,
  }) => transaction(() async {
    final p = built.period;
    final old =
        await (select(shoppingList)..where(
              (t) =>
                  t.periodType.equals(p.type.name) &
                  t.startDate.equals(dateKey(p.start)) &
                  t.endDate.equals(dateKey(p.end)),
            ))
            .get();
    final oldItems = old.isEmpty
        ? const <ShoppingItemData>[]
        : await (select(
            shoppingItem,
          )..where((t) => t.listId.isIn(old.map((l) => l.id)))).get();
    final ticked = {
      for (final i in oldItems)
        if (i.ticked)
          '${i.ingredientId}|${i.section}|${i.qtyToBuy}|${i.displayText}',
    };
    for (final l in old) {
      await (delete(shoppingItem)..where((t) => t.listId.equals(l.id))).go();
      await (delete(shoppingList)..where((t) => t.id.equals(l.id))).go();
    }
    final id = await into(shoppingList).insert(
      ShoppingListCompanion.insert(
        createdAt: createdAt,
        periodType: p.type.name,
        startDate: dateKey(p.start),
        endDate: dateKey(p.end),
        settingsSnapshot: jsonEncode({
          'people': settings.people,
          'freezer': settings.freezer,
          'homeCurd': settings.homeCurd,
          'shoppingWeekday': settings.shoppingWeekday,
        }),
      ),
    );
    for (final l in built.lines) {
      await into(shoppingItem).insert(
        ShoppingItemCompanion.insert(
          listId: id,
          ingredientId: l.ingredientId,
          section: l.section.name,
          qtyNeeded: l.qtyNeeded.toDouble(),
          qtyToBuy: l.qtyToBuy.toDouble(),
          displayText: l.displayText,
          lowUse: Value(l.lowUse),
          ticked: Value(
            ticked.contains(
              '${l.ingredientId}|${l.section.name}|${l.qtyToBuy.toDouble()}|${l.displayText}',
            ),
          ),
        ),
      );
    }
    for (final i in oldItems.where((i) => i.displayText == runningLow)) {
      await into(shoppingItem).insert(
        i
            .toCompanion(false)
            .copyWith(id: const Value.absent(), listId: Value(id)),
      );
    }
    return id;
  });

  /// The newest list of [type] that has not ended on [today], with its items
  /// in stored (engine sort) order; null when there is none.
  Stream<StoredShopList?> watchShoppingList(PeriodType type, DateTime today) {
    final q =
        select(shoppingList).join([
            leftOuterJoin(
              shoppingItem,
              shoppingItem.listId.equalsExp(shoppingList.id),
            ),
          ])
          ..where(
            shoppingList.periodType.equals(type.name) &
                shoppingList.endDate.isBiggerOrEqualValue(dateKey(today)),
          )
          ..orderBy([
            OrderingTerm.desc(shoppingList.id),
            OrderingTerm.asc(shoppingItem.id),
          ]);
    return q.watch().map((rows) {
      if (rows.isEmpty) return null;
      final list = rows.first.readTable(shoppingList);
      return (
        list: list,
        items: [
          for (final r in rows)
            if (r.readTable(shoppingList).id == list.id)
              ?r.readTableOrNull(shoppingItem),
        ],
      );
    });
  }

  Future<void> setShoppingTicked(int itemId, bool ticked) =>
      (update(shoppingItem)..where((t) => t.id.equals(itemId))).write(
        ShoppingItemCompanion(ticked: Value(ticked)),
      );

  /// Adds [ingredientId] to Buy now as a "running low" line (once).
  Future<void> addRunningLow(int listId, String ingredientId) async {
    final exists =
        await (select(shoppingItem)..where(
              (t) =>
                  t.listId.equals(listId) &
                  t.ingredientId.equals(ingredientId) &
                  t.displayText.equals(runningLow),
            ))
            .getSingleOrNull();
    if (exists != null) return;
    await into(shoppingItem).insert(
      ShoppingItemCompanion.insert(
        listId: listId,
        ingredientId: ingredientId,
        section: ShopSection.buyNow.name,
        qtyNeeded: 0,
        qtyToBuy: 0,
        displayText: runningLow,
      ),
    );
  }

  /// "Have at home" marks still valid on [today].
  Stream<List<ShoppingHaveData>> watchHave(DateTime today) => (select(
    shoppingHave,
  )..where((t) => t.validUntil.isBiggerOrEqualValue(dateKey(today)))).watch();

  Future<Map<String, HaveMark>> haveMarks(DateTime today) async => {
    for (final h in await watchHave(today).first)
      h.ingredientId: HaveMark(haveEnough: h.haveEnough, qty: h.qty),
  };

  /// Saves a mark until [until] (the end of the current period); clears it
  /// when it says nothing.
  Future<void> putHave(
    String ingredientId, {
    required bool haveEnough,
    double? qty,
    required DateTime until,
  }) => !haveEnough && qty == null
      ? (delete(
          shoppingHave,
        )..where((t) => t.ingredientId.equals(ingredientId))).go()
      : into(shoppingHave).insertOnConflictUpdate(
          ShoppingHaveCompanion.insert(
            ingredientId: ingredientId,
            haveEnough: Value(haveEnough),
            qty: Value(qty),
            validUntil: dateKey(until),
          ),
        );
}
