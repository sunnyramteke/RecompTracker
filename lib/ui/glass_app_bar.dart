import 'package:flutter/material.dart';

import 'glass_layer.dart';
import 'theme/app_colors.dart';

/// The one top app bar for every screen: an optional small [eyebrow] line over
/// a one-line [title], muted [meta] on the right, then [actions]. Pushed routes
/// get the back chevron automatically (icon from the theme).
///
/// Transparent at scroll 0; glass once the body has scrolled > 4 dp (solid
/// when glass is off, via [GlassLayer]).
class GlassAppBar extends StatefulWidget implements PreferredSizeWidget {
  const GlassAppBar({
    super.key,
    this.title,
    this.eyebrow,
    this.meta,
    this.actions = const [],
    this.leading,
    this.automaticallyImplyLeading = true,
    this.bottom,
    this.controller,
  });

  final String? title;

  /// Small muted line above the title; a widget so it can tick.
  final Widget? eyebrow;

  /// Right of the title: muted text, badges or progress dots.
  final Widget? meta;
  final List<Widget> actions;

  /// Replaces the automatic back button (e.g. a close button).
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;

  /// Watch this instead of the Scaffold's scroll notifications: for a body
  /// that swaps lists, so the glass state follows the visible one.
  final ScrollController? controller;

  static const threshold = 4.0;
  static const height = 64.0;

  @override
  Size get preferredSize =>
      Size.fromHeight(height + (bottom?.preferredSize.height ?? 0));

  @override
  State<GlassAppBar> createState() => _GlassAppBarState();
}

class _GlassAppBarState extends State<GlassAppBar> {
  ScrollNotificationObserverState? _observer;
  var _scrolled = false;
  // Moves the bar into/out of the glass without rebuilding its subtree
  // (a ticking title StreamBuilder would re-listen its stream).
  final _barKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context)
      ?..addListener(_onScroll);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  // Same filter as Material's AppBar: the body's own vertical scrollable only.
  void _onScroll(ScrollNotification n) {
    if (widget.controller != null ||
        n is! ScrollUpdateNotification ||
        n.depth != 0 ||
        n.metrics.axis != Axis.vertical) {
      return;
    }
    final s = n.metrics.pixels > GlassAppBar.threshold;
    if (s != _scrolled) setState(() => _scrolled = s);
  }

  @override
  Widget build(BuildContext context) {
    final ctl = widget.controller;
    if (ctl == null) return _bar(_scrolled);
    return ListenableBuilder(
      listenable: ctl,
      builder: (context, _) =>
          _bar(ctl.hasClients && ctl.offset > GlassAppBar.threshold),
    );
  }

  Widget _bar(bool scrolled) {
    final w = widget;
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final bar = AppBar(
      key: _barKey,
      toolbarHeight: GlassAppBar.height,
      leading: w.leading,
      automaticallyImplyLeading: w.automaticallyImplyLeading,
      centerTitle: false,
      title: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (w.eyebrow != null)
                  DefaultTextStyle.merge(
                    style: t.labelSmall?.copyWith(color: c.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: w.eyebrow!,
                  ),
                if (w.title != null)
                  Text(
                    w.title!,
                    style: t.headlineSmall?.copyWith(color: c.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (w.meta != null)
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: DefaultTextStyle.merge(
                  style: t.labelMedium?.copyWith(color: c.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: w.meta!,
                ),
              ),
            ),
        ],
      ),
      actions: w.actions,
      bottom: w.bottom,
      backgroundColor: const Color.fromARGB(0, 0, 0, 0),
      surfaceTintColor: const Color.fromARGB(0, 0, 0, 0),
      scrolledUnderElevation: 0,
    );
    return scrolled ? GlassLayer(edge: GlassEdge.bottom, child: bar) : bar;
  }
}
