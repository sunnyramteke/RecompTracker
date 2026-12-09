import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../notifications/notifications.dart';
import '../../ui/ui.dart';

/// The five tab roots in an IndexedStack (via [shell]) with the floating pill.
/// Every other screen is pushed on the root navigator and covers this whole
/// screen, pill included (00_INDEX §Navigation model).
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(contentProvider); // load + validate bundled content at start-up
    _closeStale();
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
              child: widget.shell,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: PillNavBar(
              selectedIndex: widget.shell.currentIndex,
              onSelected: (i) => context.go(AppRoutes.tabs[i]),
            ),
          ),
        ],
      ),
    );
  }
}
