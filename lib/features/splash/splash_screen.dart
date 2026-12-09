import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app.dart' show disclaimer;
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../ui/ui.dart';
import '../settings/settings_screen.dart' show importPlanFile;

/// "Loading your plan…" shows after this (08 rule 4).
const kSplashSlowAfter = Duration(seconds: 2);

/// Start-up gives up after this and shows the timeout card (08 rule 7).
const kSplashTimeout = Duration(seconds: 10);

enum SplashFailure { plan, database, timeout }

/// Start-up screen (08, `prototypes/phase3_prototype_splash.html`). The mark sits
/// where Android's native splash drew it; the wordmark fades in; the app leaves
/// as soon as the database and plan are ready (no minimum display time).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  int _attempt = 0;
  bool _slow = false, _firstLaunch = false;
  (SplashFailure, String)? _failure;
  Timer? _slowTimer, _timeoutTimer;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _slowTimer?.cancel();
    _timeoutTimer?.cancel();
  }

  Future<void> _boot() async {
    final attempt = ++_attempt;
    _cancelTimers();
    _slowTimer = Timer(kSplashSlowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
    _timeoutTimer = Timer(
      kSplashTimeout,
      () => _fail(attempt, SplashFailure.timeout, ''),
    );
    try {
      final stored = await ref.read(databaseProvider).allSettings();
      ref.read(appSettingsProvider.notifier).absorb(stored);
    } catch (e) {
      return _fail(attempt, SplashFailure.database, '$e');
    }
    try {
      await ref.read(planProvider.future);
    } catch (e) {
      return _fail(attempt, SplashFailure.plan, '$e');
    }
    if (attempt != _attempt || !mounted || _failure != null) return;
    _cancelTimers();
    if (ref.read(appSettingsProvider)[kDisclaimer] == '1') {
      context.go(AppRoutes.today);
    } else {
      setState(() => _firstLaunch = true);
    }
  }

  void _fail(int attempt, SplashFailure f, String detail) {
    if (attempt != _attempt || !mounted || _failure != null) return;
    _cancelTimers();
    setState(() => _failure = (f, detail));
  }

  void _retry() {
    ref.invalidate(planProvider); // a hung or bad load starts over
    setState(() {
      _failure = null;
      _slow = false;
    });
    _boot();
  }

  void _accept() {
    ref.read(appSettingsProvider.notifier).put(kDisclaimer, '1');
    context.go(AppRoutes.today);
  }

  Future<void> _import() async {
    if (await importPlanFile(context, ref, 0) && mounted) _retry();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final card = switch (_failure) {
      (final f, final detail) => _FailureCard(
        key: ValueKey(f),
        failure: f,
        detail: detail,
        onRetry: _retry,
        onImport: _import,
      ),
      null when _firstLaunch => _FirstLaunchCard(onAccept: _accept),
      null => null,
    };
    final motion = reduce ? Duration.zero : AppMotion.medium;
    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        children: [
          // Without a card this fills the window, so the mark is centred
          // exactly as the native splash drew it; a card re-centres it above.
          Expanded(
            child: Center(
              child: _Group(slow: _slow && _failure == null, reduce: reduce),
            ),
          ),
          AnimatedSize(
            duration: motion,
            curve: AppMotion.curve,
            child: AnimatedSwitcher(
              duration: motion,
              switchInCurve: AppMotion.curve,
              transitionBuilder: (child, a) => SlideTransition(
                position: Tween(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(a),
                child: child,
              ),
              child: card == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      key: card.key,
                      padding: EdgeInsets.fromLTRB(
                        AppSpace.screen,
                        0,
                        AppSpace.screen,
                        AppSpace.xl + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: card,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mark (fixed, 96 dp) with the wordmark and status hanging below it, so the
/// wordmark never moves the mark.
class _Group extends StatelessWidget {
  const _Group({required this.slow, required this.reduce});
  final bool slow, reduce;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return SizedBox.square(
      dimension: 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const _Mark(),
          Positioned(
            top: 96 + AppSpace.xl,
            left: -120,
            right: -120,
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduce ? 1 : 0, end: 1),
                  duration: AppMotion.fast,
                  curve: AppMotion.curve,
                  builder: (_, v, child) => Opacity(opacity: v, child: child),
                  child: Text(
                    'Recomp',
                    style: AppText.wordmark.copyWith(color: c.ink),
                  ),
                ),
                const SizedBox(height: AppSpace.l),
                Opacity(
                  opacity: slow ? 1 : 0,
                  child: Semantics(
                    liveRegion: slow,
                    child: Text(
                      'Loading your plan…',
                      style: t.labelSmall?.copyWith(color: c.muted),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Three bars: Training / Food / Habits. Mirrors `res/drawable/splash_mark.xml`.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    Widget bar(double top, double width, Color color) => Positioned(
      left: 12,
      top: top,
      child: Container(
        width: width,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
    return ExcludeSemantics(
      child: Stack(
        children: [
          bar(12, 72, c.training),
          bar(40, 56, c.food),
          bar(68, 40, c.habits),
        ],
      ),
    );
  }
}

class _SplashCard extends StatelessWidget {
  const _SplashCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.l),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(AppRadius.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.s10,
        children: children,
      ),
    ),
  );
}

class _FirstLaunchCard extends StatelessWidget {
  const _FirstLaunchCard({required this.onAccept});
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) => _SplashCard(
    children: [
      const SectionLabel('Before you start'),
      Text(disclaimer, style: Theme.of(context).textTheme.bodyLarge),
      AppButton(label: 'I understand', large: true, onPressed: onAccept),
    ],
  );
}

class _FailureCard extends StatelessWidget {
  const _FailureCard({
    super.key,
    required this.failure,
    required this.detail,
    required this.onRetry,
    required this.onImport,
  });
  final SplashFailure failure;
  final String detail;
  final VoidCallback onRetry, onImport;

  static const _restart =
      'Close the app and try again. If it keeps happening, restore your last '
      'export.';

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final (title, body) = switch (failure) {
      SplashFailure.plan => ('Plan couldn’t load', detail),
      SplashFailure.database => ('Your data couldn’t be opened', _restart),
      SplashFailure.timeout => ('Starting took too long', _restart),
    };
    return _SplashCard(
      children: [
        Row(
          spacing: AppSpace.s,
          children: [
            Icon(Icons.warning_amber_rounded, color: c.warning),
            Expanded(child: Text(title, style: t.titleMedium)),
          ],
        ),
        Text(
          body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: t.bodyMedium?.copyWith(color: c.muted),
        ),
        AppButton(label: 'Try again', large: true, onPressed: onRetry),
        if (failure == SplashFailure.plan)
          AppButton(
            label: 'Import plan file',
            variant: AppButtonVariant.secondary,
            onPressed: onImport,
          ),
      ],
    );
  }
}
