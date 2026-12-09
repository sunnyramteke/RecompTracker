import 'package:flutter/material.dart';

import '../../engine/plates.dart';
import '../../ui/ui.dart';

String _kg(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

/// Plates per side for [weight] (05 §5). Returns the weight to use when the
/// user taps "Use N kg" for a weight that can't be loaded exactly, else null.
Future<double?> showPlateSheet(
  BuildContext context,
  double weight, {
  required double bar,
  required List<double> plates,
}) {
  final load = platesFor(weight, bar: bar, plates: plates);
  final exact = load.loadable == weight;
  final side = load.perSide.isEmpty
      ? 'empty bar'
      : 'each side: ${load.perSide.map(_kg).join(', ')}';
  return showModalBottomSheet<double>(
    context: context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_kg(weight)} kg',
              style: tabular(Theme.of(c).textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            if (exact)
              Text('bar ${_kg(bar)} + $side')
            else ...[
              Text('${_kg(weight)} kg can’t be loaded with your plates.'),
              const SizedBox(height: 8),
              Text(
                'Nearest: ${_kg(load.loadable)} kg → bar ${_kg(bar)} + $side',
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(c, load.loadable),
                child: Text('Use ${_kg(load.loadable)} kg'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
