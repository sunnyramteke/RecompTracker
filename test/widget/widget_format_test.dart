import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/widget/widget_format.dart' as f;

void main() {
  test('spec examples', () {
    expect(f.protein(84, 125), '84 g · 41 to go');
    expect(f.steps(3200, 7000), '3.2k · 3.8k to go');
    expect(f.water(1.25, 3), '1.25 L · 1.75 to go');
  });
  test('start, fractions and target met', () {
    expect(f.protein(0, 125), '0 g · 125 to go');
    expect(f.protein(84.5, 125), '84.5 g · 40.5 to go');
    expect(f.steps(0, 7000), '0 · 7k to go');
    expect(f.steps(850, 7000), '850 · 6.2k to go');
    expect(f.water(3, 3), '3 L · done');
    expect(f.steps(8000, 7000), '8k · done');
  });
}
