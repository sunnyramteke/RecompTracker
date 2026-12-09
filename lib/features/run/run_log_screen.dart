import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../data/database.dart';
import '../../data/progress_queries.dart';
import '../../ui/ui.dart';

/// Every logged run, newest first.
final runLogProvider = FutureProvider.autoDispose<List<RunLogData>>(
  (ref) async => (await ref.watch(databaseProvider).runs()).reversed.toList(),
);

class RunLogScreen extends ConsumerWidget {
  const RunLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Run log')),
    body: ref
        .watch(runLogProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(icon: Icons.error_outline, message: '$e'),
          data: (runs) => runs.isEmpty
              ? const EmptyState(
                  icon: Icons.directions_run,
                  message: 'No runs logged yet. Run-walks start in week 3.',
                )
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.screen,
                    AppSpace.s,
                    AppSpace.screen,
                    kNavClearance(context),
                  ),
                  children: [
                    ListCard(
                      children: [
                        for (final r in runs)
                          ListRow(
                            title: '${r.date} · ${r.type}',
                            subtitle: r.notes,
                            trailing: [
                              if (r.distanceKm != null) '${r.distanceKm} km',
                              if (r.durationMin != null)
                                '${r.durationMin!.round()} min',
                            ].join(' · '),
                          ),
                      ],
                    ),
                  ],
                ),
        ),
  );
}
