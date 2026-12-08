import 'dart:math' as math;

import '../content/content.dart';
import '../core/clock.dart';
import '../plan/plan.dart';
import 'plan_clock.dart';

// Shopping list (03). Port of docs/phase2/reference/shopping_reference.py.
// The types and signatures below are a contract shared by the engine (US-40)
// and the screen (US-41): keep them; add fields only with defaults.

enum PeriodType { week, twoWeeks, month, calendarMonth }

enum ShopSection { buyNow, topup1w, topup2w, pantry }

class ShoppingSettings {
  const ShoppingSettings({
    this.people = 1,
    this.freezer = false,
    this.homeCurd = false,
    this.shoppingWeekday = DateTime.sunday,
  });
  final int people; // 1-4
  final bool freezer, homeCurd;
  final int shoppingWeekday; // DateTime.monday..sunday
}

/// "Have at home" for one ingredient: [haveEnough] drops it; [qty] (in the
/// ingredient's unit) reduces the need before rounding.
class HaveMark {
  const HaveMark({this.haveEnough = false, this.qty});
  final bool haveEnough;
  final num? qty;
}

/// The dates a list covers and the plan weeks it maps to.
class ShoppingPeriod {
  const ShoppingPeriod({
    required this.type,
    required this.start,
    required this.end,
    required this.startWeek,
    required this.weeks,
  });
  final PeriodType type;
  final DateTime start, end; // calendar dates (UTC midnight), inclusive
  final int startWeek, weeks;
}

class ShopLine {
  const ShopLine({
    required this.ingredientId,
    required this.name,
    required this.category,
    required this.section,
    required this.qtyNeeded,
    required this.qtyToBuy,
    required this.displayText,
    this.lowUse = false,
    this.usedIn = const {},
    this.blocks = const [],
  });
  final String ingredientId, name;
  final String
  category; // recipes.json ingredient category; drives the shop section order
  final ShopSection section;
  final num qtyNeeded, qtyToBuy; // whole period, or per block for top-ups
  final String
  displayText; // "1.25 kg loose", "1 × 30 pc + 1 × 12 pc", top-up blocks text
  final bool lowUse;
  final Map<String, List<String>>
  usedIn; // food name → weekdays, for "Used in…"
  // Top-up lines only: every purchase in order. qtyNeeded/qtyToBuy above are
  // the first block's (this trip's) amounts.
  final List<ShopBlock> blocks;
}

class ShopList {
  const ShopList({required this.period, required this.lines});
  final ShoppingPeriod period;
  final List<ShopLine> lines; // already sorted by shop section
}

/// One purchase of a top-up line: plan weeks [firstWeek]..[lastWeek].
/// [qtyToBuy] is 0 and [buyText] 'none' when the block needs nothing.
class ShopBlock {
  const ShopBlock({
    required this.firstWeek,
    required this.lastWeek,
    required this.qtyNeeded,
    required this.qtyToBuy,
    required this.buyText,
  });
  final int firstWeek, lastWeek;
  final num qtyNeeded, qtyToBuy;
  final String buyText;
}

/// The period starting on the next shopping day on or after [today].
///
/// A list covers whole plan weeks (Mon–Sun), like the reference. The first
/// one is the plan week holding most of the 7 days from `start`, so a Sunday
/// shop buys for the plan week that begins the next day.
ShoppingPeriod shoppingPeriod(
  Plan plan,
  DateTime today,
  PeriodType type, {
  ShoppingSettings settings = const ShoppingSettings(),
}) {
  final day = DateTime.utc(today.year, today.month, today.day);
  final start = day.add(
    Duration(days: (settings.shoppingWeekday - day.weekday) % 7),
  );
  final startWeek = math.max(
    1,
    planDay(plan, start.add(const Duration(days: 3))).week,
  );
  final DateTime end;
  final int weeks;
  if (type == PeriodType.calendarMonth) {
    final lastDay = DateTime.utc(start.year, start.month + 2, 0).day;
    final next = DateTime.utc(
      start.year,
      start.month + 1,
      math.min(start.day, lastDay),
    );
    end = next.subtract(const Duration(days: 1));
    weeks = ((end.difference(start).inDays + 1) / 7).ceil();
  } else {
    weeks = switch (type) {
      PeriodType.week => 1,
      PeriodType.twoWeeks => 2,
      _ => 4,
    };
    end = start.add(Duration(days: 7 * weeks - 1));
  }
  return ShoppingPeriod(
    type: type,
    start: start,
    end: end,
    startWeek: startWeek,
    weeks: weeks,
  );
}

