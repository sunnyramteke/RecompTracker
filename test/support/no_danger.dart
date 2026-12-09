import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/ui/ui.dart';

/// "No red" (06 / 07 acceptance): nothing under [of] is painted in
/// `AppColors.danger`: rendered text, icons, box decorations and Material.
/// shortcut: CustomPaint (sparklines, charts) is not inspected; it reads
/// non-danger tokens by construction.
void expectNoDanger(WidgetTester tester, Finder of) {
  final danger = AppColors.of(tester.element(of.first)).danger;
  final hits = <String>[];

  void span(InlineSpan s) {
    if (s.style?.color == danger) hits.add('text "${s.toPlainText()}"');
    if (s is TextSpan) s.children?.forEach(span);
  }

  final all = find.descendant(
    of: of,
    matching: find.byWidgetPredicate((_) => true),
  );
  for (final w in tester.widgetList(all)) {
    switch (w) {
      case RichText(:final text):
        span(text);
      case Icon(:final color, :final icon) when color == danger:
        hits.add('icon $icon');
      case DecoratedBox(decoration: BoxDecoration(:final color, :final border))
          when color == danger ||
              (border is Border && border.top.color == danger):
        hits.add('box');
      case ColoredBox(:final color) when color == danger:
        hits.add('box');
      case Material(:final color) when color == danger:
        hits.add('material');
    }
  }
  expect(hits, isEmpty, reason: 'painted in danger');
}
