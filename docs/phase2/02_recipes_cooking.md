# 02 — Recipes and cooking view

## Goal

Every cooked item in the meal plan has a short, simple recipe with ingredients sized to one plan serving, so the calories in the plan match what is actually cooked. Plain items (banana, milk, curd) show what to eat and a one-line prep note where useful.

## User stories

- At 7:30 pm I open tonight's dinner and see each dish with its ingredients and numbered steps.
- On Sunday I scale the dal recipe to 3 servings for the week.
- I tap "Find a video" when I'm unsure how a dish should look.

## Data: `assets/content/recipes.json`

Three sections, linked by id:

```json
{
  "version": 1,
  "ingredients": {
    "onion": { "id": "onion", "name": "Onion", "localName": "Kanda", "category": "produce", "unit": "g",
               "packSizes": null, "looseStep": 250, "shelfLife": "long", "minor": false }
  },
  "foods": {
    "poha": { "foodId": "poha", "recipeId": "kanda_poha", "prep": null,
              "ingredients": [ { "id": "poha", "qty": 60 }, { "id": "onion", "qty": 50 }, { "id": "oil", "qty": 5 } ] }
  },
  "recipes": {
    "kanda_poha": { "id": "kanda_poha", "name": "Kanda poha", "foodId": "poha", "timeMin": 15,
                    "steps": ["Rinse poha …", "…"], "batchCook": null, "quickVersion": null,
                    "youtubeSearch": "Kanda poha recipe", "note": null }
  }
}
```

- `foods` has an entry for every food id in `plan.json.foods` (48). Quantities are **raw weights for one serving** of that food id. This feeds both the recipe ingredient list and the shopping list (03).
- 29 foods link to one of the 28 recipes (`rice150` and `brownrice150` share "Plain rice"). The other 19 (banana, milk, whey, curd, salad, fruit…) have no recipe; some have a `prep` note.
- `recipes` are written for this plan: oil in teaspoons matching the plan's macros, light on fat, and steps that avoid oily cooking because of the user's acidity.
- `youtubeSearch` is a search phrase, not a video id. See 09 for how it opens.

### Recipe list

| Recipe | Food id | Minutes | Steps | Batch-cook note | Quick version |
| --- | --- | --- | --- | --- | --- |
| Phulka (roti) | `roti` | 15 | 5 | yes | |
| Jowar bhakri | `bhakri` | 15 | 5 | | yes |
| Plain rice | `rice150`, `brownrice150` | 20 | 3 | yes | |
| Oats with milk | `oats50` | 5 | 4 | | yes |
| Dal tadka | `dal` | 25 | 6 | yes | |
| Rajma or chole | `rajma` | 45 | 6 | yes | yes |
| Light chicken curry | `chicken150` | 35 | 6 | yes | yes |
| Grilled tandoori chicken | `chicken120` | 30 | 5 | yes | |
| Kokum fish curry | `fish150` | 25 | 6 | | yes |
| Paneer bhurji | `paneer75` | 15 | 4 | | yes |
| Tofu bhurji | `tofu100` | 15 | 3 | | |
| Soya chunk curry | `soya30` | 25 | 4 | yes | |
| Hung curd (chakka) | `greek100` | 5 | 4 | yes | |
| Everyday dry sabzi | `sabzi` | 20 | 5 | yes | |
| Kanda poha | `poha` | 15 | 6 | | |
| Vegetable upma | `upma` | 15 | 5 | | |
| Idli | `idli` | 20 | 4 | | yes |
| Plain dosa | `dosa` | 10 | 4 | | |
| Sambar | `sambar` | 30 | 6 | yes | |
| Coconut-peanut chutney | `chutney` | 5 | 2 | | |
| Moong sprouts chaat | `sprouts` | 10 | 4 | yes | |
| Boiled sweet potato | `sweetpotato` | 15 | 3 | | |
| Tea (light) | `tea` | 5 | 3 | | |
| Roasted makhana | `makhana` | 8 | 4 | yes | |
| Besan-moong chilla | `chilla` | 20 | 5 | | yes |
| Moong dal khichdi | `khichdi` | 25 | 5 | | |
| Vegetable omelette | `omelette` | 10 | 4 | | |
| Cucumber raita | `mixedveg_raita` | 5 | 3 | | |

## Kitchen units (display only)

Stored quantities are grams, ml, pieces or bunches. Show cooks friendlier units:

