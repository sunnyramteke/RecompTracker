import 'package:intl/intl.dart';

import '../../content/content.dart';
import '../../data/database.dart';
import '../../engine/shopping.dart';

const lowUseWarning = 'Mostly unused';

/// A stored item with its display name and group heading.
class ShopRow {
  const ShopRow(this.item, this.name, this.group);
  final ShoppingItemData item;
  final String name, group;
}

/// Rows in screen order: Buy now (by shop section), top-ups, pantry.
List<ShopRow> shopRows(
  List<ShoppingItemData> items,
  Map<String, Ingredient> ingredients,
  String Function(String category) label,
) => [
  for (final s in ShopSection.values)
    for (final i in items.where((i) => i.section == s.name))
      ShopRow(
        i,
        ingredients[i.ingredientId]?.name ?? i.ingredientId,
        switch (s) {
          ShopSection.topup1w => 'Every week',
          ShopSection.topup2w => 'Every 2 weeks',
          ShopSection.pantry => 'Pantry check',
          ShopSection.buyNow => label(
            ingredients[i.ingredientId]?.category ?? '',
          ),
        },
      ),
];

/// Rows grouped by heading in first-seen order; ticked rows sink to the bottom.
Map<String, List<ShopRow>> groupRows(Iterable<ShopRow> rows) {
  final g = <String, List<ShopRow>>{};
  for (final r in rows) {
    (g[r.group] ??= []).add(r);
  }
  return {
    for (final e in g.entries)
      e.key: [
        ...e.value.where((r) => !r.item.ticked),
        ...e.value.where((r) => r.item.ticked),
      ],
  };
}

/// "13–19 Dec", or "28 Dec – 3 Jan" across months.
String shortRange(DateTime start, DateTime end) {
  final f = DateFormat('d MMM');
  return start.month == end.month
      ? '${start.day}–${f.format(end)}'
      : '${f.format(start)} – ${f.format(end)}';
}

/// WhatsApp text (03 B): unticked items only, grouped by section.
String shoppingShareText(DateTime start, DateTime end, List<ShopRow> rows) {
  final b = StringBuffer('🛒 Shopping ${shortRange(start, end)}');
  for (final e in groupRows(rows.where((r) => !r.item.ticked)).entries) {
    b.write('\n${e.key.toUpperCase()}');
    for (final r in e.value) {
      b.write('\n- ${r.name} ${r.item.displayText}');
    }
  }
  return b.toString();
}
