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
| Prototypes | Self-contained HTML files are the visual reference: `prototypes/today.html`, `prototypes/player.html`. When a prototype and a spec disagree, **the spec wins**. |
| Numbering | Phase 3 is the UI/UX refresh. The former Phase 3 parking lot (remote content, Health Connect, adaptive suggestions, HYROX, store work) moves to Phase 4. |

## Feature files

Build in this order. Each file is self-contained: goal, data, screens, rules, acceptance criteria.

| # | File | Feature | Depends on | Replaces |
| --- | --- | --- | --- | --- |
| 1 | [01_design_system.md](01_design_system.md) | Tokens, typography, shape, glass, 10 components, motion, haptics, accessibility | — | Phase 2 `08_design_system.md` (all of it) |
| 2 | [02_today_screen.md](02_today_screen.md) | Today screen with the new components; timeline states and swipe | 01 | Phase 2 `04_today_screen.md` §Layout, §Timeline interaction, §Rings. Next Up rules stay. |
| 3 | [03_workout_player.md](03_workout_player.md) | Workout player screens with the new components | 01 | Phase 2 `05_workout_player.md` screen layouts. Flow, timers, PB rules, recovery stay. |
| — | 04 Food and recipe, 05 Progress, 06 Habits | Not designed yet | 01 | Until specced, build Phase 2 02/03/06/07 screens using the 01 components and tokens. |

## If Phase 2 screens are already built

Phase 3 is a re-skin plus a few component swaps. Do it in this order so the app keeps working between commits:

1. Replace `lib/ui/theme/` with the 01 tokens (`AppColors` light/dark, `AppAccents` removed → merged into `AppColors`), text theme and shapes. Run golden tests; expect every golden to change.
2. Rename / replace components (01 §Component map): `RingStat` → `StatTile`, `AppCard` accent stripe → `CategorySwatch`, `RestTimerBar` restyled, `SetRow` active state → `ActiveSetCard`, new `PillNavBar`, new `GlassLayer`.
3. Update Today (02) and the player (03).
4. Update the home-screen widget (02 §Widget).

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

## Cross-cutting rules

- No hard-coded colours, radii or text styles outside `lib/ui/theme/`. Widgets read `AppColors.of(context)` and `Theme.of(context).textTheme`.
- Colour never carries meaning alone: done = tick icon, selected = tick, target met = tick + text, stop = icon + fixed title.
- `plan.json` is never edited by any Phase 3 screen. Snooze, skip and swap affect today's log only.
- Every Phase 3 acceptance criterion is checked in both themes.

## 01 acceptance status (US-62, 2026-12-09)

All 01 §Acceptance boxes are ticked except the items below.

| Criterion | Status | Reason |
| --- | --- | --- |
| Manrope Bold + OFL licence on licences screen | Deferred to phone pass | Font and `registerFontLicences()` are wired and render in goldens; the licences page itself is not widget-tested. |
| `PillNavBar` last list item scrolls above the pill | Partly tested | Tests assert the 84 dp + inset clearance; a full scroll test per screen is covered by US-61 130% tests, not a dedicated one. |
| `StopCard` "I've spoken to them" writes a dismissal row | Tested at component level | `StopCard` test checks `onSpoken`; the DB write is covered by `schema_v6_test.dart`, wiring on Today by phone pass. |
| Goldens for every component | Done | `ImageFlip` and `ExercisePlaceholder` added in `test/ui/components_test.dart`. |
| 130% text: Today, exercise screen, recipe, shopping, summary | Done | `today_screen_test`, `player_test`, `exercise_guide_test`, `recipe_screen_test`, `shopping_screen_test`. |
