import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../engine/plan_clock.dart';
import '../../engine/water_target.dart';
import '../../plan/plan.dart';
import '../../ui/ui.dart';

const kWaterSizes = 'water_sizes'; // csv ml
const defaultWaterSizesMl = [250, 500, 1000];

/// Quick-add sizes from Settings; falls back to the defaults when unset or invalid.
List<int> waterSizesMl(Map<String, String> settings) {
  final sizes = (settings[kWaterSizes] ?? '')
      .split(',')
      .map((e) => int.tryParse(e.trim()))
      .nonNulls
      .where((ml) => ml > 0)
      .toList();
  return sizes.isEmpty ? defaultWaterSizesMl : sizes;
}

String _litres(num l) =>
    l.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
String waterSizeLabel(int ml) =>
    ml < 1000 ? '+$ml ml' : '+${_litres(ml / 1000)} L';

/// Water ring with quick-add buttons and the rule-based target (07 Water).
class WaterRow extends ConsumerWidget {
  const WaterRow(
    this.plan,
    this.day,
    this.date, {
    super.key,
    this.swaps = const {},
  });
  final Plan plan;
  final PlanDay day;
  final String date; // 'yyyy-MM-dd'
  final Map<String, List<String>> swaps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref
        .watch(recentLogsProvider)
        .value
        ?.where((l) => l.date == date)
        .firstOrNull;
    final value = row?.waterL ?? 0;
    final target = waterTargetL(plan, day, swaps: swaps);
    final sizes = waterSizesMl(ref.watch(appSettingsProvider));
    final db = ref.read(databaseProvider);
    void add(num litres) => db.addToDaily(date, db.dailyLog.waterL, litres);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: StatTile(
              label: 'Water',
              value: value.toDouble(),
              target: target.toDouble(),
              unit: 'L',
              unitWords: 'litres',
              color: AppColors.of(context).habits,
              format: (v) => formatLitres(v),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final ml in sizes)
                  OutlinedButton(
                    onPressed: () => add(ml / 1000),
                    child: Text(waterSizeLabel(ml)),
                  ),
                IconButton(
                  tooltip: 'Remove ${sizes.first} ml',
                  icon: const Icon(Icons.remove),
                  onPressed: value <= 0
                      ? null
                      : () => add(-(sizes.first / 1000).clamp(0, value)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
