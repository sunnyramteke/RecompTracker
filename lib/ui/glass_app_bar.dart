import 'package:flutter/material.dart';

import 'glass_layer.dart';

/// Transparent at scroll 0; glass once [controller] has scrolled > 4 dp
/// (solid when glass is off, via [GlassLayer]).
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({super.key, required this.controller, this.title});

  final ScrollController controller;
  final Widget? title;

  static const threshold = 4.0;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final scrolled = controller.hasClients && controller.offset > threshold;
      final bar = AppBar(
        title: title,
        backgroundColor: const Color.fromARGB(0, 0, 0, 0),
        surfaceTintColor: const Color.fromARGB(0, 0, 0, 0),
        scrolledUnderElevation: 0,
      );
      return scrolled
          ? GlassLayer(edge: GlassEdge.bottom, child: bar)
          : bar;
    },
  );
}
