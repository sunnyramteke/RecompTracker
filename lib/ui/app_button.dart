import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

enum AppButtonVariant {
  primary,
  secondary,
  text,
  onBrandPrimary,
  onBrandSecondary,
}

/// 01 Buttons: 48 dp (56 when [large]), radius 12, `labelLarge`.
/// A null [onPressed] disables it (38% opacity); [loading] shows a spinner and ignores taps.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.large = false,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool large, loading;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final h = large ? 56.0 : 48.0;
    final (fg, bg, border) = switch (variant) {
      AppButtonVariant.primary => (c.onBrand, c.brand, null),
      AppButtonVariant.secondary => (c.brand, null, c.brand),
      AppButtonVariant.text => (c.brand, null, null),
      AppButtonVariant.onBrandPrimary => (c.brand, c.onBrand, null),
      AppButtonVariant.onBrandSecondary => (c.onBrand, null, c.onBrand),
    };
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, h)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpace.l),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
      textStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.labelLarge),
      foregroundColor: WidgetStatePropertyAll(fg),
      backgroundColor: bg == null ? null : WidgetStatePropertyAll(bg),
      side: border == null
          ? null
          : WidgetStatePropertyAll(BorderSide(color: border, width: 1.5)),
      tapTargetSize: MaterialTapTargetSize.padded,
    );
    final enabled = onPressed != null && !loading;
    final child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 6),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );
    final button = TextButton(
      onPressed: enabled ? onPressed : null,
      style: style,
      child: child,
    );
    return Semantics(
      label: loading ? '$label, loading' : null,
      excludeSemantics: loading,
      button: loading,
      enabled: enabled,
      child: Opacity(
        // Loading keeps full opacity; only a truly disabled button dims.
        opacity: onPressed == null ? 0.38 : 1,
        child: button,
      ),
    );
  }
}
