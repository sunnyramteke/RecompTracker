import 'package:flutter/material.dart';

import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// Collapsed "N done · titles ⌄" summary; expands to show [rows] (01 §Timeline).
/// Collapsed on every start: expansion is local state, not persisted.
class DoneGroup extends StatefulWidget {
  const DoneGroup({super.key, required this.titles, this.rows = const []});

  /// Done item titles; N = titles.length. Hidden at zero.
  final List<String> titles;

  /// Done `TimelineRow`s shown when expanded.
  final List<Widget> rows;

  @override
  State<DoneGroup> createState() => _DoneGroupState();
}

class _DoneGroupState extends State<DoneGroup> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    if (widget.titles.isEmpty) return const SizedBox.shrink();
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final d = AppMotion.of(context, AppMotion.medium);
    final summary = '${widget.titles.length} done';
    final header = Semantics(
      button: true,
      expanded: _open,
      label: '$summary, ${widget.titles.join(', ')}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: c.success,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_rounded, size: 16, color: c.surface),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: summary,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: ' · ${widget.titles.join(', ')}'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium,
                  ),
                ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: d,
                  curve: AppMotion.curve,
                  child: Icon(Icons.expand_more_rounded, color: c.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          header,
          AnimatedSize(
            duration: d,
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: _open && widget.rows.isNotEmpty
                ? Column(
                    children: [
                      for (final r in widget.rows) ...[
                        Divider(height: 1, thickness: 1, color: c.hairline),
                        r,
                      ],
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
