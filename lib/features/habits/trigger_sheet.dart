import 'package:flutter/material.dart';

import '../../ui/ui.dart';

/// 07 Logging: optional trigger after a cigarette. Returns the trigger id, or null on Skip / dismiss.
Future<String?> showTriggerSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final c = AppColors.of(context);
        final t = Theme.of(context).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              0,
              AppSpace.screen,
              AppSpace.l,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What triggered it?', style: t.titleLarge),
                  Text(
                    'Optional',
                    style: t.bodyMedium?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: AppSpace.m),
                  Wrap(
                    spacing: AppSpace.s,
                    runSpacing: AppSpace.s,
                    children: [
                      for (final e in _labels.entries)
                        SelectChip(
                          label: e.value,
                          selected: false,
                          onTap: () => Navigator.pop(context, e.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s),
                  AppButton(
                    label: 'Skip',
                    variant: AppButtonVariant.text,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

// Chip labels in prompt order (07 Logging); ids come from the engine.
const _labels = {
  'tea': 'After tea',
  'meal': 'After meal',
  'stress': 'Stress',
  'boredom': 'Boredom',
  'friends': 'With friends',
  'other': 'Other',
};
