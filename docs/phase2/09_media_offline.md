# 09 — Media and offline content

## Goal

All Phase 2 content (exercise photos, the exercise library, recipes, ingredients) works with no internet. It loads fast and fails gracefully.

## What ships

| Path | Size | Licence |
| --- | --- | --- |
| `assets/exercises/<freeDbId>/0.jpg`, `1.jpg` | 82 files, about 5.2 MB, 850 × 569 px JPEG | Unlicense (public domain), Free Exercise DB |
| `assets/content/exercise_library.json` | ~60 KB | Photos/instructions: Unlicense. Cues/mistakes: written for this app. |
| `assets/content/recipes.json` | ~70 KB | Written for this app |

Images keep their Free Exercise DB folder names (for example `assets/exercises/Face_Pull/0.jpg`). That way a future refresh is a straight copy.

## Asset registration

Flutter needs every asset folder listed. Generate the list rather than hand-typing 41 lines:

```bash
# tools/gen_asset_list.sh — prints pubspec lines for each exercise folder
for d in assets/exercises/*/; do echo "    - $d"; done
```

Alternative: run `flutter_gen` and keep the folder list in `pubspec.yaml` under version control.

## Loading content

- `ContentRepository` loads `exercise_library.json` and `recipes.json` once at start-up (in an isolate with `compute`) and exposes them through Riverpod providers.
- Validate on load (debug builds assert; release builds log):
  - Every exercise id in `plan.json` workouts exists in the library.
  - Every food id in `plan.json` meals exists in `recipes.json.foods`.
  - Every `recipeId` and ingredient id resolves.
  - Every image path is registered (use `rootBundle.load` in a test).
- Expose a "content health" list in Settings → About (debug only), showing anything missing.

## Images

- Use `Image.asset` with `cacheWidth` set to the display width × device pixel ratio. Full-size 850 px images are wasteful in a 120 px thumbnail.
- Precache the next exercise's two images when the player moves to an exercise (`precacheImage`).
- Placeholder while loading, or when an image is missing: muscle-group icon on a tonal surface (`EmptyState`). Never a broken-image icon.
- Exercises with no photo (`copenhagen`, `landmine_press`): show the placeholder plus the cues. No apology text.

## Storage budget

| Item | Budget |
| --- | --- |
| Bundled images | ≤ 8 MB (currently 5.2 MB) |
| Bundled JSON | ≤ 500 KB |
| App size growth for Phase 2 | ≤ 10 MB |

If more exercises are added later and images pass the budget, convert to WebP at quality 80 (about 60% smaller) with a build script.

## External links (recipes)

- The "Find a video" button opens `https://www.youtube.com/results?search_query=<encoded youtubeSearch>` with `url_launcher` in `LaunchMode.externalApplication`. That opens the YouTube app if installed, otherwise the browser.
- No YouTube embedding, no API key, no video IDs stored.
- Offline: the button is disabled, with the label "Needs internet".

## Credits

Settings → About → "Content credits": "Exercise photos and instructions: Free Exercise DB (github.com/yuhonas/free-exercise-db), released into the public domain under the Unlicense."

## Acceptance criteria

- [ ] With flight mode on and a fresh install, every exercise guide and every recipe opens with full content (integration test).
- [ ] A test asserts every `images[]` path in the library loads from the bundle.
- [ ] The content-validation checks above run in `flutter test` and pass.
- [ ] Thumbnails decode at display size (`cacheWidth` set), checked in code review.
- [ ] The release APK grows by ≤ 10 MB compared with Phase 1.
