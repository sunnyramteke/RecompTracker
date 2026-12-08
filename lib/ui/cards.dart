import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

/// Base card: tonal surface, optional 4 dp accent stripe on the left.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.accent,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpace.l),
  });
  final Widget child;
  final Color? accent;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (accent != null) Container(width: 4, color: accent),
            Expanded(
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Today's main action: title, subtitle, time and one primary button.
class NextUpCard extends StatelessWidget {
  const NextUpCard({
    super.key,
    required this.title,
    this.subtitle,
    this.time,
    required this.actionLabel,
    required this.onAction,
  });
  final String title, actionLabel;
  final String? subtitle, time;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      accent: Theme.of(context).colorScheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Next up${time == null ? '' : ' · $time'}',
            style: tabular(t.labelLarge),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(title, style: t.headlineSmall),
          if (subtitle != null) Text(subtitle!, style: t.bodyLarge),
          const SizedBox(height: AppSpace.m),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ),
        ],
      ),
    );
  }
}

/// Week / phase / deload / light-day label. The text carries the meaning; colour only supports it.
class BadgeChip extends StatelessWidget {
  const BadgeChip(this.label, {super.key, this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: c),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s,
          vertical: AppSpace.xs,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c),
        ),
      ),
    );
  }
}

/// Friendly empty / missing-content state.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: AppSpace.m),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpace.m),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}

/// Medical stop card (danger colour). The headline never changes.
class StopCard extends StatelessWidget {
  const StopCard({super.key, required this.detail, this.action});
  final String detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final danger = context.accents.danger;
    final t = Theme.of(context).textTheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: danger, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: danger),
                const SizedBox(width: AppSpace.s),
                Expanded(
                  child: Text(
                    'Stop and call your doctor',
                    style: t.titleMedium?.copyWith(color: danger),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s),
            Text(detail, style: t.bodyLarge),
            if (action != null) ...[
              const SizedBox(height: AppSpace.s),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