ShopList buildShoppingList(
  Plan plan,
  Recipes recipes,
  ShoppingPeriod period, {
  ShoppingSettings settings = const ShoppingSettings(),
  Map<String, HaveMark> have = const {},
}) {
  final ings = recipes.ingredients;
  final n = period.weeks;
  final weeks = [for (var i = 0; i < n; i++) period.startWeek + i];
  final days = period.end.difference(period.start).inDays + 1;
  // "roti (lunch)", "roti or bhakri (dinner)", "banana (pre-gym)": food id is the first word.
  final add31 = [for (final a in plan.mealPlanWeek31Add) a.split(' ').first];
  String target(String id) =>
      settings.homeCurd && (id == 'hung_curd' || id == 'curd') ? 'milk' : id;
  final usedIn = <String, Map<String, Set<String>>>{};

  // Steps 2–4: one plan week's need; [f] < 1 pro-rates a calendar month's last week.
  Map<String, double> weekNeed(int week, double f) {
    final need = <String, double>{};
    for (final day in weekdayShort) {
      final slots = plan.mealPlan[day];
      if (slots == null) continue;
      final foods = [
        for (final s in slots.values) ...s,
        if (week >= 31) ...add31,
      ];
      for (final food in foods) {
        for (final it in recipes.foods[food]!.ingredients) {
          need[it.id] = (need[it.id] ?? 0) + it.qty * settings.people * f;
          usedIn
              .putIfAbsent(target(it.id), () => {})
              .putIfAbsent(plan.foods[food]?.name ?? food, () => {})
              .add(day);
        }
      }
    }
    if (settings.homeCurd) {
      need['curd'] = (need['curd'] ?? 0) + 2 * (need.remove('hung_curd') ?? 0);
      need['milk'] = (need['milk'] ?? 0) + (need.remove('curd') ?? 0);
    }
    return need;
  }

  final perWeek = [
    for (var i = 0; i < n; i++)
      weekNeed(
        weeks[i],
        period.type == PeriodType.calendarMonth
            ? ((days - 7 * i) / 7).clamp(0, 1).toDouble()
            : 1,
      ),
  ];
  final total = <String, double>{};
  for (final w in perWeek) {
    w.forEach((k, v) => total[k] = (total[k] ?? 0) + v);
  }

  final lines = <ShopLine>[];
  for (final MapEntry(key: id, value: q0) in total.entries) {
    final ing = ings[id]!;
    final mark = have[id];
    if (mark?.haveEnough ?? false) continue;
    var atHome = (mark?.qty ?? 0).toDouble();
    ShopLine line(
      ShopSection section,
      num needed,
      num toBuy,
      String text, {
      bool lowUse = false,
      List<ShopBlock> blocks = const [],
    }) => ShopLine(
      ingredientId: id,
      name: ing.name,
      category: ing.category,
      section: section,
      qtyNeeded: needed,
      qtyToBuy: toBuy,
      displayText: text,
      lowUse: lowUse,
      usedIn: {
        for (final e in (usedIn[id] ?? {}).entries) e.key: e.value.toList(),
      },
      blocks: blocks,
    );

    if (ing.category == 'spices') {
      final q = q0 - atHome;
      if (q > 1e-9) {
        lines.add(line(ShopSection.pantry, q, 0, formatQty(q, ing.unit)));
      }
      continue;
    }
    final sl = settings.freezer && (id == 'chicken_breast' || id == 'fish')
        ? 'short'
        : ing.shelfLife;
    if (n == 1 || sl == 'long' || (sl == 'short' && n <= 2)) {
      final q = q0 - atHome;
      if (q <= 1e-9) continue;
      final b = _buy(q, ing);
      lines.add(
        line(
          ShopSection.buyNow,
          q,
          b.total,
          b.text,
          lowUse: !ing.minor && sl != 'long' && b.lowUse,
        ),
      );
      continue;
    }
    // Perishable in a multi-week list: the real amount per week (fresh) or per
    // 2 weeks (short); food at home is used up by the first blocks.
    final every = sl == 'fresh' ? 1 : 2;
    final blocks = <ShopBlock>[];
    var lowUse = false;
    for (var i = 0; i < n; i += every) {
      final j = math.min(i + every, n);
      var cq = 0.0;
      for (var k = i; k < j; k++) {
        cq += perWeek[k][id] ?? 0;
      }
      final used = math.min(atHome, cq);
      cq -= used;
      atHome -= used;
      if (cq <= 1e-9) {
        blocks.add(
          ShopBlock(
            firstWeek: weeks[i],
            lastWeek: weeks[j - 1],
            qtyNeeded: 0,
            qtyToBuy: 0,
            buyText: 'none',
          ),
        );
        continue;
      }
      final b = _buy(cq, ing);
      if (!ing.minor && b.lowUse) lowUse = true;
      blocks.add(
        ShopBlock(
          firstWeek: weeks[i],
          lastWeek: weeks[j - 1],
          qtyNeeded: cq,
          qtyToBuy: b.total,
          buyText: b.text,
        ),
      );
    }
    if (blocks.every((b) => b.qtyToBuy == 0)) continue;
    lines.add(
      line(
        every == 1 ? ShopSection.topup1w : ShopSection.topup2w,
        blocks.first.qtyNeeded,
        blocks.first.qtyToBuy,
        _blocksText(blocks),
        lowUse: lowUse,
        blocks: blocks,
      ),
    );
  }

  int order(String c) {
    final i = _categoryOrder.indexOf(c);
    return i < 0 ? _categoryOrder.length : i;
  }

  lines.sort((a, b) {
    final s = a.section.index.compareTo(b.section.index);
    if (s != 0) return s;
    final c = order(a.category).compareTo(order(b.category));
    return c != 0 ? c : a.name.compareTo(b.name);
  });
  return ShopList(period: period, lines: lines);
}

