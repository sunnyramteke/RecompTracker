import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_tracker/engine/kitchen_units.dart';

void main() {
  test('oil and ghee: 5 per tsp', () {
    expect(kitchenQty('oil', 'ml', 5), '1 tsp');
    expect(kitchenQty('oil', 'ml', 2.5), '½ tsp');
    expect(kitchenQty('oil', 'ml', 15), '3 tsp');
    expect(kitchenQty('ghee', 'g', 5), '1 tsp');
    expect(kitchenQty('ghee', 'g', 2.5), '½ tsp');
  });

  test('powders: 3 g per tsp, quarter tsp, pinch below ⅛', () {
    expect(kitchenQty('turmeric', 'g', 0.5), '¼ tsp');
    expect(kitchenQty('turmeric', 'g', 0.3), 'a pinch');
    expect(kitchenQty('tandoori_masala', 'g', 3), '1 tsp');
    expect(kitchenQty('sambar_powder', 'g', 4), '1¼ tsp');
    expect(kitchenQty('chilli_powder', 'g', 1.5), '½ tsp');
  });

  test('seeds 3.5 g and sugar 4 g per tsp', () {
    expect(kitchenQty('cumin', 'g', 3.5), '1 tsp');
    expect(kitchenQty('mustard_seeds', 'g', 1), '¼ tsp');
    expect(kitchenQty('sugar', 'g', 2), '½ tsp');
    expect(kitchenQty('sugar', 'g', 4), '1 tsp');
  });

  test('salt: pinch below ¼ tsp, else to taste', () {
    expect(kitchenQty('salt', 'g', 0.5), 'a pinch');
    expect(kitchenQty('salt', 'g', 1), 'a pinch');
    expect(kitchenQty('salt', 'g', 3), 'to taste (about ½ tsp)');
  });

  test('hing is always a pinch', () {
    expect(kitchenQty('hing', 'g', 0.1), 'a pinch');
    expect(kitchenQty('hing', 'g', 0.6), 'a pinch');
  });

  test('herbs by the bunch, lemon by the piece', () {
    expect(kitchenQty('coriander', 'bunch', 0.1), 'a few sprigs');
    expect(kitchenQty('curry_leaves', 'bunch', 0.1), '8–10 leaves');
    expect(kitchenQty('coriander', 'bunch', 0.5), '½ bunch');
    expect(kitchenQty('lemon', 'pc', 0.25), '¼ lemon');
    expect(kitchenQty('lemon', 'pc', 1.5), '1½ lemons');
    expect(kitchenQty('egg', 'pc', 2), '2');
    expect(kitchenQty('bread_ww', 'slice', 2), '2 slices');
  });

  test('grams: as is up to 20 g, nearest 5 g above, kg / L from 1000', () {
    expect(kitchenQty('ginger', 'g', 3), '3 g');
    expect(kitchenQty('onion', 'g', 20), '20 g');
    expect(kitchenQty('almonds', 'g', 22), '20 g');
    expect(kitchenQty('peanut_butter', 'g', 48), '50 g');
    expect(kitchenQty('chicken_breast', 'g', 900), '900 g');
    expect(kitchenQty('milk', 'ml', 1500), '1.5 L');
    expect(kitchenQty('curd', 'g', 1200), '1.2 kg');
  });
}
