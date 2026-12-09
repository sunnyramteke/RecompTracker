import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../ui/ui.dart';

/// Full-screen 4-minute craving timer (07 Craving timer). Route: /more/smoking/craving.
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
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!ref.read(clockProvider).now().isBefore(_end)) {
        _finish(resisted: true);
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _finish({required bool resisted}) async {
    if (_done) return;
    _done = true;
    _tick.cancel();
    final db = ref.read(databaseProvider);
    final now = ref.read(clockProvider).now();
    final date = dateKey(ref.read(todayProvider));
    await db.logCraving(date, now, resisted: resisted, action: _action);
    if (!resisted) await db.logCigarette(date, now);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(resisted ? 'Craving resisted · logged' : 'Logged'),
      ),
    );
    Navigator.of(context).maybePop();
  }

  Future<void> _endNow() async {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final smoked = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: c.surface,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Did you have a cigarette?', style: text.titleLarge),
              const SizedBox(height: AppSpace.l),
              AppButton(
                label: 'Yes',
                large: true,
                onPressed: () => Navigator.pop(ctx, true),
              ),
              const SizedBox(height: AppSpace.s),
              AppButton(
                label: 'No',
                large: true,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.pop(ctx, false),
              ),
            ],
          ),
        ),
      ),
    );
    if (smoked != null) await _finish(resisted: !smoked);
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.read(clockProvider).now();
    final left = _end.difference(now).inSeconds.clamp(0, 240);
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);

    // 10 s breath: 4 s in, 6 s out, from the same wall clock.
    final inhale = now.difference(_start).inSeconds % 10 < 4;
    final circle = Container(
      width: 180,
      height: 180,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.surface2),
      child: Text(
        inhale ? 'Breathe in' : 'Breathe out',
        style: text.titleLarge?.copyWith(color: c.ink),
      ),
    );
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            children: [
              Text(
                'CRAVINGS PASS IN A FEW MINUTES',
                style: text.labelSmall?.copyWith(color: c.muted),
                textAlign: TextAlign.center,
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        still
                            ? circle
                            : AnimatedScale(
                                scale: inhale ? 1.25 : 1,
                                duration: Duration(seconds: inhale ? 4 : 6),
                                curve: Curves.easeInOut,
                                child: circle,
                              ),
                        const SizedBox(height: AppSpace.xl),
                        Text(
                          '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}',
                          style: tabular(text.displayMedium),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpace.s,
                children: [
                  for (final MapEntry(key: id, value: label)
                      in _actions.entries)
                    SelectChip(
                      label: label,
                      selected: _action == id,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _action = _action == id ? null : id);
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.l),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'End now',
                      large: true,
                      variant: AppButtonVariant.secondary,
                      onPressed: _endNow,
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: AppButton(
                      label: 'It passed',
                      large: true,
                      onPressed: () => _finish(resisted: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
