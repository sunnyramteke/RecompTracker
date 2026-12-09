# 05 — Food tab (Phase 3)

Lays out the Food tab and restyles the Phase 2 meal, recipe and shopping screens. Content, scaling, kitchen units, batch-cook and shopping-list **logic** stay exactly as Phase 2 `02` and `03`. Visual reference: `prototypes/tabs.html` → Food.

## Goal

Answer "what do I eat next and how much is left today?" in one glance, and keep recipes and the shopping list one tap away inside the same tab.

## User stories

- As the user, at 13:10 I open Food and see 1,438 kcal left of 1,919 planned, protein 28 / 125 g, and lunch highlighted as the current meal.
- As the user, I tap lunch and see each dish with its kcal and protein, open the tandoori chicken recipe, and mark lunch eaten.
- As the user, while cooking I tick ingredients and steps, and scale to 2 servings.
- As the user, on Sunday I switch to Shopping, pick 1 week, tick items in the shop and share the rest on WhatsApp.

## Data

No new tables. Reads `plan.json` (`mealSlots`, `mealPlan`, `foods`, `nutritionTargets`), `recipes.json`, the meal log and swaps (Phase 1), and the shopping tables (Phase 2 03).

Day nutrition model (engine, unit-tested):

```json
{ "date": "2026-12-09", "plannedKcal": 1919, "eatenKcal": 481, "leftKcal": 1438,
  "protein": { "eaten": 28.2, "target": 125 }, "carbs": { "eaten": 52.4, "planned": 210 }, "fat": { "eaten": 18, "planned": 64 },
  "currentSlot": "lunch" }
```

- `plannedKcal` = sum of today's menu after logged swaps (SPEC §5.6 day totals). For Wednesday weeks 1–30: 1,919 kcal, 127 g protein, 210 g carbs, 64 g fat (`mealPlanTotals.Wed`).
- `leftKcal` = `plannedKcal − eatenKcal`, floored at 0; when eaten exceeds planned show "N kcal over plan" in `muted` (no red).
- Protein bar compares to the week's `nutritionTargets` protein minimum (125 g). Carbs and fat compare to the planned menu totals (the plan has no separate carb/fat targets).
- `currentSlot` = the first slot, in time order, not marked eaten and not skipped.

## Screens

```
Food home — Meals                     Meal detail (pushed)
┌──────────────────────────────┐      ┌──────────────────────────────┐
│ Food                Wed 9 Dec│      │ ←  Lunch (tiffin)      13:30 │
│ [▣Meals][Recipes][Shopping]  │      │ ┌──────────────────────────┐ │
│ ┌──────────────────────────┐ │      │ │633 kcal                  │ │
│ │1,438 kcal left · 481 of  │ │      │ │43 g protein · 79 g carbs │ │
│ │1,919 planned             │ │      │ │· 16 g fat                │ │
│ │Protein 28/125 Carbs 52/210 Fat 18/64│ │ └──────────────────────────┘ │
│ │▬░░░░    ▬▬░░░    ▬▬░░░   │ │      │ ■ Cooked rice, 150 g       › │
│ └──────────────────────────┘ │      │   195 kcal · 4 g protein     │
│ WEDNESDAY'S MEALS            │      │ ■ Dal, 1 katori            › │
│ ✓ 07:55 Breakfast       374 ›│      │ ■ Tandoori chicken, 120 g  › │
│ ✓ 10:30 Mid-morning     107 ›│      │ ■ Sabzi, 1 katori          › │
│ ◉ 13:30 Lunch (tiffin)  633 ›│      │ ■ Salad (no recipe)          │
│   Rice · Dal · Tandoori…     │      │ [ Swap an item ] [✓ Mark eaten]│
│ ○ 16:30 Evening         160 ›│      └──────────────────────────────┘
│ ○ 20:00 Dinner          529 ›│
│ ○ 22:45 Late            116 ›│      Recipe (pushed, keeps screen on)
└──────────────────────────────┘      ┌──────────────────────────────┐
                                      │ ← Grilled tandoori chicken ⏱30│
Recipes                               │ For  [−]  2 servings  [+]    │
┌──────────────────────────────┐      │ INGREDIENTS      tap to tick │
│ [ Search recipes          ]  │      │ ☑ Chicken breast      240 g  │
│ [✓This week][Breakfast][Lunch]…│     │ ☐ Curd (dahi)          60 g  │
│ ┌──────────────────────────┐ │      │ STEPS            tap when done│
│ │■ Sunday batch cook     › │ │      │ ✓ Mix curd, lemon…           │
│ │  For 14–20 Dec · 5 recipes│ │     │ 2 Cut the chicken…           │
│ └──────────────────────────┘ │      │ Batch cook: …                │
│ ■ Grilled tandoori chicken 30 min›│ │ [ ▶ Find a video ]           │
│   Lunch                      │      └──────────────────────────────┘
└──────────────────────────────┘
                                      Shopping
                                      ┌──────────────────────────────┐
                                      │ [✓1 wk] [2 wk] [Month]       │
                                      │ Sun 13 – Sat 19 Dec · 48 items  Share│
                                      │ [ Have at home ]             │
                                      │ BUY NOW              1 ticked│
                                      │ Produce                      │
                                      │ ☐ Tomato            1.5 kg   │
                                      │ ☑ ~~Onion (kanda)~~ 1.25 kg  │
                                      │ Dairy & fresh                │
                                      │ ☐ Paneer ⚠ Mostly unused 1 × 200 g │
                                      │ PANTRY CHECK                 │
                                      └──────────────────────────────┘
```

