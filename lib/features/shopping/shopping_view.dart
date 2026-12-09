import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../data/shopping_queries.dart';
import '../../engine/shopping.dart';
import '../../ui/ui.dart';
import 'shopping_providers.dart';
import 'shopping_screen.dart';

/// Food → Shopping segment (05 Shopping view; Phase 2 03 A). Hosted by Food home.
class ShoppingView extends ConsumerStatefulWidget {
  const ShoppingView({super.key});

  @override
  ConsumerState<ShoppingView> createState() => _ShoppingViewState();
}

class _ShoppingViewState extends ConsumerState<ShoppingView> {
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

    final chips = [
      (PeriodType.week, '1 wk'),
      (PeriodType.twoWeeks, '2 wk'),
      (monthType, 'Month'),
    ];
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.m,
            MediaQuery.paddingOf(context).top + AppSpace.s,
            AppSpace.m,
            0,
          ),
          child: Row(
            children: [
              for (final (i, c) in chips.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpace.s),
                Expanded(
                  child: SelectChip(
                    label: c.$2,
                    selected: c.$1 == type,
                    onTap: () => setState(() {
                      _type = c.$1;
                      _error = null;
                    }),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(child: body),
      ],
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

  static const _topupTitle = {
    'Every week': 'Fresh top-up · every week',
    'Every 2 weeks': 'Fresh top-up · every 2 weeks',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final db = ref.read(databaseProvider);
    final start = DateTime.parse(stored.list.startDate);
    final end = DateTime.parse(stored.list.endDate);
    final fmt = DateFormat('EEE d');
    final muted = t.bodyMedium?.copyWith(color: c.muted);

    Iterable<ShopRow> of(Set<ShopSection> s) =>
        rows.where((r) => s.any((x) => x.name == r.item.section));
    List<Widget> cards(Iterable<ShopRow> rs, {bool topup = false}) => [
      for (final e in groupRows(rs).entries) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.m),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topup ? _topupTitle[e.key]!.toUpperCase() : e.key,
                  style: t.labelSmall?.copyWith(
                    color: c.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                for (final r in e.value)
                  _ItemRow(
                    row: r,
                    onTick: () =>
                        db.setShoppingTicked(r.item.id, !r.item.ticked),
                    onLongPress: () => _usedIn(context, r),
                  ),
              ],
            ),
          ),
        ),
      ],
    ];
    final buyNow = of({ShopSection.buyNow});
    final topups = of({ShopSection.topup1w, ShopSection.topup2w});
    final pantry = of({ShopSection.pantry}).toList();
    final ticked = buyNow.where((r) => r.item.ticked).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.m,
        vertical: AppSpace.s,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${fmt.format(start)} – ${DateFormat('EEE d MMM').format(end)}'
                  ' · ${rows.length} items',
                  style: tabular(muted),
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Share'),
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: shoppingShareText(start, end, rows)),
                ),
              ),
            ],
          ),
          
          SizedBox(
            width: double.infinity,
            child: AppButton(
              icon: Icons.kitchen,
              variant: AppButtonVariant.secondary,
              label: 'Have at home',
              onPressed: () async {
                await context.push(AppRoutes.foodHave);
                onRegenerate(); // marks changed: rebuild, keeping ticks
              },
            ),
          ),
          const SizedBox(height: AppSpace.s),
          SectionLabel('Buy now', trailing: '$ticked ticked'),
          ...cards(buyNow),
          if (topups.isNotEmpty) ...cards(topups, topup: true),
          if (pantry.isNotEmpty) ...[
            const SectionLabel('Pantry check'),
            AppCard(
              child: Wrap(
                children: [
                  for (final (i, r) in pantry.indexed)
                    InkWell(
                      onTap: () async {
                        await db.addRunningLow(
                          stored.list.id,
                          r.item.ingredientId,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${r.name} added to Buy now'),
                            ),
                          );
                        }
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Padding(
                          padding: const EdgeInsets.only(right: AppSpace.s),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              i == pantry.length - 1 ? r.name : '${r.name},',
                              style: t.bodyLarge,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s),
              child: Text('Tap a spice that is running low.', style: muted),
            ),
          ],
        ],
      ),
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
    final c = AppColors.of(context);
    final text = row.item.displayText;
    // Long per-block amounts (top-ups) would crowd the name: show them below it.
    final long = text.length > 16;
    final sub = t.labelSmall?.copyWith(
      color: c.muted,
      fontWeight: FontWeight.w500,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckRow(
            label: row.name,
            checked: row.item.ticked,
            quantity: long ? null : text,
            onChanged: (_) => onTick(),
          ),
          if (row.item.lowUse || long)
            Padding(
              padding: const EdgeInsets.only(
                left: 24 + AppSpace.m,
                bottom: AppSpace.s,
              ),
              child: Wrap(
                spacing: AppSpace.s,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (long) Text(text, style: tabular(sub)),
                  if (row.item.lowUse)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber, size: 16, color: c.warning),
                        const SizedBox(width: AppSpace.xs),
                        Text(lowUseWarning, style: sub),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
