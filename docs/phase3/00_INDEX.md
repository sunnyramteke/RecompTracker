# Phase 3 — UI/UX refresh

Phase 2 made the app useful every day and filled the content gaps. Phase 3 gives it its own look: a palette from Sanzo Wada's *A Dictionary of Color Combinations*, Manrope + Roboto type, soft cards, glass on a few floating layers, and redesigned core components. Behaviour stays as Phase 2 specified unless a Phase 3 file says otherwise.

## Decisions (8–9 December 2026)

| Topic | Decision |
| --- | --- |
| Palette | Wada combination No. 179: Red Orange `#dd4027`, Golden Yellow `#f3a257`, Deep Lyons Blue `#1c4286`. Key colours are exact book colours; backgrounds and cards are book colours mixed with white or black. |
| Contrast | Text ≥ 4.5:1 and graphics ≥ 3:1 against their surface, in light and dark. Every pair in 01 has been checked. |
| Type | Manrope 700 (bundled, OFL) for headings and big numbers; Roboto (system) for body and labels; tabular figures for changing numbers. |
| Shape | Soft cards: radius 20 / 16 / 12 / 8, tonal surfaces, no shadows. Category marker = 8 dp square swatch. Rounded Material icons. |
| Glass | Only on the bottom nav, the scrolled top app bar and the rest timer bar. Never on content, sheets or the stop card. |
| Components | Next Up card + day progress bar; stat tiles (replace rings); folding timeline with swipe; filled / outline / text buttons; brand-fill chips; solid badges; stacked steppers in an active set card; slim rest timer bar; fixed stop card; floating pill navigation. |
| Prototypes | Self-contained HTML files are the visual reference: `prototypes/today.html`, `prototypes/player.html`, `prototypes/tabs.html`. When a prototype and a spec disagree, **the spec wins**. |
| Tab layouts (9 Dec) | Train: week strip + list. Food: Meals · Recipes · Shopping in one tab. Progress: milestone card + metric tiles with sparklines. More: smoking first, then lists. Sub-screens are separate pushed routes (never part of a tab's own state) and the nav bar stays visible on them; only the player, cooking view and craving timer hide it. See Navigation model below. |
| Numbering | Phase 3 is the UI/UX refresh. The former Phase 3 parking lot (remote content, Health Connect, adaptive suggestions, HYROX, store work) moves to Phase 4. |

## Feature files

Build in this order. Each file is self-contained: goal, data, screens, rules, acceptance criteria.

| # | File | Feature | Depends on | Replaces |
| --- | --- | --- | --- | --- |
| 1 | [01_design_system.md](01_design_system.md) | Tokens, typography, shape, glass, 10 components, motion, haptics, accessibility | — | Phase 2 `08_design_system.md` (all of it) |
| 2 | [02_today_screen.md](02_today_screen.md) | Today screen with the new components; timeline states and swipe | 01 | Phase 2 `04_today_screen.md` §Layout, §Timeline interaction, §Rings. Next Up rules stay. |
| 3 | [03_workout_player.md](03_workout_player.md) | Workout player screens with the new components | 01 | Phase 2 `05_workout_player.md` screen layouts. Flow, timers, PB rules, recovery stay. |
| 4 | [04_train_tab.md](04_train_tab.md) | Train tab: week strip, session card, library | 01, 03 | Phase 2 `01` library screen layout (guide content stays) |
| 5 | [05_food_tab.md](05_food_tab.md) | Food tab: Meals · Recipes · Shopping, meal detail, recipe | 01, 02 | Phase 2 `02` and `03` screen layouts (logic stays) |
| 6 | [06_progress_tab.md](06_progress_tab.md) | Progress tab: milestone card, metric tiles, charts | 01 | Phase 2 `06` tab layout (rules stay) |
| 7 | [07_more_habits.md](07_more_habits.md) | More tab: smoking card, craving timer, lists | 01 | Phase 2 `07` smoking screen layout (rules stay) |

## If Phase 2 screens are already built

Phase 3 is a re-skin plus a few component swaps. Do it in this order so the app keeps working between commits:

1. Replace `lib/ui/theme/` with the 01 tokens (`AppColors` light/dark, `AppAccents` removed → merged into `AppColors`), text theme and shapes. Run golden tests; expect every golden to change.
2. Rename / replace components (01 §Component map): `RingStat` → `StatTile`, `AppCard` accent stripe → `CategorySwatch`, `RestTimerBar` restyled, `SetRow` active state → `ActiveSetCard`, new `PillNavBar`, new `GlassLayer`.
3. Update Today (02) and the player (03).
4. Update the home-screen widget (02 §Widget).
5. Rebuild the Train, Food, Progress and More tab screens (04–07); their engines and tables are unchanged.

If Phase 2 is not built yet, skip Phase 2 `08` entirely and build Phase 2 features directly on Phase 3's 01.

## New assets, packages and settings

| Kind | Item | Why |
| --- | --- | --- |
| Asset | `assets/fonts/Manrope-Bold.ttf` (static weight 700, about 100 KB, SIL OFL 1.1, from the Google Fonts Manrope family `static/` folder) + `assets/fonts/OFL.txt` | Headings and numbers. Register `OFL.txt` with `LicenseRegistry` so it shows on the licences screen. A static file is used instead of the variable font so `FontWeight.w700` renders correctly without `FontVariation` setup. |
| Package | **None.** `BackdropFilter`, `ImageFilter` and rounded `Icons` are built into Flutter; `url_launcher` already exists (Phase 2 09). | — |
| Setting | `glassEffects` (bool, default true) | Solid fallback for glass layers. |
| Setting | `doctorPhone` (string, nullable) | "Call doctor" on the stop card. |

`pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Manrope
      fonts:
        - asset: assets/fonts/Manrope-Bold.ttf
          weight: 700
```

## Reference files (put in `docs/phase3/`)

| Path | What |
| --- | --- |
| `prototypes/today.html` | Clickable Today screen (light/dark, glass toggle, stop card toggle). Open in a browser. |
| `prototypes/player.html` | Clickable workout player for `P0_LIGHT` (pre-session → warm-up → 7 exercises → cooldown → summary). |
| `prototypes/tabs.html` | Clickable Train, Food, Progress and More tabs with their sub-screens (library, meal detail, recipe, shopping, weight chart, craving timer). |

## Navigation model (9 Dec, user decision)

- The five tab roots are the only screens a tab owns. **Every other screen is a separate route pushed on top** (`context.push`, never `context.go`), so switching tabs never leaves a sub-screen "inside" a tab. Example: More → Settings → Food → More shows the More root, not Settings; tapping Settings again opens it fresh.
- The floating `PillNavBar` stays visible on pushed screens (library, guide, meal detail, chart, settings, smoking details...). The tab it was opened from stays highlighted. Tapping any tab closes the pushed screens and shows that tab's root.
- Hidden only on full-screen flows: workout player, cooking view (recipe), craving timer (01 §PillNavBar).
- The only cross-tab jump that is a tab switch, not a push: Today's Shopping row → Food tab with the Shopping segment selected.
- `prototypes/tabs.html` hides the bar on sub-screens; the spec wins.

## Cross-cutting rules

- No hard-coded colours, radii or text styles outside `lib/ui/theme/`. Widgets read `AppColors.of(context)` and `Theme.of(context).textTheme`.
- Colour never carries meaning alone: done = tick icon, selected = tick, target met = tick + text, stop = icon + fixed title.
- `plan.json` is never edited by any Phase 3 screen. Snooze, skip and swap affect today's log only.
- Every Phase 3 acceptance criterion is checked in both themes.

## Acceptance walk (US-77, 9 Dec 2026)

All 34 criteria in 04–07 are ticked except one, deferred below. Notes on how some are met:

- **Deferred: 05 "Marking lunch eaten from Meal detail updates Food, Today's Protein tile and the day progress bar, and Undo reverts all three."** `meals_test.dart` asserts the meal row, the `timeline_log` row and `todaySnapshotProvider` (which both Today widgets read) going forward and back on Undo. It does not render Today's tile or bar. Left to the US-70 phone test, which checks exactly this.
- 05 Today's Shopping row: `integration_test/navigation_test.dart` calls `openShopping` (the row's and Next Up's handler) from the Today screen. The row itself only shows on a shopping day with a stored list, so it is not tapped.
- 05 low-use warning on paneer and bread: `shopping_golden_test.dart` flags both in the real 1-week list; `shopping_view_test.dart` shows a flagged line renders icon + text.
- 06 / 07 "never red": `test/support/no_danger.dart` fails if any text, icon, box or Material under the screen uses `AppColors.danger` (Progress week 4, metric tiles, More over limit). `danger` is used only by the stop cards.
- `integration_test/navigation_test.dart` runs on a device and also passes on the host runner (copied into `test/` to run, as no device was connected). Run it on the phone during the US-77 phone pass.
- Release APK: 71.94 MB vs 71.16 MB for Phase 2 (+0.78 MB).
