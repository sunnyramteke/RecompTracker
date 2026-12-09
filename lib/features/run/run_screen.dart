import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../engine/running.dart';
import '../../ui/glass_app_bar.dart';

/// `run_log.type` values (SPEC §6).
const runLogType = {
  RunKind.runWalk: 'runwalk',
  RunKind.easy: 'easy',
  RunKind.intervals: 'interval',
  RunKind.repeats: 'interval',
  RunKind.tempo: 'tempo',
  RunKind.long: 'long',
  RunKind.test: 'test',
};

/// Interval timer + manual entry (SPEC §7 Run). Segments come from [runSegments];
/// without any it is a plain stopwatch.
class RunScreen extends ConsumerStatefulWidget {
  const RunScreen({
    super.key,
    required this.kind,
    required this.description,
    this.orSport = false,
  });
  final RunKind kind;
  final String description;
  final bool orSport; // LONG_RUN_OR_SPORT: offer a sport instead of the run

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  late final segments = runSegments(widget.description);
  // shortcut: a wake lock keeps the screen on while timing instead of a foreground service,
  // so cues stop if the user locks the phone; upgrade if that bites on real runs.
  bool _sport = false;
  final _total = Stopwatch();
  final _segment = Stopwatch();
  Timer? _ticker;
  (int, int)? _shown; // (total s, segment s) last painted
  int _index = 0;
  final _distance = TextEditingController();
  final _minutes = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _keepAwake(false);
    _ticker?.cancel();
    _distance.dispose();
    _minutes.dispose();
    _notes.dispose();
    super.dispose();
  }

  bool get _done => segments.isNotEmpty && _index >= segments.length;
  int? get _remaining {
    if (_done || segments.isEmpty) return null;
    final s = segments[_index].seconds;
    return s == null ? null : s - _segment.elapsed.inSeconds;
  }

  // A failed wake lock only costs the screen-on convenience, so it never blocks the timer.
  void _keepAwake(bool on) =>
      WakelockPlus.toggle(enable: on)
          .catchError((Object e) => debugPrint('Wake lock: $e'));

  void _toggle() {
    _keepAwake(!_total.isRunning);
    if (_total.isRunning) {
      _total.stop();
      _segment.stop();
      _ticker?.cancel();
    } else {
      _total.start();
      _segment.start();
      _ticker = Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => _tick(),
      );
    }
    setState(() {});
  }

  // Polls at 250 ms for a prompt segment cue but rebuilds only when a shown second changes.
  void _tick() {
    final left = _remaining;
    final advanced = left != null && left <= 0;
    if (advanced) _next();
    final shown = (_total.elapsed.inSeconds, _segment.elapsed.inSeconds);
    if (!advanced && shown == _shown) return;
    _shown = shown;
    setState(() {});
  }

  void _next() {
    if (_done) return;
    HapticFeedback.vibrate();
    SystemSound.play(SystemSoundType.alert);
    _segment.reset();
    _index++;
    if (_done) {
      _keepAwake(false);
      _total.stop();
      _segment.stop();
      _ticker?.cancel();
      _minutes.text = _fmtMin(_total.elapsed);
    }
  }

  String _fmtMin(Duration d) => (d.inSeconds / 60).toStringAsFixed(1);

  String _clock(int seconds) {
    final s = seconds.abs();
    return '${seconds < 0 ? '-' : ''}${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _saveSport() async {
    final minutes = int.tryParse(_minutes.text);
    if (minutes == null || minutes <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter the minutes played')));
      return;
    }
    final db = ref.read(databaseProvider);
    await db
        .into(db.activityLog)
        .insert(
          ActivityLogCompanion.insert(
            date: dateKey(ref.read(todayProvider)),
            type: 'sport',
            minutes: Value(minutes),
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    final minutes =
        double.tryParse(_minutes.text) ??
        (_total.elapsed.inSeconds > 0 ? _total.elapsed.inSeconds / 60 : null);
    final km = double.tryParse(_distance.text);
    if (minutes == null && km == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a distance or a time')),
      );
      return;
    }
    await ref
        .read(databaseProvider)
        .into(ref.read(databaseProvider).runLog)
        .insert(
          RunLogCompanion.insert(
            date: dateKey(ref.read(todayProvider)),
            type: runLogType[widget.kind]!,
            distanceKm: Value(km),
            durationMin: Value(minutes),
            notes: Value(
              _notes.text.trim().isEmpty
                  ? widget.description
                  : _notes.text.trim(),
            ),
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  List<Widget> _sportForm(TextTheme text) => [
    Text('Log sport', style: text.titleMedium),
    TextField(
      controller: _minutes,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Minutes played'),
    ),
    const SizedBox(height: 16),
    FilledButton(onPressed: _saveSport, child: const Text('Save sport')),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final left = _remaining;
    final current = _done
        ? 'Done'
        : segments.isEmpty
        ? 'Stopwatch'
        : segments[_index].label;
    return Scaffold(
      appBar: const GlassAppBar(title: 'Run'),
      body: ListView(
        padding: const EdgeInsets.all(16)
            .copyWith(bottom: 16 + MediaQuery.paddingOf(context).bottom),
        children: [
          if (widget.orSport)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Run'),
                    icon: Icon(Icons.directions_run),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Sport'),
                    icon: Icon(Icons.sports_soccer),
                  ),
                ],
                selected: {_sport},
                onSelectionChanged: (v) => setState(() => _sport = v.first),
              ),
            ),
          if (_sport)
            ..._sportForm(text)
          else ...[
            Text(widget.description, style: text.titleMedium),
            const SizedBox(height: 24),
            Center(child: Text(current, style: text.headlineSmall)),
            Center(
              child: Text(
                left != null ? _clock(left) : _clock(_total.elapsed.inSeconds),
                style: text.displayLarge,
                semanticsLabel: left != null
                    ? '${_clock(left)} left'
                    : '${_clock(_total.elapsed.inSeconds)} elapsed',
              ),
            ),
            if (left != null)
              Center(child: Text('Total ${_clock(_total.elapsed.inSeconds)}')),
            if (!_done && segments.isNotEmpty && _index + 1 < segments.length)
              Center(child: Text('Next: ${segments[_index + 1].label}')),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_done)
                  FilledButton.icon(
                    onPressed: _toggle,
                    icon: Icon(
                      _total.isRunning ? Icons.pause : Icons.play_arrow,
                    ),
                    label: Text(
                      _total.isRunning
                          ? 'Pause'
                          : (_total.elapsed == Duration.zero
                                ? 'Start'
                                : 'Resume'),
                    ),
                  ),
                if (!_done && segments.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _total.isRunning ? () => setState(_next) : null,
                    icon: const Icon(Icons.skip_next),
                    label: const Text('Next'),
                  ),
                ],
              ],
            ),
            const Divider(height: 40),
            Text('Log run', style: text.titleMedium),
            TextField(
              controller: _distance,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Distance, km'),
            ),
            TextField(
              controller: _minutes,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Time, min',
                helperText: _total.elapsed > Duration.zero
                    ? 'Blank uses the timer (${_fmtMin(_total.elapsed)} min)'
                    : null,
              ),
            ),
            TextField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save run')),
          ],
        ],
      ),
    );
  }
}
