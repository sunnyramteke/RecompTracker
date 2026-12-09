import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../ui/ui.dart';

/// Full-screen 4-minute craving timer (07 Smoking, US-46). Route: /more/smoking/craving.
class CravingScreen extends ConsumerStatefulWidget {
  const CravingScreen({super.key});

  @override
  ConsumerState<CravingScreen> createState() => _CravingScreenState();
}

const _actions = {
  'water': 'Drink water',
  'squats': '10 squats',
  'walk': 'Walk 5 min',
};

class _CravingScreenState extends ConsumerState<CravingScreen> {
  // Wall-clock end time: the countdown stays right after screen-off or background.
  late final DateTime _start = ref.read(clockProvider).now();
  late final DateTime _end = _start.add(const Duration(minutes: 4));
  late final Timer _tick;
  String? _action;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _finish({required bool resisted}) async {
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider).now();
    final date = dateKey(ref.read(todayProvider));
    await db.logCraving(date, now, resisted: resisted, action: _action);
    if (!resisted) await db.logCigarette(date, now);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resisted
              ? 'Craving resisted. Nice work.'
              : 'Logged. The next craving is a fresh start.',
        ),
      ),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.read(clockProvider).now();
    final left = _end.difference(now).inSeconds;
    final text = Theme.of(context).textTheme;
    final accent = AppColors.of(context).habits;

    if (left <= 0) {
      _tick.cancel();
      return Scaffold(
        appBar: AppBar(title: const Text('Craving')),
        body: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Craving passed?',
                style: text.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                onPressed: () => _finish(resisted: true),
                child: const Text('Yes'),
              ),
              const SizedBox(height: AppSpace.m),
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                onPressed: () => _finish(resisted: false),
                child: const Text('No, I smoked'),
              ),
            ],
          ),
        ),
      );
    }

    // 10 s breath: 4 s in, 6 s out, from the same wall clock.
    final inhale = now.difference(_start).inSeconds % 10 < 4;
    return Scaffold(
      appBar: AppBar(title: const Text('Craving')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          children: [
            Text(
              '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}',
              style: text.displayMedium,
            ),
            const Text('Cravings pass in a few minutes. Ride this one out.'),
            Expanded(
              child: Center(
                child: AnimatedScale(
                  scale: inhale ? 1 : 0.6,
                  duration: AppMotion.of(
                    context,
                    Duration(seconds: inhale ? 4 : 6),
                  ),
                  curve: Curves.easeInOut,
                  child: Container(
                    width: 200,
                    height: 200,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.25),
                    ),
                    child: Text(
                      inhale ? 'Breathe in' : 'Breathe out',
                      style: text.titleLarge,
                    ),
                  ),
                ),
              ),
            ),
            Wrap(
              spacing: AppSpace.s,
              children: [
                for (final MapEntry(key: id, value: label) in _actions.entries)
                  ChoiceChip(
                    label: Text(label),
                    selected: _action == id,
                    onSelected: (on) =>
                        setState(() => _action = on ? id : null),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
