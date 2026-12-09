import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stub (US-63): the owning story fills this screen.
class ChartScreen extends ConsumerWidget {
  const ChartScreen({super.key, required this.metric});
  final String metric; // weight waist lifts cigarettes steps sleep water

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Chart')),
    body: const Center(child: Text('Coming soon')),
  );
}
