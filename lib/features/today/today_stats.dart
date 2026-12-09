import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/nutrition.dart';
import '../../ui/ui.dart';
import '../habits/water_row.dart';
import '../food/meal_detail_screen.dart' show slotNames;
import '../meals/meals_screen.dart';
import '../../plan/plan.dart';
import 'today_actions.dart';
import 'today_snapshot.dart';

/// Protein, steps and water (02 §Stat tiles); a tap opens the quick-add sheet.
class TodayStats extends ConsumerWidget {
  const TodayStats(this.plan, this.t, this.s, {super.key});
  final Plan plan;
  final TodayDay t;
  final TodaySnapshot s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final key = dateKey(t.day.date);
    void sheet(Widget child) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.l,
            AppSpace.l,
            AppSpace.l,
            AppSpace.l + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: child,
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StatTile(
              label: 'Protein',
              value: s.protein.value,
              target: s.protein.target,
              unit: 'g',
              unitWords: 'grams',
              color: c.foodTint,
              format: formatGrams,
              onTap: () => sheet(_ProteinSheet(plan, t)),
            ),
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: StatTile(
              label: 'Steps',
              value: s.steps.value,
              target: s.steps.target,
              unit: '',
              unitWords: 'steps',
              color: c.training,
              format: formatSteps,
              onTap: () => sheet(_StepsSheet(key)),
            ),
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: StatTile(
              label: 'Water',
              value: s.water.value,
              target: s.water.target,
              unit: 'L',
              unitWords: 'litres',
              color: c.habits,
              format: formatLitres,
              onTap: () => sheet(_WaterSheet(key)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProteinSheet extends ConsumerWidget {
  const _ProteinSheet(this.plan, this.t);
  final Plan plan;
  final TodayDay t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final meals =
        ref.watch(mealLogsProvider(dateKey(t.day.date))).value ?? const [];
    final eaten = eatenOf(meals);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final slot in menuFor(plan, t.day, swaps: swapsOf(meals)))
          if (slot.items.isNotEmpty)
            ListTile(
              dense: true,
              leading: Icon(
                eaten.contains(slot.slot)
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                color: eaten.contains(slot.slot) ? c.success : c.muted,
              ),
              title: Text(
                slotNames[slot.slot] ?? slot.slot,
                style: TextStyle(
                  color: eaten.contains(slot.slot) ? c.ink : c.muted,
                ),
              ),
              trailing: Text(
                '${slot.macros.proteinG.round()} g',
                style: TextStyle(
                  color: eaten.contains(slot.slot) ? c.ink : c.muted,
                ),
              ),
            ),
      ],
    );
  }
}

/// Chips that add to a daily_log number, with a 2.5 s snackbar per add.
class _AddSheet extends ConsumerStatefulWidget {
  const _AddSheet({
    required this.title,
    required this.options,
    required this.onAdd,
    this.manualLabel,
  });
  final String title;
  final List<(String, num)> options;
  final Future<void> Function(num amount) onAdd;
  final String? manualLabel;

  @override
  ConsumerState<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<_AddSheet> {
  final _manual = TextEditingController();

  @override
  void dispose() {
    _manual.dispose();
    super.dispose();
  }

  Future<void> _add(String label, num amount) async {
    await widget.onAdd(amount);
    if (!mounted) return;
    infoSnackBar(context, '${widget.title} $label');
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: AppSpace.s),
      Wrap(
        spacing: AppSpace.s,
        children: [
          for (final (label, amount) in widget.options)
            SelectChip(
              label: label,
              selected: false,
              onTap: () => _add(label, amount),
            ),
        ],
      ),
      if (widget.manualLabel != null)
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _manual,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: widget.manualLabel),
              ),
            ),
            const SizedBox(width: AppSpace.s),
            AppButton(
              label: 'Add',
              onPressed: () {
                final n = int.tryParse(_manual.text.trim());
                if (n == null || n <= 0) return;
                _manual.clear();
                _add('+$n', n);
              },
            ),
          ],
        ),
    ],
  );
}

class _StepsSheet extends ConsumerWidget {
  const _StepsSheet(this.date);
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(databaseProvider);
    return _AddSheet(
      title: 'Steps',
      options: const [('+500', 500), ('+1,000', 1000), ('+2,000', 2000)],
      manualLabel: 'Add steps',
      onAdd: (n) => db.addToDaily(date, db.dailyLog.steps, n),
    );
  }
}

class _WaterSheet extends ConsumerWidget {
  const _WaterSheet(this.date);
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(databaseProvider);
    return _AddSheet(
      title: 'Water',
      options: [
        for (final ml in waterSizesMl(ref.watch(appSettingsProvider)))
          (waterSizeLabel(ml), ml / 1000),
      ],
      onAdd: (l) => db.addToDaily(date, db.dailyLog.waterL, l),
    );
  }
}
