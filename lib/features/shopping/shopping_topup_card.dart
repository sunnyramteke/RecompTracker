import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/clock.dart' show parseDate;
import '../../data/database.dart';
import '../../engine/shopping.dart';
import '../../ui/ui.dart';
import 'shopping_providers.dart';

/// Unticked top-up items due in the week containing [today]: every-week items
/// always, every-2-weeks items in the 1st and 3rd week of the list.
int topUpsDue(String startDate, List<ShoppingItemData> items, DateTime today) {
  final week = today.difference(parseDate(startDate)).inDays ~/ 7;
  return items
      .where(
        (i) =>
            !i.ticked &&
            (i.section == ShopSection.topup1w.name ||
                (i.section == ShopSection.topup2w.name && week.isEven)),
      )
      .length;
}

/// Monthly mode, shopping day: "Fresh top-up: N items" on Today (03 A, US-41).
/// Already placed on Today.
class ShoppingTopUpCard extends ConsumerWidget {
  const ShoppingTopUpCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(defaultPeriodProvider);
    final today = ref.watch(todayProvider);
    if (type != PeriodType.month && type != PeriodType.calendarMonth ||
        today.weekday != ref.watch(shoppingSettingsProvider).shoppingWeekday) {
      return const SizedBox.shrink();
    }
    // shortcut: counts only a list already stored (the Shopping screen builds it).
    final stored = ref.watch(storedShoppingListProvider(type)).value;
    final n = stored == null
        ? 0
        : topUpsDue(stored.list.startDate, stored.items, today);
    if (n == 0) return const SizedBox.shrink();
    return AppCard(
      accent: context.accents.food,
      onTap: () => context.go('/food/shopping'),
      child: Row(
        children: [
          const Icon(Icons.shopping_basket_outlined),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: Text(
              'Fresh top-up: $n items',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}
