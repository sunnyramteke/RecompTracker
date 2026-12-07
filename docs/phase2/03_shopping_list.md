# 03 — Shopping list

## Goal

One tap produces a shopping list for the next 1 week, 2 weeks or month, built from the meal plan. Quantities are rounded to what shops actually sell. Perishables are split into weekly top-ups so nothing rots, and the list can be ticked off in the shop or sent on WhatsApp.

## User stories

- On Sunday morning I open Food → Shopping, pick "1 week", and get the list grouped by shop section.
- Once a month I buy the pantry stock (atta, dal, oil, rice) in one go, then top up fresh items each week.
- I tick items off as I put them in the basket. If someone else is shopping, I share the list as text.
- I mark things I already have so they drop off the list.

## Inputs

| Input | From |
| --- | --- |
| Menu per weekday | `plan.json.mealPlan` (+ `mealPlanWeek31Add` from week 31) |
| Ingredients per food serving | `recipes.json.foods[foodId].ingredients` |
| Ingredient catalogue | `recipes.json.ingredients`: unit, `packSizes` or `looseStep`, `shelfLife`, `category`, `minor` |
| Plan week for each date | Plan clock (SPEC §5.1) |
| Settings | Shopping day (default Sunday), period, people count, freezer yes/no, home-made curd yes/no |
| "Have at home" marks | `shopping_have` table |

## Algorithm

Reference implementation: `docs/phase2/reference/shopping_reference.py`. Port it to `lib/engine/shopping.dart`, and use the reference's output on the bundled data for golden tests.

1. **Period.** `start` = the next shopping day on or after today. Week counts: weekly 1, 2-week 2, monthly 4. A "Calendar month" setting instead covers `start` to the same date next month, with partial weeks pro-rated by days.
2. **Daily need.** For each date in the period: take that weekday's menu from `mealPlan`. From plan week 31 onward, add `mealPlanWeek31Add`: 1 roti at lunch, 1 roti at dinner, 1 banana pre-gym.
3. **Expand.** Each food id → its ingredient list × servings × people count. Sum by ingredient id over the whole period, and also per plan week.
4. **Home-made curd (setting on):** convert `hung_curd` × 2 → `curd`, then `curd` → `milk` at 1 ml per g (set at home from milk). Off by default.
5. **Classify** each ingredient:

   | Condition | Goes to |
   | --- | --- |
   | `category == "spices"` | **Pantry check**: names and amounts only, no pack maths |
   | Period = 1 week | **Buy now** |
   | `shelfLife == "long"` | **Buy now** (whole period) |
   | `shelfLife == "short"` and period ≤ 2 weeks | **Buy now** |
   | `shelfLife == "short"` and period > 2 weeks | **Top-ups every 2 weeks** (amount per 2 weeks) |
   | `shelfLife == "fresh"` and period > 1 week | **Top-ups every week** (amount per week) |
   | Freezer on, and the item is `chicken_breast` or `fish` | Treat as `short` (freeze in daily portions) |

   Top-up amounts are the **real amount for each week (or 2-week block)**, not an average. When blocks differ (the menu changes at week 31), show each block: "Banana — wk 29–30: none · wk 31: 7 · wk 32: 7".

6. **Round to what you can buy:**
   - **Loose items** (`looseStep` set: produce, chicken, fish, bananas, lemons): round up to the step. Example: 1.22 kg onion → "1.25 kg".
   - **Packed items** (`packSizes`): choose the mix of pack sizes that covers the need with the **least waste**, breaking ties with **fewest packs**. Example: 40 eggs with packs [6, 12, 30] → 1 × 30 + 1 × 12.
7. **Low-use warning:** for non-`minor` items not marked `long` shelf life, if `(bought − needed) / bought > 0.6`, add the warning "Most of this will go unused — consider a swap". Current menu: whole wheat bread (2 slices a week) and paneer (75 g a week). Suggested swaps come from the Phase 1 swap list.
8. **Subtract "have at home"** marks: a ticked "I have enough" removes the item; an entered amount reduces the need before rounding.
9. **Sort** by shop section: Produce · Fruit · Meat & fish · Eggs · Dairy & fresh · Bakery · Grains & flours · Pulses · Nuts & snacks · Oils · Pantry · Supplements · Spices (pantry check).

## Golden values (weeks 1–30 menu, people = 1, no freezer, home-made curd off)

