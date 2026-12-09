import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// 04, 05: 48 dp search box, radius 12, `hairline` border, clear button when non-empty.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    this.hint = 'Search',
    this.onChanged,
  });
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
      borderSide: BorderSide(color: c.hairline),
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (_, v, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        style: t.bodyLarge?.copyWith(color: c.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: t.bodyLarge?.copyWith(color: c.muted),
          filled: true,
          fillColor: c.surface,
          isDense: true,
          constraints: const BoxConstraints(minHeight: 48),
          prefixIcon: Icon(Icons.search_rounded, color: c.muted),
          suffixIcon: v.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: Icon(Icons.close_rounded, color: c.muted),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: c.brand, width: 2),
          ),
        ),
      ),
    );
  }
}