/// "7 pc loose" when every block buys the same; otherwise each block, with
/// runs of empty blocks merged: "wk 29–30: none · wk 31: 7 pc loose · wk 32: 7 pc loose".
String _blocksText(List<ShopBlock> blocks) {
  if (blocks.map((b) => b.buyText).toSet().length == 1) {
    return blocks.first.buyText;
  }
  final runs = <ShopBlock>[];
  for (final b in blocks) {
    final last = runs.lastOrNull;
    if (last != null && last.qtyToBuy == 0 && b.qtyToBuy == 0) {
      runs.last = ShopBlock(
        firstWeek: last.firstWeek,
        lastWeek: b.lastWeek,
        qtyNeeded: 0,
        qtyToBuy: 0,
        buyText: 'none',
      );
    } else {
      runs.add(b);
    }
  }
  return runs
      .map(
        (b) =>
            'wk ${b.firstWeek}${b.lastWeek > b.firstWeek ? '–${b.lastWeek}' : ''}: ${b.buyText}',
      )
      .join(' · ');
}

const _categoryOrder = [
  'produce',
  'fruit',
  'meat_fish',
  'eggs',
  'dairy_fresh',
  'bakery',
  'grains',
  'pulses',
  'nuts',
  'oils',
  'pantry',
  'supplements',
  'spices',
];

const _sectionLabels = {
  'produce': 'Produce',
  'fruit': 'Fruit',
  'meat_fish': 'Meat & fish',
  'eggs': 'Eggs',
  'dairy_fresh': 'Dairy & fresh',
  'bakery': 'Bakery',
  'grains': 'Grains & flours',
  'pulses': 'Pulses',
  'nuts': 'Nuts & snacks',
  'oils': 'Oils',
  'pantry': 'Pantry',
  'supplements': 'Supplements',
  'spices': 'Spices (pantry check)',
};

/// Display label of a recipes.json ingredient category, e.g. 'dairy_fresh' → 'Dairy & fresh'.
String shopSectionLabel(String category) =>
    _sectionLabels[category] ?? category;

/// Step 6: loose items round up to the step; packed items take [bestPacks].
({String text, num total, bool lowUse}) _buy(double qty, Ingredient ing) {
  final u = ing.unit;
  final step = ing.looseStep;
  final double total;
  final String text;
  if (step != null && step > 0) {
    total = ((qty / step - 1e-9).ceil() * step).toDouble();
    text = '${formatQty(total, u)} loose';
  } else if (ing.packSizes case final sizes? when sizes.isNotEmpty) {
    final packs = bestPacks(qty, sizes);
    total = packs.fold(0, (s, p) => s + p.count * p.size).toDouble();
    text = packs.reversed
        .map((p) => '${p.count} × ${formatQty(p.size, u)}')
        .join(' + ');
  } else {
    // No pack data: show the amount itself.
    total = qty;
    text = formatQty(qty, u);
  }
  final waste = total - qty;
  return (text: text, total: total, lowUse: total > 0 && waste / total > 0.6);
}

/// Mix of [sizes] covering [qty] with the least waste, then the fewest packs.
/// Returned in the order of [sizes], zero counts dropped. Ties keep the
/// reference's first-found combination.
List<({int count, int size})> bestPacks(num qty, List<int> sizes) {
  List<int>? best;
  num bestWaste = 0;
  var bestCount = 0;
  final combo = <int>[];
  void go(int i, num tot, int count) {
    if (i == sizes.length) {
      if (tot + 1e-9 < qty) return;
      final waste = tot - qty;
      if (best == null ||
          waste < bestWaste ||
          (waste == bestWaste && count < bestCount)) {
        best = [...combo];
        bestWaste = waste;
        bestCount = count;
      }
      return;
    }
    final max = (qty / sizes[i] - 1e-9).ceil();
    for (var c = 0; c <= max; c++) {
      combo.add(c);
      go(i + 1, tot + c * sizes[i], count + c);
      combo.removeLast();
    }
  }

  go(0, 0, 0);
  return [
    for (var i = 0; i < sizes.length; i++)
      if (best![i] > 0) (count: best![i], size: sizes[i]),
  ];
}

/// Amount in an ingredient's unit, as the reference prints it:
/// "1.22 kg", "1.70 L", "250 g", "9 pc".
String formatQty(num q, String unit) {
  if (unit == 'g' && q >= 1000) {
    return '${(q / 1000).toStringAsFixed(2).replaceAll('.00', '')} kg';
  }
  if (unit == 'ml' && q >= 1000) {
    return '${(q / 1000).toStringAsFixed(2).replaceAll('.00', '')} L';
  }
  if (unit == 'g' || unit == 'ml') {
    // Python's "%.0f" rounds exact halves to even.
    final f = q.floor();
    final d = q - f;
    return '${d > 0.5 || (d == 0.5 && f.isOdd) ? f + 1 : f} $unit';
  }
  return '${(q - 1e-9).ceil()} $unit';
}