| Ingredient type | Rule |
| --- | --- |
| `oil` | 5 ml = 1 tsp; show "1 tsp", "½ tsp" |
| `ghee` | 5 g = 1 tsp |
| Powders (turmeric, chilli, coriander, garam, sambar, chaat, tandoori masala) | 3 g = 1 tsp; round to ¼ tsp; below ⅛ tsp show "a pinch" |
| Seeds (cumin, mustard) | 3.5 g = 1 tsp |
| `salt` | 6 g = 1 tsp; below ¼ tsp show "a pinch"; otherwise "to taste (about ½ tsp)" |
| `sugar` | 4 g = 1 tsp |
| `hing` | always "a pinch" |
| `coriander`, `curry_leaves` (bunch) | < 0.25 bunch → "a few sprigs" / "8–10 leaves" |
| `lemon` (pc) | 0.25 → "¼ lemon" |
| Everything else in g/ml | Grams under 1 kg; round to 5 g above 20 g |

Put this in `lib/engine/kitchen_units.dart` and unit-test it. The shopping list (03) uses the raw values, not these.

## Screens

### A. Meal detail (from Today or Food → a meal slot)

```
┌──────────────────────────────────────┐
│ ←  Lunch · 13:30            574 kcal │
│ 46 g protein · 63 g carbs · 15 g fat │
│──────────────────────────────────────│
│ Chicken curry (150 g raw breast)   › │  has recipe → opens B
│ 2 × Roti                           › │
│ Sabzi                              › │
│ Salad      "Chop cucumber, tomato…"  │  prep note inline, no chevron
│──────────────────────────────────────│
│ [ Swap an item ]     [ Mark eaten ✓ ]│
└──────────────────────────────────────┘
```

### B. Recipe

```
┌──────────────────────────────────────┐
│ ←  Light chicken curry      ⏱ 35 min │
│ For  [ − 1 serving + ]               │  scale 1–6
│                                      │
│ INGREDIENTS                          │
│ ☐ Chicken breast ........... 150 g   │  tap to tick while cooking
│ ☐ Onion (kanda) ............. 50 g   │
│ ☐ Tomato .................... 60 g   │
│ ☐ Oil ...................... 1 tsp   │
│ ☐ Turmeric ............... ¼ tsp     │
│ …                                    │
│ STEPS                                │
│ 1  Cut chicken into 3 cm pieces…     │  tap a step to mark it done
│ 2  Heat 1 tsp oil per serving…       │
│ …                                    │
│ 🗓 Batch cook: Marinate the week's…   │
│ ⚡ Quick: Pressure-cook after step 3… │
│                                      │
│ [ ▶ Find a video ]  (opens YouTube)  │
└──────────────────────────────────────┘
```

- **Servings stepper** scales every quantity linearly. Step text keeps "per serving" wording, so it doesn't need rewriting.
- **Keep screen on** while the recipe is open (`wakelock_plus`); release it on exit.
- **Ticked state** for ingredients and steps lives in memory only and resets when the recipe is closed.
- **Find a video** builds `https://www.youtube.com/results?search_query=` + the URL-encoded `youtubeSearch`, opened with `url_launcher` in external mode. Disabled offline.

### C. Recipe list (Food → Recipes)

- Search and filter chips: Breakfast · Lunch · Dinner · Snack · Batch-cookable · Under 15 min.
- The meal-time filter comes from which `mealPlan` slots use the recipe's food id.
- "This week" section first: recipes used in the current week's menu.

### D. Sunday batch-cook plan (Food → Batch cook)

Generated from the coming week's menu: every recipe with a `batchCook` note, grouped by recipe with the total servings needed for the week.

```
Batch cook for 14–20 Dec
• Light chicken curry — marinate 4 portions (600 g chicken)
• Dal tadka — pressure-cook 5 servings (150 g toor dal)
• Hung curd — hang 1 kg curd for 5 servings
• Moong sprouts — sprout 40 g (1 serving this week)
• Roasted makhana — roast 25 g
```

Servings count = how many times the food id appears in the 7-day menu, including week-31 additions when relevant.

## Swaps

Already in Phase 1 (swap a slot's items). Phase 2 adds one rule: when a swap replaces a food that has a recipe, the swap sheet shows each option's recipe time. That helps choose a quick option on busy days.

## Acceptance criteria

- [ ] Every food id in `plan.json` resolves in `recipes.json.foods`; every `recipeId` and ingredient id resolves (content test).
- [ ] Kitchen-unit conversion matches the table (unit tests: 5 ml oil → "1 tsp", 0.5 g turmeric → "¼ tsp", 0.3 g turmeric → "a pinch", 0.1 bunch coriander → "a few sprigs").
- [ ] Scaling to 3 servings triples every quantity (unit test on chicken curry).
- [ ] The batch-cook plan for weeks 1–30 lists chicken curry × 4, dal tadka × 5, hung curd × 5 (test against the current `mealPlan`).
- [ ] The video button opens the YouTube search URL externally and is disabled offline.
- [ ] Recipes open fully in flight mode.
