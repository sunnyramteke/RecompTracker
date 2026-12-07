import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../content/content.dart';
import '../../data/shopping_queries.dart';
import '../../engine/shopping.dart';

// Settings keys (03 Settings).
const kShopDay = 'shopping_day'; // DateTime.monday..sunday, default sunday
const kShopPeriod = 'shopping_period'; // PeriodType.name, default week
const kShopPeople = 'shopping_people'; // 1-4
const kShopFreezer = 'shopping_freezer'; // '1' = on
const kShopHomeCurd = 'shopping_home_curd'; // '1' = on

final shoppingSettingsProvider = Provider.autoDispose<ShoppingSettings>((ref) {
  final s = ref.watch(appSettingsProvider);
  return ShoppingSettings(
    people: (int.tryParse(s[kShopPeople] ?? '') ?? 1).clamp(1, 4),
    freezer: s[kShopFreezer] == '1',
    homeCurd: s[kShopHomeCurd] == '1',
    shoppingWeekday: int.tryParse(s[kShopDay] ?? '') ?? DateTime.sunday,
  );
});

final defaultPeriodProvider = Provider.autoDispose<PeriodType>(
  (ref) => PeriodType.values.firstWhere(
    (p) => p.name == ref.watch(appSettingsProvider)[kShopPeriod],
    orElse: () => PeriodType.week,
  ),
);

/// The engine's period for [type] from today (overridden in widget tests).
final shoppingPeriodProvider = FutureProvider.autoDispose
    .family<ShoppingPeriod, PeriodType>(
      (ref, type) async => shoppingPeriod(
        await ref.watch(planProvider.future),
        ref.watch(todayProvider),
        type,
        settings: ref.watch(shoppingSettingsProvider),
      ),
    );

/// A fresh engine build for [type], with today's have-at-home marks. Also the
/// source of "Used in…", which is not stored.
final shoppingBuildProvider = FutureProvider.autoDispose
    .family<ShopList, PeriodType>((ref, type) async {
      final period = await ref.watch(shoppingPeriodProvider(type).future);
      final plan = await ref.watch(planProvider.future);
      final content = await ref.watch(contentProvider.future);
      return buildShoppingList(
        plan,
        content.recipes,
        period,
        settings: ref.watch(shoppingSettingsProvider),
        have: await ref
            .watch(databaseProvider)
            .haveMarks(ref.watch(todayProvider)),
      );
    });

final storedShoppingListProvider = StreamProvider.autoDispose
    .family<StoredShopList?, PeriodType>(
      (ref, type) => ref
          .watch(databaseProvider)
          .watchShoppingList(type, ref.watch(todayProvider)),
    );

/// Ingredient catalogue by id (names, categories, units).
final ingredientsProvider = FutureProvider.autoDispose<Map<String, Ingredient>>(
  (ref) async => (await ref.watch(contentProvider.future)).recipes.ingredients,
);

/// Shop-section label of a category (overridden in widget tests).
final shopLabelProvider = Provider<String Function(String)>(
  (ref) => shopSectionLabel,
);

/// Builds a list for [type] and stores it (first open, ⟳, after Have at home).
Future<void> generateShoppingList(WidgetRef ref, PeriodType type) async {
  final built = await ref.refresh(shoppingBuildProvider(type).future);
  await ref
      .read(databaseProvider)
      .saveShoppingList(
        built,
        settings: ref.read(shoppingSettingsProvider),
        createdAt: ref.read(clockProvider).now(),
      );
}
