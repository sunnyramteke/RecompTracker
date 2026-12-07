import '../content/content.dart';
import '../plan/plan.dart';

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
  });
  final String ingredientId, name;
  final String category; // recipes.json ingredient category; drives the shop section order
  final ShopSection section;
  final num qtyNeeded, qtyToBuy; // whole period, or per block for top-ups
  final String displayText; // "1.25 kg loose", "1 × 30 pc + 1 × 12 pc", top-up blocks text
  final bool lowUse;
  final Map<String, List<String>> usedIn; // food name → weekdays, for "Used in…"
}

class ShopList {
  const ShopList({required this.period, required this.lines});
  final ShoppingPeriod period;
  final List<ShopLine> lines; // already sorted by shop section
}

/// The period starting on the next shopping day on or after [today].
ShoppingPeriod shoppingPeriod(
  Plan plan,
  DateTime today,
  PeriodType type, {
  ShoppingSettings settings = const ShoppingSettings(),
}) => throw UnimplementedError('US-40');

ShopList buildShoppingList(
  Plan plan,
  Recipes recipes,
  ShoppingPeriod period, {
  ShoppingSettings settings = const ShoppingSettings(),
  Map<String, HaveMark> have = const {},
}) => throw UnimplementedError('US-40');

/// Display label of a recipes.json ingredient category, e.g. 'dairy_fresh' → 'Dairy & fresh'.
String shopSectionLabel(String category) => throw UnimplementedError('US-40');