| Case | Item | Needed | List shows |
| --- | --- | --- | --- |
| 1 week | Chicken breast | 720 g | 750 g loose |
| 1 week | Onion | 1.22 kg | 1.25 kg loose |
| 1 week | Eggs | 20 | 2 × 12 |
| 1 week | Toned milk | 1.70 L | 2 × 1 L |
| 1 week | Hung curd | 500 g | 1 × 400 g + 1 × 100 g |
| 1 week | Bread, paneer | 2 slices, 75 g | Low-use warning on both |
| 2 weeks | Eggs | 40 | Buy now: 1 × 30 + 1 × 12 |
| 2 weeks | Chicken breast | 720 g / week | Top-up every week: 750 g |
| 4 weeks | Onion | 4.88 kg | Buy now: 5 kg loose |
| 4 weeks | Eggs | 40 per 2 weeks | Top-up every 2 weeks: 1 × 30 + 1 × 12 |
| 4 weeks | Whey | 720 g | Buy now: 1 × 1 kg |

Full example outputs: `docs/phase2/reference/examples/week_1.txt`, `two_weeks.txt`, `four_weeks.txt`, and `four_weeks_from_week_29.txt` (spans the week-31 menu change).

## Screens

### A. Shopping (Food → Shopping)

```
┌──────────────────────────────────────┐
│ Shopping            [1 wk|2 wk|Month]│  segmented control
│ Sun 13 Dec – Sat 19 Dec · 48 items   │
│ [ Share ]  [ Have at home ]  [ ⟳ ]   │
│──────────────────────────────────────│
│ BUY NOW                              │
│ Produce                              │
│ ☐ Onion (kanda) ............ 1.25 kg │
│ ☐ Tomato ................... 1.5 kg  │
│ …                                    │
│ Dairy & fresh                        │
│ ☐ Toned milk ............. 2 × 1 L   │
│ ☐ Paneer ................ 1 × 200 g ⚠│  low-use warning, tap for swap ideas
│ …                                    │
│ FRESH TOP-UPS (2-week / month only)  │
│ Every week: chicken 750 g, tomato…   │
│ Every 2 weeks: eggs 30 + 12, carrot… │
│──────────────────────────────────────│
│ PANTRY CHECK                         │
│ Turmeric, chilli powder, cumin, …    │  tap: "running low" adds to Buy now
└──────────────────────────────────────┘
```

- Tick an item → it moves to the bottom of its section, struck through. Ticks persist until the list is regenerated or the period ends.
- Long-press an item → shows "Used in: chicken curry (Mon, Thu, Sat, Sun), …" from the expansion step.
- ⟳ regenerates the list, keeping ticks for items whose quantity didn't change.
- In monthly mode, each Sunday the app shows a reminder card on Today: "Fresh top-up: 12 items".

### B. Share

Plain text grouped by section, for WhatsApp:

```
🛒 Shopping 13–19 Dec
PRODUCE
- Onion 1.25 kg
- Tomato 1.5 kg
…
DAIRY
- Milk 2 × 1 L
```

Unticked items only. Share with `share_plus`.

### C. Have at home

A searchable list of all ingredients with a "have enough" switch and an optional amount. Saved per ingredient until the end of the current period.

## Storage

| Table | Columns |
| --- | --- |
| `shopping_list` | id, created_at, period_type (week / two_weeks / month / calendar_month), start_date, end_date, settings_snapshot (JSON) |
| `shopping_item` | id, list_id, ingredient_id, section (buy_now / topup_1w / topup_2w / pantry), qty_needed, qty_to_buy, display_text, low_use (bool), ticked (bool) |
| `shopping_have` | ingredient_id, have_enough (bool), qty, valid_until |

## Settings

Shopping day · default period · people eating this plan (1–4) · I have a freezer · I set curd at home.

## Out of scope (Phase 3 or later)

Prices and budget totals, ordering through Blinkit/Zepto, and adjusting quantities for calorie offsets (accepted kcal changes are not modelled as portion changes, so the list follows the menu).

## Acceptance criteria

- [ ] The Dart port reproduces every golden value above (unit tests).
- [ ] A 4-week list starting in week 29 matches `four_weeks_from_week_29.txt`: bananas appear only in weeks 31 and 32 (7 each), and atta rises to 2.28 kg (unit test).
- [ ] Pack choice: least waste, then fewest packs (unit tests: eggs 20, 40, 7; milk 1.7 L; hung curd 500 g).
- [ ] Spices never get pack quantities; they appear only under Pantry check.
- [ ] Freezer on moves chicken and fish from weekly top-ups to "every 2 weeks" in month mode.
- [ ] Home-made curd on: hung curd and curd disappear, and milk rises by 2 × hung curd + curd (unit test).
- [ ] Ticks survive app restarts; ⟳ keeps ticks for unchanged items.
- [ ] Share text contains only unticked items, grouped by section.
