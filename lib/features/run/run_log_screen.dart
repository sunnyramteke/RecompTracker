import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stub (US-63): the owning story fills this screen.
class RunLogScreen extends ConsumerWidget {
  const RunLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Run log')),
    body: const Center(child: Text('Coming soon')),
  );
}
