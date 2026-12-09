import 'package:flutter/material.dart';

import 'app_stepper.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// 01 §ActiveSetCard: header, stacked weight + reps steppers, optional RPE, Log set.
/// Hold-timer variant (unit "sec") is not built here; US-58 swaps the body.
class ActiveSetCard extends StatelessWidget {
  const ActiveSetCard({
    super.key,
    required this.setNo,
    required this.setCount,
    required this.reps,
    required this.onReps,
    required this.onLog,
    this.perSide = false,
    this.last,
    this.weight, // null = bodyweight: weight row omitted
    this.onWeight,
    this.weightSteps,
    this.weightStep = 2.5,
    this.onWeightTap,
    this.showRpe = true, // false when the exercise's rpe is null
    this.rpe,
    this.onRpe,
  });

  final int setNo, setCount;
  final bool perSide;
  final String? last; // "14 × 10"
  final double? weight;
  final ValueChanged<double>? onWeight;
  final List<double>? weightSteps;
  final double weightStep;
  final VoidCallback? onWeightTap;
  final double reps;
  final ValueChanged<double> onReps;
  final bool showRpe;
  final int? rpe;
  final ValueChanged<int?>? onRpe;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.brand, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Set $setNo of $setCount${perSide ? ' · each side' : ''}',
                  style: t.labelLarge,
                ),
              ),
              if (last != null)
                Text(
                  'Last: $last',
                  style: t.bodyMedium?.copyWith(color: c.muted),
                ),
            ],
          ),
          if (weight != null) ...[
            const SizedBox(height: 12),
            AppStepper(
              value: weight!,
              onChanged: onWeight!,
              name: 'weight',
              unit: 'kg',
              step: weightStep,
              steps: weightSteps,
              onValueTap: onWeightTap,
            ),
          ],
          const SizedBox(height: 12),
          AppStepper(
            value: reps,
            onChanged: onReps,
            name: 'reps',
            unit: perSide ? 'reps each side' : 'reps',
            step: 1,
            max: 100,
          ),
          if (showRpe) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('RPE', style: t.labelSmall?.copyWith(color: c.muted)),
                for (final v in const [6, 7, 8, 9, 10])
                  _RpeChip(
                    v,
                    selected: rpe == v,
                    onTap: () => onRpe?.call(rpe == v ? null : v),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 56,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: c.brand,
                foregroundColor: c.onBrand,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
              ),
              onPressed: onLog,
              child: const Text('✓ Log set'),
            ),
          ),
        ],
      ),
    );
  }
}

// Private stand-in: SelectChip is built in US-52 and may be swapped in US-58.
class _RpeChip extends StatelessWidget {
  const _RpeChip(this.v, {required this.selected, required this.onTap});
  final int v;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: 'RPE $v',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? c.brand : c.surface2,
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: Text(
              '$v',
              style: TextStyle(color: selected ? c.onBrand : c.ink),
            ),
          ),
        ),
      ),
    );
  }
}