## Rules

### Food home

- Top app bar: "Food" + date (`labelSmall`, `muted`).
- Segmented control (3 options, 48 dp, radius 12, track `surface2`, selected = `brand` fill + `onBrand`): Meals · Recipes · Shopping. Default Meals; the last selection is kept while the app is running (not persisted). Today's Shopping row (02) opens Food with Shopping selected.

### Meals view

- Summary card (`surface`, radius 16): "1,438" (Manrope 30/700, tabular) + "kcal left · 481 of 1,919 planned" (`bodyMedium`, `muted`). Below, three macro columns: label + "eaten/target g" (`labelSmall`) and a 4 dp bar (protein `food`; carbs and fat `muted`). Protein bar turns `success` with "✓" when eaten ≥ target.
- Section label "‹WEEKDAY›'S MEALS" with hint "tap a meal for details".
- One `surface` card of slot rows (min 56 dp): state icon (eaten tick / current dot-ring / upcoming ring / skipped dashed, as 01) · time (`muted`, 38 dp) · slot name (weight 500 when current) · second line of dish short names joined by " · " (1 line, ellipsis; short name = `foods[id].name` up to the first comma, parentheses removed; duplicates shown once) · kcal (tabular, `muted`) · chevron. Current row on `surface2`. Eaten rows' text at 62%.
- Empty slots (e.g. `pre` with no foods) are not listed here (Today shows the "300 ml water" row).
- Tap a row → Meal detail. Long-press → same action sheet as Today (Snooze isn't offered here; Skip, Swap).

### Meal detail (Phase 2 02 screen A, restyled)

- Pushed screen; app bar: back · slot name · time.
- Header card: kcal (Manrope 30) + "P g protein · C g carbs · F g fat" (`muted`, tabular, rounded to whole grams).
- Dish list card: rows with `CategorySwatch` (food), "2 × " prefix for repeats, food name, second line "kcal · protein" ; chevron and tap → recipe when the food has a `recipeId`; prep note inline (`muted`) when it has one; "no recipe" otherwise.
- Supplements taken with this meal show as a row with a tick (Phase 2 04 chip logic).
- Bottom buttons (56 dp): secondary "Swap an item" (Phase 1/2 swap sheet with recipe times) · primary "✓ Mark eaten" (becomes "Eaten ✓ · Undo" secondary-style when eaten). Marking eaten writes the meal log and the 02 `day_item_state`, shows the Undo snackbar, and updates Today.

### Recipe (Phase 2 02 screen B, restyled)

- Pushed screen, keeps the screen on (`wakelock_plus`). App bar: back · recipe name (2 lines max) · "⏱ 30 min".
- Servings card: "For" · − / + (48 dp `AppStepper` buttons, no long-press) · "2 servings" (Manrope 22). Range 1–6.
- "INGREDIENTS · tap to tick": rows 44 dp min: rounded-square checkbox (unticked 1.5 dp `muted`; ticked `success` fill + `surface`-coloured tick) · name · quantity (kitchen units, Phase 2 02 table; tabular, `muted`, right). Ticked rows: name struck through at 62%.
- "STEPS · tap when done": rows with a 26 dp numbered circle (`surface2`; done = `success` + tick) and `bodyLarge` step text (line height 1.5); done text at 62%.
- Batch-cook and quick-version notes as `surface` cards ("Batch cook:" / "Quick:" in weight 500).
- "▶ Find a video" secondary 56 dp; disabled offline with caption "Needs internet" (Phase 2 09).
- Ticks are in memory only (Phase 2).

### Recipes view

- Search field; horizontal `SelectChip` row: This week (default) · Breakfast · Lunch · Dinner · Snack · Batch-cookable · Under 15 min (single-select).
- Batch-cook card at the top (`surface2`, radius 16, food swatch, "Sunday batch cook" + "For ‹next Mon–Sun› · N recipes", chevron) → Phase 2 02 screen D restyled.
- List card: rows with food swatch · recipe name over meal times (`muted`) · minutes (tabular) · chevron. Empty result → `EmptyState` "No recipes match".

### Shopping view (Phase 2 03, restyled)

- Period chips (single-select, equal width): 1 wk · 2 wk · Month (Calendar month stays a Setting).
- Info row: "Sun 13 – Sat 19 Dec · N items" (`muted`, tabular) + text button "Share" (share icon) → `share_plus` text as Phase 2.
- Secondary full-width "Have at home" → Phase 2 03 screen C.
- Section label "BUY NOW" with "N ticked" on the right. Each shop section is its own `surface` card: section name (`labelSmall` 500, `muted`) then item rows (44 dp min): checkbox (as recipe) · name · quantity (tabular, right). Ticked items move to the bottom of their section, struck through at 62%.
- Low-use warning: after the name, a warning triangle in `warning` + "Mostly unused" (`labelSmall` 500, `muted`). Tap the row's info (long-press) → "Used in …" and swap ideas (Phase 2).
- 2-week / month modes add "FRESH TOP-UP · EVERY WEEK" and "FRESH TOP-UP · EVERY 2 WEEKS" sections in the same style, showing per-block amounts when they differ (Phase 2 03 rule 5).
- "PANTRY CHECK": one `surface` card with spice names as a comma list; tap a name → "Running low" adds it to Buy now (Phase 2).

## Out of scope

- Logging foods outside the plan (free calorie counting).
- Prices, budgets, grocery-app ordering (Phase 4 parking lot).
- Editing recipes in the app.

## Acceptance criteria

- [x] Wednesday (weeks 1–30) menu totals: 1,919 kcal, 127 g protein; slot kcal breakfast 374, mid-morning 107, lunch 633, evening 160, dinner 529, late 116 (unit test against `plan.json`).
- [x] With breakfast and mid-morning eaten, the summary reads "1,438 kcal left · 481 of 1,919 planned" and protein 28/125 (widget test, fixed clock 13:10).
- [ ] Marking lunch eaten from Meal detail updates Food, Today's Protein tile and the day progress bar, and Undo reverts all three (widget test).
- [x] The current slot is the first not-eaten, not-skipped slot (unit test).
- [x] Recipe scaling 1 → 2 doubles every quantity and re-applies kitchen units (unit test on tandoori chicken).
- [x] Ingredient and step ticks reset when the recipe is closed (widget test).
- [x] Shopping 1-week list reproduces the Phase 2 03 golden values; ticked items move to the bottom of their section and stay ticked after restart (existing 03 tests + widget test for ordering).
- [x] The low-use warning shows on paneer and bread in the 1-week list, with icon + text (widget test).
- [x] The segmented control keeps its selection when switching tabs and back within one app run; Today's Shopping row opens Food → Shopping (widget test).
- [x] Light and dark goldens for Meals, Meal detail, Recipe, Recipes and Shopping; no overflow at 130% text scale.
