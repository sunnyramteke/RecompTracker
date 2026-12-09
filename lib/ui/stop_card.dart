import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'theme/app_colors.dart';
import 'theme/app_text.dart';

/// Medical stop card (01 §Stop card). Never glass, never swipeable; the
/// title is fixed. Dismissal and navigation are callbacks.
class StopCard extends StatelessWidget {
  const StopCard({
    super.key,
    required this.reason,
    required this.doctorPhone,
    required this.onAddNumber,
    required this.onSpoken,
    this.launch = _launch,
  });

  final String reason;
  final String? doctorPhone;

  /// Opens Settings → Health when [doctorPhone] is null.
  final VoidCallback onAddNumber;

  /// "I've spoken to them": caller writes the dismissal row.
  final VoidCallback onSpoken;

  /// Injectable for tests.
  final Future<bool> Function(Uri) launch;

  static Future<bool> _launch(Uri u) => launchUrl(u);

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final phone = doctorPhone;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.danger,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.report_rounded, size: 24, color: c.onDanger),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Stop and call your doctor',
                  style: TextStyle(
                    fontFamily: kHeadingFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: c.onDanger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(reason, style: t.bodyMedium?.copyWith(color: c.onDanger)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _Btn(
                  label: phone == null ? "Add doctor's number" : 'Call doctor',
                  fill: c.onDanger,
                  fg: c.danger,
                  onTap: phone == null
                      ? onAddNumber
                      : () => launch(Uri(scheme: 'tel', path: phone)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Btn(
                  label: "I've spoken to them",
                  fill: null,
                  fg: c.onDanger,
                  border: c.onDanger,
                  onTap: onSpoken,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.onTap,
    required this.fill,
    required this.fg,
    this.border,
  });
  final String label;
  final VoidCallback onTap;
  final Color? fill, border;
  final Color fg;

  @override
  Widget build(BuildContext context) => Material(
    color: fill ?? const Color.fromARGB(0, 0, 0, 0), // transparent
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: border == null
          ? BorderSide.none
          : BorderSide(color: border!, width: 1.5),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: fg, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    ),
  );
}
