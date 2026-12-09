import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/display_settings.dart';
import 'theme/app_colors.dart';

/// Which side of a [GlassLayer] meets content and gets the 1 dp edge line.
enum GlassEdge { top, bottom, all }

/// True when glass must fall back to a solid surface (01 Glass).
bool glassIsSolid(BuildContext context, bool glassEffects) =>
    !glassEffects ||
    MediaQuery.highContrastOf(context) ||
    MediaQuery.disableAnimationsOf(context);

/// Blurred, tinted layer: RepaintBoundary > clip > one BackdropFilter > tint.
class GlassLayer extends ConsumerWidget {
  const GlassLayer({
    super.key,
    required this.child,
    this.radius = BorderRadius.zero,
    this.edge = GlassEdge.top,
  });

  final Widget child;
  final BorderRadius radius;
  final GlassEdge edge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final solid = glassIsSolid(context, ref.watch(glassEffectsProvider));
    final line = BorderSide(color: c.glassEdge);
    final border = switch (edge) {
      GlassEdge.top => Border(top: line),
      GlassEdge.bottom => Border(bottom: line),
      GlassEdge.all => Border.fromBorderSide(line),
    };
    final body = DecoratedBox(
      decoration: BoxDecoration(
        color: solid ? c.surface : c.glassTint,
        border: border,
        borderRadius: radius,
      ),
      child: child,
    );
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: radius,
        child: solid
            ? body
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: body,
              ),
      ),
    );
  }
}
