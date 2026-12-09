import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/db_providers.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart';
import '../../core/clock.dart' show parseDate;
import '../../data/database.dart';

/// A daily_log field: label, allowed range, decimals allowed.
typedef _Field = ({String label, num min, num max, bool decimal});

const _fields = <String, _Field>{
  'weight': (label: 'Weight (kg)', min: 30, max: 250, decimal: true),
  'hr': (label: 'Waking HR (bpm)', min: 30, max: 220, decimal: false),
  'sleep': (label: 'Sleep (h)', min: 0, max: 16, decimal: true),
  'steps': (label: 'Steps', min: 0, max: 100000, decimal: false),
  'water': (label: 'Water (L)', min: 0, max: 10, decimal: true),
  'cigs': (label: 'Cigarettes', min: 0, max: 100, decimal: false),
  'energy': (label: 'Energy (1–10)', min: 1, max: 10, decimal: false),
};

/// Morning entry and edits of past days (SPEC §6 `daily_log`, §7 Daily log).
class DailyLogScreen extends ConsumerStatefulWidget {
  const DailyLogScreen({super.key, this.date});
  final String? date; // 'yyyy-MM-dd'; today when null

  @override
  ConsumerState<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends ConsumerState<DailyLogScreen> {
  final _form = GlobalKey<FormState>();
  final _c = {
    for (final k in [..._fields.keys, 'notes']) k: TextEditingController(),
  };
  late DateTime _date = DateTime.tryParse(widget.date ?? '') == null
      ? ref.read(todayProvider)
      : parseDate(widget.date!);
  String? _loadedFor;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(DailyLogData? r) {
    String s(num? v) =>
        v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : '$v');
    _c['weight']!.text = s(r?.weightKg);
    _c['hr']!.text = s(r?.wakingHr);
    _c['sleep']!.text = s(r?.sleepH);
    _c['steps']!.text = s(r?.steps);
    _c['water']!.text = s(r?.waterL);
    _c['cigs']!.text = s(r?.cigarettes);
    _c['energy']!.text = s(r?.energy_1_10);
    _c['notes']!.text = r?.notes ?? '';
  }

  String? _validate(_Field f, String? v) {
    if (v == null || v.trim().isEmpty) return null; // every field is optional
    final n = num.tryParse(v.trim());
    if (n == null || (!f.decimal && n is! int)) {
      return f.decimal ? 'Enter a number' : 'Enter a whole number';
    }
    if (n < f.min || n > f.max) return 'Enter ${f.min}–${f.max}';
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    double? d(String k) => double.tryParse(_c[k]!.text.trim());
    int? i(String k) => int.tryParse(_c[k]!.text.trim());
    final notes = _c['notes']!.text.trim();
    final db = ref.read(databaseProvider);
    await db.upsertDaily(
      dateKey(_date),
      DailyLogCompanion(
        weightKg: Value(d('weight')),
        wakingHr: Value(i('hr')),
        sleepH: Value(d('sleep')),
        steps: Value(i('steps')),
        waterL: Value(d('water')),
        energy_1_10: Value(i('energy')),
        notes: Value(notes.isEmpty ? null : notes),
      ),
    );
    await db.setCigarettes(
      dateKey(_date),
      i('cigs'),
    ); // keeps cigarette_log in step
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved ${DateFormat('d MMM').format(_date)}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = dateKey(_date);
    final row = ref.watch(dayLogProvider(key));
    if (_loadedFor != key && row.hasValue) {
      _loadedFor = key;
      _fill(row.value);
    }
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily log'),
        actions: [
          AppButton(
            onPressed: _save,
            icon: Icons.save,
            label: 'Save',
            variant: AppButtonVariant.text,
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16)
              .copyWith(bottom: 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(DateFormat('EEEE d MMMM yyyy').format(_date)),
              subtitle: _date == today ? const Text('Today') : null,
              trailing: const Icon(Icons.edit_calendar),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2026),
                  lastDate: today,
                );
                if (picked != null) {
                  setState(
                    () => _date = DateTime.utc(
                      picked.year,
                      picked.month,
                      picked.day,
                    ),
                  );
                }
              },
            ),
            for (final MapEntry(key: k, value: f) in _fields.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextFormField(
                  controller: _c[k],
                  decoration: InputDecoration(labelText: f.label),
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: f.decimal,
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (v) => _validate(f, v),
                ),
              ),
            TextFormField(
              controller: _c['notes'],
              decoration: const InputDecoration(
                labelText: 'Notes (pain, acidity, bloating…)',
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
