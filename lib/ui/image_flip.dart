import 'dart:async';

import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

/// Decode width for full-width guide photos; the player precaches at the same
/// width so the image cache hits.
int guideImageWidth(BuildContext context) {
  final mq = MediaQuery.of(context);
  return (mq.size.width * mq.devicePixelRatio).round().clamp(1, 4096);
}

/// Cross-fades the start/finish photos: 1.2 s hold, 300 ms fade. Tap pauses or
/// plays, swipe steps. With animations disabled both photos show side by side.
class ImageFlip extends StatefulWidget {
  const ImageFlip({
    super.key,
    required this.images,
    required this.placeholder,
    this.captions = const ['Start', 'Finish'],
  });
  final List<String> images;
  final Widget placeholder;
  final List<String> captions;

  @override
  State<ImageFlip> createState() => _ImageFlipState();
}

class _ImageFlipState extends State<ImageFlip> {
  static const hold = Duration(milliseconds: 1200);
  static const fade = Duration(milliseconds: 300);
  int _i = 0;
  bool _playing = true;
  Timer? _timer;

  int get _n => widget.images.length;

  void _schedule() {
    _timer?.cancel();
    if (_playing && _n > 1) {
      _timer = Timer.periodic(hold + fade, (_) => _step(1));
    }
  }

  void _step(int d) => setState(() => _i = (_i + d) % _n);

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _img(BuildContext context, String path) => Image.asset(
    path,
    fit: BoxFit.cover,
    cacheWidth: guideImageWidth(context),
    errorBuilder: (_, _, _) => widget.placeholder,
    gaplessPlayback: true,
  );

  @override
  Widget build(BuildContext context) {
    if (_n == 0) {
      return AspectRatio(aspectRatio: 16 / 10, child: widget.placeholder);
    }
    final still = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(AppRadius.card);
    if (still && _n > 1) {
      return Row(
        children: [
          for (final (i, p) in widget.images.indexed)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: radius,
                      child: AspectRatio(
                        aspectRatio: 3 / 2,
                        child: _img(context, p),
                      ),
                    ),
                    Text(_caption(i)),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        _playing = !_playing;
        _schedule();
      }),
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v == 0 || _n < 2) return;
        _playing = false;
        _schedule();
        _step(v < 0 ? 1 : _n - 1);
      },
      child: Semantics(
        label:
            'Exercise photo, ${_caption(_i)}. Tap to ${_playing ? 'pause' : 'play'}',
        child: Column(
          children: [
            ClipRRect(
              borderRadius: radius,
              child: AspectRatio(
                aspectRatio: 3 / 2,
                child: AnimatedSwitcher(
                  duration: fade,
                  child: KeyedSubtree(
                    key: ValueKey(_i),
                    child: SizedBox.expand(
                      child: _img(context, widget.images[_i]),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(_caption(_i)),
          ],
        ),
      ),
    );
  }

  String _caption(int i) =>
      i < widget.captions.length ? widget.captions[i] : '';
}

/// Muscle-group icon on a tonal surface: no photo, loading, or a missing file.
class ExercisePlaceholder extends StatelessWidget {
  const ExercisePlaceholder({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fitness_center, size: 40, color: scheme.outline),
            if (label != null) Text(label!, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
