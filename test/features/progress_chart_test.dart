import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/features/progress/progress_chart.dart';
import 'package:recomp_tracker/ui/theme/app_theme.dart';

final start = DateTime.utc(2026, 12, 7);

Future<void> pumpChart(
  WidgetTester tester,
  List<FlSpot> spots, {
  List<int> deload = const [],
  bool band = false,
  Brightness brightness = Brightness.light,
  double scale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: buildTheme(brightness),
    builder: (c, w) => MediaQuery(
      data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
      child: w!,
    ),
    home: Scaffold(
      body: ProgressChart(
        title: 'Weight',
        start: start,
        legend: const ['Weight'],
        lines: [ChartLine(spots, Colors.blue, dots: true)],
        deloadWeeks: deload,
        band: band
            ? (
                const [FlSpot(0, 66), FlSpot(84, 62)],
                const [FlSpot(0, 66), FlSpot(84, 63)],
              )
            : null,
        targets: const [85],
        markers: const [84],
      ),
    ),
  ),
);

LineChartData data(WidgetTester tester) =>
    tester.widget<LineChart>(find.byType(LineChart)).data;

void main() {
  testWidgets('0 points: empty state, no chart', (tester) async {
    await pumpChart(tester, const [], band: true);
    expect(find.text('No data yet'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('1 point renders', (tester) async {
    await pumpChart(tester, const [FlSpot(3, 65.2)], band: true);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('365 points render, with the band and deload shading', (
    tester,
  ) async {
    await pumpChart(
      tester,
      [for (var i = 0; i < 365; i++) FlSpot(i.toDouble(), 66 - i / 100)],
      deload: const [8, 14, 20, 26, 30, 36, 42, 48],
      band: true,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final d = data(tester);
    expect(d.lineBarsData, hasLength(3)); // data + band low/high
    expect(d.betweenBarsData.single.fromIndex, 1);
    final shaded = d.rangeAnnotations.verticalRangeAnnotations;
    expect(shaded, hasLength(8));
    expect((shaded.first.x1, shaded.first.x2), (49, 56)); // week 8
  });

  test('no line across gaps over 7 days', () {
    final out = withGaps(const [
      FlSpot(0, 1),
      FlSpot(7, 2),
      FlSpot(15, 3),
      FlSpot(16, 4),
    ]);
    expect(out.map((s) => s.isNull()), [false, false, true, false, false]);
  });

  for (final b in Brightness.values) {
    testWidgets('golden ${b.name}', (tester) async {
      await pumpChart(
        tester,
        [for (var i = 0; i < 20; i++) FlSpot(i.toDouble(), 66 - i / 10)],
        brightness: b,
        band: true,
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ProgressChart),
        matchesGoldenFile('goldens/progress_chart_${b.name}.png'),
      );
    });
  }

  testWidgets('130% text: no overflow, legend has a marker glyph', (
    tester,
  ) async {
    await pumpChart(
      tester,
      [for (var i = 0; i < 20; i++) FlSpot(i.toDouble(), 66 - i / 10)],
      scale: 1.3,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('● Weight'), findsOneWidget);
  });
}
