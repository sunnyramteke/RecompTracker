import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../notifications/notifications.dart';
import '../plan/plan.dart';
import '../ui/ui.dart';
import 'db_providers.dart';
import 'providers.dart';
import 'router.dart';
import 'routes.dart';
import 'nav_state.dart';

export 'router.dart' show router;

const disclaimer =
    'This app follows a general plan and does not replace your doctor.';

class RecompApp extends ConsumerWidget {
  const RecompApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Recomp Tracker',
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    routerConfig: router,
  );
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(contentProvider); // load + validate bundled content at start-up
    _closeStale();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDisclaimerOnce());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Rolls the date over (and with it the reminders) when the app returns.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(todayProvider);
      ref.invalidate(nowProvider); // Next Up re-evaluates on resume
      _closeStale();
    }
  }

  /// A session idle for 4 h is closed with the sets logged so far (05).
  void _closeStale() => ref
      .read(databaseProvider)
      .closeStaleSessions(ref.read(clockProvider).now())
      .catchError((Object e) {
        debugPrint('Close stale sessions: $e');
        return 0;
      });

  Future<void> _showDisclaimerOnce() async {
    if (ref.read(appSettingsProvider)[kDisclaimer] == '1' || !mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Before you start'),
        content: const Text(disclaimer),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('I understand'),
          ),
        ],
      ),
    );
    ref.read(appSettingsProvider.notifier).put(kDisclaimer, '1');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(reminderSchedulerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        debugPrint('Reminders not scheduled: $error');
      }
    });
    final pad = MediaQuery.of(context).padding;
    // Content gets the pill clearance as bottom padding so the last item clears it.
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(padding: pad.copyWith(bottom: kNavClearance(context))),
              child: widget.child,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: PillNavBar(
              selectedIndex: ref.watch(selectedTabProvider),
              // go() drops pushed screens and shows the tab root.
              onSelected: (i) => context.go(AppRoutes.tabs[i]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows a spinner while the plan loads and the validation errors if it is bad.
class PlanBuilder extends ConsumerWidget {
  const PlanBuilder({super.key, required this.builder});
  final Widget Function(BuildContext context, Plan plan) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(planProvider)
      .when(
        data: (plan) => builder(context, plan),
        loading: () => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading'),
        ),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          message: 'Plan could not be loaded\n\n$e',
        ),
      );
}
