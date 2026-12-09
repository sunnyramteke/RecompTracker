import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/day_timeline.dart';
import 'package:recomp_tracker/engine/next_up.dart';
import 'package:recomp_tracker/features/today/today_snapshot.dart';
import 'package:recomp_tracker/widget/home_widget_sync.dart';

TodaySnapshot _snap(NextUp n) => TodaySnapshot(
  timeline: const [],
  nextUp: n,
  protein: const RingValue(46, 125),
  steps: const RingValue(3200, 7000),
  water: const RingValue(1.2, 3),
  cigarettes: 7,
  cigaretteTarget: 9,
);

void main() {
  test(
    'meal Next Up opens the meal detail with its time and an Open button',
    () {
      const lunch = TimelineItem(
        key: 'meal:lunch',
        kind: TimelineKind.meal,
        minute: 13 * 60 + 30,
        title: 'Lunch (tiffin)',
        mealSlot: 'lunch',
      );
      final d = widgetData(
        _snap(
          const NextUp(
            NextUpKind.meal,
            item: lunch,
            title: 'Lunch (tiffin)',
            minute: 13 * 60 + 30,
          ),
        ),
      );
      expect(d['title'], 'Lunch (tiffin)');
      expect(d['time'], '13:30');
      expect(d['uri'], 'recomp://app/food/meal/lunch');
      expect(d['action'], 'Open');
      expect(d['action_log'], false);
      expect(d['protein'], '46 g · 79 to go');
      expect(d['steps'], '3.2k · 3.8k to go');
      expect(d['water'], '1.2 L · 1.8 to go');
      expect(d['cigarettes'], 'Cigarettes 7 of 9');
    },
  );

  test('nothing due: Log cigarette button, opens Today', () {
    final d = widgetData(_snap(const NextUp(NextUpKind.none)));
    expect(d['title'], 'All done for today');
    expect(d['time'], '');
    expect(d['uri'], 'recomp://app/today');
    expect(d['action'], 'Log cigarette');
    expect(d['action_log'], true);
  });

  test('each Next Up kind maps to an existing route', () {
    String path(NextUpKind k) => nextUpPath(NextUp(k));
    expect(path(NextUpKind.checkIn), '/more/checkin');
    expect(path(NextUpKind.shopping), '/food/shopping');
    expect(path(NextUpKind.meal), '/today'); // no slot known
    for (final k in [
      NextUpKind.stop,
      NextUpKind.weighIn,
      NextUpKind.session,
      NextUpKind.item,
    ]) {
      expect(path(k), '/today');
    }
  });

  test('a met or zero target reads done', () {
    final s = TodaySnapshot(
      timeline: const [],
      nextUp: const NextUp(NextUpKind.none),
      protein: const RingValue(140, 125),
      steps: const RingValue(0, 0),
      water: const RingValue(0, 3),
      cigarettes: 0,
      cigaretteTarget: 0,
    );
    final d = widgetData(s);
    expect(d['protein'], '140 g · done');
    expect(d['steps'], '0 · done');
    expect(d['water'], '0 L · 3 to go');
  });
}
