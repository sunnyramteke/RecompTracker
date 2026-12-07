// Kitchen units for display (Phase 2 spec 02 "Kitchen units"). Shopping uses raw values.

const _powders = {
  'turmeric',
  'chilli_powder',
  'coriander_powder',
  'garam_masala',
  'sambar_powder',
  'chaat_masala',
  'tandoori_masala',
};
const _seeds = {'cumin', 'mustard_seeds'};

/// Grams (or ml) per teaspoon for ingredients measured by spoon.
double? _perTsp(String id) => switch (id) {
  'oil' || 'ghee' => 5,
  'salt' => 6,
  'sugar' => 4,
  _ when _powders.contains(id) => 3,
  _ when _seeds.contains(id) => 3.5,
  _ => null,
};

const _fractions = {1: '¼', 2: '½', 3: '¾'};

/// [x] rounded to the nearest quarter: "¼", "1½", "2".
String quarters(num x) {
  final q = (x * 4).round();
  final whole = q ~/ 4, frac = _fractions[q % 4];
  if (frac == null) return '$whole';
  return whole == 0 ? frac : '$whole$frac';
}

String _num(num x) =>
    x == x.roundToDouble() ? '${x.round()}' : x.toStringAsFixed(1);

/// Friendly quantity for [qty] of ingredient [id] stored in [unit] (g, ml, pc, slice, bunch).
String kitchenQty(String id, String unit, num qty) {
  if (id == 'hing') return 'a pinch';
  final perTsp = _perTsp(id);
  if (perTsp != null) {
    final tsp = qty / perTsp;
    if (id == 'salt') {
      return tsp < 0.25 ? 'a pinch' : 'to taste (about ${quarters(tsp)} tsp)';
    }
    if (_powders.contains(id) && tsp < 0.125) return 'a pinch';
    return '${quarters(tsp < 0.125 ? 0.25 : tsp)} tsp';
  }
  switch (unit) {
    case 'bunch':
      if (qty < 0.25) {
        return id == 'curry_leaves' ? '8–10 leaves' : 'a few sprigs';
      }
      return '${quarters(qty)} bunch';
    case 'pc':
      if (id == 'lemon') return '${quarters(qty)} lemon${qty > 1 ? 's' : ''}';
      return quarters(qty);
    case 'slice':
      return '${quarters(qty)} slice${qty > 1 ? 's' : ''}';
  }
  // g or ml: round to 5 above 20; kg / L from 1000 up.
  final v = qty > 20 ? (qty / 5).round() * 5 : qty;
  if (v >= 1000) return '${_num(v / 1000)} ${unit == 'ml' ? 'L' : 'kg'}';
  return '${_num(v)} $unit';
}
