import '../core/range.dart';

// Weight target band (06 Charts). Pure Dart.

/// The weight band at plan [week]: linear from [startKg] at week 0 through each
/// milestone's `weightKg` range (min and max interpolated separately); flat
/// before week 0 and after the last milestone.
Range weightBand(List<Map<String, dynamic>> milestones, num startKg, num week) {
  final anchors = <(num, Range)>[
    (0, Range.single(startKg)),
    for (final m in milestones)
      if (m['weightKg'] != null)
        (m['week'] as num, Range.fromJson(m['weightKg'] as Object)),
  ];
  if (week <= 0) return anchors.first.$2;
  for (var i = 1; i < anchors.length; i++) {
    final (w0, r0) = anchors[i - 1];
    final (w1, r1) = anchors[i];
    if (week <= w1) {
      final t = (week - w0) / (w1 - w0);
      return Range(
        r0.min + (r1.min - r0.min) * t,
        r0.max + (r1.max - r0.max) * t,
      );
    }
  }
  return anchors.last.$2;
}

/// Plan weeks where the band bends (0 and each weight milestone): drawing
/// straight lines between these is the whole band.
List<num> weightBandWeeks(List<Map<String, dynamic>> milestones) => [
  0,
  for (final m in milestones)
    if (m['weightKg'] != null) m['week'] as num,
];
