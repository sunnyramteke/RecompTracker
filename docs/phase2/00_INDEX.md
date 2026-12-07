# Phase 2 — UI/UX and content

Phase 1 delivered a working app (see `docs/SPEC.md`). Phase 2 makes it pleasant to use every day and fills the content gaps: how to do each exercise, how to cook each meal, and what to buy.

## Decisions (7 December 2026)

| Topic | Decision |
| --- | --- |
| Users | Single user, personal phone. Store publishing is a later phase; keep licences clean so it stays possible. |
| Exercise media | **No video.** Offline start/end photos from Free Exercise DB (public domain), plus written cues and mistakes. |
| Recipes | Simple numbered steps. A YouTube **search** link per recipe (opens outside the app). No embedded video, no hand-picked video IDs. |
| Shopping list | New feature: weekly, 2-week and monthly lists. |
| Dynamic / remote content | Moved to Phase 3. All Phase 2 content ships in `assets/`. |

## Feature files

Build in this order. Each file is self-contained: goal, data, screens, rules, acceptance criteria.

| # | File | Feature | Depends on |
| --- | --- | --- | --- |
| 1 | [08_design_system.md](08_design_system.md) | Theme, components, motion, haptics | — |
| 2 | [09_media_offline.md](09_media_offline.md) | Bundled images, content loading, storage | 08 |
| 3 | [01_exercise_guide.md](01_exercise_guide.md) | Exercise library and guide pages | 08, 09 |
| 4 | [05_workout_player.md](05_workout_player.md) | Workout player redesign | 01, 08 |
| 5 | [02_recipes_cooking.md](02_recipes_cooking.md) | Recipes and cooking view | 08, 09 |
| 6 | [03_shopping_list.md](03_shopping_list.md) | Weekly / 2-week / monthly shopping lists | 02 |
| 7 | [04_today_screen.md](04_today_screen.md) | Today screen redesign | 01, 02, 05 |
| 8 | [06_progress_insights.md](06_progress_insights.md) | Progress, trends, weekly summary | 08 |
| 9 | [07_habits.md](07_habits.md) | Smoking, sleep, steps, water, widget | 08 |

## New content files

| Path | What | Built from |
| --- | --- | --- |
| `assets/content/exercise_library.json` | 45 exercises: photos, muscles, instructions, cues, mistakes | Free Exercise DB + the plan |
| `assets/exercises/<id>/0.jpg, 1.jpg` | 82 photos, 5.2 MB | Free Exercise DB |
| `assets/content/recipes.json` | 68 ingredients, 48 food breakdowns, 28 recipes | Written for this plan |
| `docs/phase2/reference/shopping_reference.py` | Reference implementation of the shopping-list rules | Use it to generate test fixtures |

Add to `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/plan/plan.json
    - assets/content/
    - assets/exercises/
```

Flutter does not include asset subfolders automatically. List each `assets/exercises/<id>/` folder, or generate the list (see 09_media_offline.md).

## Cross-cutting rules

- `plan.json` stays the source of truth for *what* to do. The new content files say *how*. They link by id: exercise ids, food ids.
- Missing content never breaks a screen. A missing photo shows a muscle-group placeholder; a food without a recipe shows its ingredients only.
- Every new rule gets a unit test in `test/`, the same as Phase 1.
- Licence credit for Free Exercise DB goes on an About screen, even though the Unlicense does not require it.

## Phase 3 parking lot

- Remote content updates (plan, library, recipes from a URL, with caching and versioning).
- Adaptive suggestions (meal-swap learning, schedule nudges based on missed sessions).
- Embedded video, if ever wanted again.
- Store-publishing work: privacy policy, licences screen, onboarding for other users.
