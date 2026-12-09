import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// 01 Snackbar and sheets: solid surfaces, styled once by theme.
({
  SnackBarThemeData snackBar,
  BottomSheetThemeData sheet,
  DialogThemeData dialog,
})
buildOverlayThemes(Brightness b, AppColors c) {
  final dark = b == Brightness.dark;
  // Snackbar inverts: ink fill; light text/action come from the dark palette and vice versa.
  final inv = dark ? AppColors.light : AppColors.dark;
  return (
    snackBar: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: TextStyle(color: dark ? c.onBrand : inv.ink),
      actionTextColor: inv.brand,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 84),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
    ),
    sheet: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.hairline,
      dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
    dialog: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.hero),
      ),
    ),
  );
}

/// Snackbar with the spec duration: 5 s with Undo (an action), else 2.5 s.
SnackBar appSnackBar(
  String text, {
  String? actionLabel,
  VoidCallback? onAction,
}) => SnackBar(
  content: Text(text),
  duration: Duration(milliseconds: actionLabel == null ? 2500 : 5000),
  action: actionLabel == null
      ? null
      : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
);

/// Bottom-sheet option: 52 dp row on `surface2`, radius 12, leading 20 dp icon.
class SheetOption extends StatelessWidget {
  const SheetOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Material(
        color: c.surface2,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: c.ink),
                  const SizedBox(width: AppSpace.m),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
