import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/clock.dart' show weekdayShort;
import '../../engine/shopping.dart';
import 'shopping_providers.dart';

const _periodLabels = {
  PeriodType.week: '1 week',
  PeriodType.twoWeeks: '2 weeks',
  PeriodType.month: 'Month (4 weeks)',
  PeriodType.calendarMonth: 'Calendar month',
};

/// Settings section: shopping day, default period, people (1-4), freezer,
/// home-made curd (03 Settings, US-41). Already placed in Settings.
class ShoppingSettingsSection extends ConsumerWidget {
  const ShoppingSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(shoppingSettingsProvider);
    final put = ref.read(appSettingsProvider.notifier).put;
    Widget dropdown<T>(
      String title,
      String key,
      T value,
      Map<T, String> options,
    ) => ListTile(
      title: Text(title),
      trailing: DropdownButton<T>(
        value: value,
        onChanged: (v) => put(key, v is PeriodType ? v.name : '$v'),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
      ),
    );

    return Column(
      children: [
        ListTile(
          title: Text(
            'Shopping',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        dropdown('Shopping day', kShopDay, s.shoppingWeekday, {
          for (var d = 1; d <= 7; d++) d: weekdayShort[d - 1],
        }),
        dropdown(
          'Default period',
          kShopPeriod,
          ref.watch(defaultPeriodProvider),
          _periodLabels,
        ),
        dropdown('People eating this plan', kShopPeople, s.people, {
          for (var n = 1; n <= 4; n++) n: '$n',
        }),
        SwitchListTile(
          title: const Text('I have a freezer'),
          value: s.freezer,
          onChanged: (on) => put(kShopFreezer, on ? '1' : '0'),
        ),
        SwitchListTile(
          title: const Text('I set curd at home'),
          value: s.homeCurd,
          onChanged: (on) => put(kShopHomeCurd, on ? '1' : '0'),
        ),
      ],
    );
  }
}
