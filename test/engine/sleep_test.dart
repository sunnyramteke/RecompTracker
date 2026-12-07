import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/sleep.dart';

void main() {
  test('sleep hours cross midnight', () {
    expect(sleepHours('23:00', '06:30'), 7.5);
    expect(sleepHours('00:30', '07:00'), 6.5);
    expect(sleepHours('22:15', '22:15'), 0);
    expect(sleepHours('21:45', '05:00'), 7.25);
  });

  test('weekly insight: overall, class nights vs other nights', () {
    // Logged the morning after: Tue 2026-12-22 covers Mon night.
    final hours = {
      '2026-12-22': 6.0, // Mon night (class)
      '2026-12-23': 8.0, // Tue night
      '2026-12-24': 5.0, // Wed night (class)
      '2026-12-25': 7.0, // Thu night
    };
    final i = sleepInsight(hours, {'Mon', 'Wed'});
    expect(i.average, 6.5);
    expect(i.classNights, 5.5);
    expect(i.otherNights, 7.5);
  });

  test('empty groups are null', () {
    expect(sleepInsight({}, {'Mon'}).average, isNull);
    final i = sleepInsight({'2026-12-23': 7.0}, {});
    expect(i.average, 7.0);
    expect(i.classNights, isNull);
    expect(i.otherNights, 7.0);
  });
}
