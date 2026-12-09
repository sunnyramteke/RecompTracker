import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stub (US-63): the owning story fills this screen.
class SessionSummaryRoute extends ConsumerWidget {
  const SessionSummaryRoute({super.key, required this.sessionId});
  final int sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Summary')),
    body: const Center(child: Text('Coming soon')),
  );
}
