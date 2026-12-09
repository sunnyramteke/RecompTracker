import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../content/content.dart';
import '../../data/database.dart';
import '../../data/shopping_queries.dart';
import '../../engine/shopping.dart';
import '../../ui/ui.dart';
import 'shopping_providers.dart';

const lowUseWarning = 'Most of this will go unused — consider a swap';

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

/// Food → Shopping (03 A, US-41). Route /food/shopping.
class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key});

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  PeriodType? _type;
  final _tried = <PeriodType>{};
  Object? _error;

  Future<void> _generate(PeriodType type) async {
    _tried.add(type);
    setState(() => _error = null);
    try {
      await generateShoppingList(ref, type);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final def = ref.watch(defaultPeriodProvider);
    final monthType = def == PeriodType.calendarMonth
        ? PeriodType.calendarMonth
        : PeriodType.month;
    final type = _type ??= def;
    final stored = ref.watch(storedShoppingListProvider(type));
    final ingredients = ref.watch(ingredientsProvider).value;
    final built = ref.watch(shoppingBuildProvider(type)).value;
    final label = ref.watch(shopLabelProvider);

    final Widget body;
    if (_error != null) {
      body = EmptyState(
        icon: Icons.error_outline,
        message: 'The list could not be built\n\n$_error',
        actionLabel: 'Try again',
        onAction: () => _generate(type),
      );
    } else if (stored.value == null || ingredients == null) {
      if (stored.hasValue && !_tried.contains(type)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _generate(type));
      }
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = _ListBody(
        stored: stored.value!,
        rows: shopRows(stored.value!.items, ingredients, label),
        built: built,
        onRegenerate: () => _generate(type),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Shopping')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpace.m),
            child: SegmentedButton<PeriodType>(
              segments: [
                const ButtonSegment(
                  value: PeriodType.week,
                  label: Text('1 wk'),
                ),
                const ButtonSegment(
                  value: PeriodType.twoWeeks,
                  label: Text('2 wk'),
                ),
                ButtonSegment(value: monthType, label: const Text('Month')),
              ],
              selected: {type},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _error = null;
              }),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _ListBody extends ConsumerWidget {
  const _ListBody({
    required this.stored,
    required this.rows,
    required this.built,
    required this.onRegenerate,
  });
  final StoredShopList stored;
  final List<ShopRow> rows;
  final ShopList? built;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final food = AppColors.of(context).foodText;
    final db = ref.read(databaseProvider);
    final start = DateTime.parse(stored.list.startDate);
    final end = DateTime.parse(stored.list.endDate);
    final fmt = DateFormat('EEE d MMM');
    Widget heading(String s) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.l,
        AppSpace.l,
        AppSpace.xs,
      ),
      child: Text(s, style: t.titleSmall?.copyWith(color: food)),
    );
    List<Widget> items(Iterable<ShopRow> rs) => [
      for (final e in groupRows(rs).entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.s,
            AppSpace.l,
            0,
          ),
          child: Text(e.key, style: t.labelLarge),
        ),
        for (final r in e.value)
          _ItemRow(
            row: r,
            onTick: () => db.setShoppingTicked(r.item.id, !r.item.ticked),
            onLongPress: () => _usedIn(context, r),
          ),
      ],
    ];
    Iterable<ShopRow> of(Set<ShopSection> s) =>
        rows.where((r) => s.any((x) => x.name == r.item.section));
    final topups = of({ShopSection.topup1w, ShopSection.topup2w});
    final pantry = of({ShopSection.pantry});

    return ListView(
      padding: EdgeInsets.only(bottom: AppSpace.xl + pillClearance(context)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
          child: Text(
            '${fmt.format(start)} – ${fmt.format(end)} · ${rows.length} items',
            style: tabular(t.bodyLarge),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
          child: Wrap(
            spacing: AppSpace.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton(
                icon: Icons.share,
                variant: AppButtonVariant.secondary,
                label: 'Share',
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: shoppingShareText(start, end, rows)),
                ),
              ),
              AppButton(
                icon: Icons.kitchen,
                variant: AppButtonVariant.secondary,
                label: 'Have at home',
                onPressed: () async {
                  await context.push('/food/shopping/have');
                  onRegenerate(); // marks changed: rebuild, keeping ticks
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Regenerate',
                onPressed: onRegenerate,
              ),
            ],
          ),
        ),
        heading('BUY NOW'),
        ...items(of({ShopSection.buyNow})),
        if (topups.isNotEmpty) ...[heading('FRESH TOP-UPS'), ...items(topups)],
        if (pantry.isNotEmpty) ...[
          heading('PANTRY CHECK'),
          for (final r in pantry)
            ListTile(
              title: Text(r.name),
              subtitle: Text('${r.item.displayText} · tap if running low'),
              onTap: () async {
                await db.addRunningLow(stored.list.id, r.item.ingredientId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${r.name} added to Buy now')),
                  );
                }
              },
            ),
        ],
      ],
    );
  }

  void _usedIn(BuildContext context, ShopRow r) {
    final usedIn =
        built?.lines
            .where(
              (l) =>
                  l.ingredientId == r.item.ingredientId &&
                  l.section.name == r.item.section,
            )
            .firstOrNull
            ?.usedIn ??
        const <String, List<String>>{};
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          AppSpace.l,
          0,
          AppSpace.l,
          AppSpace.xl,
        ),
        children: [
          Text(
            '${r.name} — Used in…',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpace.s),
          if (usedIn.isEmpty)
            Text(
              r.item.displayText == runningLow
                  ? 'Added from Pantry check'
                  : 'Not on the menu this period',
            ),
          for (final e in usedIn.entries)
            Text('${e.key} (${e.value.join(', ')})'),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.row,
    required this.onTick,
    required this.onLongPress,
  });
  final ShopRow row;
  final VoidCallback onTick, onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ticked = row.item.ticked;
    final strike = ticked
        ? TextStyle(
            decoration: TextDecoration.lineThrough,
            color: AppColors.of(context).muted,
          )
        : null;
    return InkWell(
      onTap: onTick,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
        child: Row(
          children: [
            Checkbox(
              value: ticked,
              activeColor: AppColors.of(context).brand,
              onChanged: (_) => onTick(),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.name, style: t.bodyLarge?.merge(strike)),
                  if (row.item.lowUse)
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber,
                          size: 16,
                          color: AppColors.of(context).warning,
                        ),
                        const SizedBox(width: AppSpace.xs),
                        Expanded(
                          child: Text(lowUseWarning, style: t.bodySmall),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.s),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpace.s),
                child: Text(
                  row.item.displayText,
                  textAlign: TextAlign.end,
                  style: tabular(t.bodyLarge)?.merge(strike),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
