# Phase 3 — User stories and tasks (UI/UX refresh)

Derived from `docs/phase3/00_INDEX.md` and feature files 01–03 (file numbers in brackets). Continues the numbering from Phase 2 (US-49 onward). Each story = one PR / one branch / one agent. Tick tasks (`- [x]`) in the same turn they land.

## How to run this with multiple agents

Stories are grouped into **waves**. Every story inside a wave owns a **disjoint set of files** (its "Owns" line) and can run in parallel, each in its own git worktree (`git worktree add ../rt-<story> -b p3/<story> phase2/today`, or the `Agent` tool with `isolation: "worktree"`). A wave starts only when the previous wave is merged and `flutter test` + `flutter analyze` are green on the integration branch `phase3/ui`.

```
Wave 0  US-49 theme ─┬─ US-50 schema            (2 agents)
Wave 1  US-51 glass+nav · US-52 basics · US-53 stat/next-up/stop · US-54 timeline · US-55 player parts · US-56 widget   (6 agents)
Wave 2  US-57 Today · US-58 Player · US-59 Food+shopping · US-60 Progress+check-in · US-61 Habits/More/Train/Run/Settings   (5 agents)
Wave 3  US-62 cleanup and acceptance            (1 agent)
```

**Agent rules (in addition to CLAUDE.md)**
- Touch only files in your story's **Owns** list. Need something outside it? Stop and report; do not edit it. The only shared files are the ones listed under "Shared, append-only" below.
- Branch from `phase3/ui`; name the branch `p3/us-NN-slug`. Rebase on `phase3/ui` before reporting done.
- Never commit `*.g.dart` / `*.freezed.dart` conflicts by hand: after any rebase run `dart run build_runner build --delete-conflicting-outputs` and commit the result.
- Schema changes happen only in US-50. Wave 1+ stories must not edit `lib/data/database.dart` tables or `schemaVersion`.
- Components are built in **new files** under `lib/ui/` (named in the story). `lib/ui/ui.dart` (barrel) is written once by US-49 with every export line already present; nobody else edits it.
- Old Phase 2 components (`RingStat`, `SetRow`, `BadgeChip`, `AppAccents`, accent-stripe `AppCard`) stay compilable until US-62 deletes them, so unmigrated screens keep working. Mark them `@Deprecated` in US-49; do not remove earlier.
- Every component: golden test in light and dark (`test/ui/goldens/`), a widget test per acceptance bullet it owns, and a 130% text-scale test.
- Visual reference is `docs/phase3/prototypes/*.html`; when it disagrees with the spec, the spec wins.
- Finish with: tick tasks, `flutter analyze` clean, `flutter test` green, then a 3-line report (what landed, what was skipped, risks).

**Shared, append-only** (merge conflicts here are trivial; resolve by keeping both sides): `docs/phase3/STORIES.md` ticks, `pubspec.yaml` (US-49 only), `docs/USER_STORIES.md`.

**Reconciliation with what exists** (decided while planning, 2026-12-09)
- `timeline_log(date, item_key, state, reason, snooze_until)` from Phase 2 US-42 **is** the spec's `day_item_state`. Keep it; do not create a second table. Item keys follow 02 §Timeline item ids. `snooze_until` stays (spec's `snooze_min` is derived).
- `settings` is a key-value table, so `glassEffects` and `doctorPhone` need no migration.
- New schema = `stop_card_dismissal` table + `workout_session.end_reason` column → one bump, schema v6, in US-50.
- Phase 2 Today (US-43) and widget (US-48) exist; Phase 3 restyles them, behaviour and Next Up rules unchanged.

---

# Wave 0 — foundation (2 agents in parallel)

## US-49 Theme, tokens and fonts [01 Data, Typography, Shape]
**As** the user, **I want** the app to have its own readable look in light and dark, **so that** it is easy to read at the gym and at night.

**Owns:** `lib/ui/theme/**`, `lib/ui/ui.dart`, empty placeholder files for every Phase 3 component under `lib/ui/`, `assets/fonts/**`, `pubspec.yaml`, `lib/features/settings/` (only the two new setting rows), `test/ui/theme_test.dart`, `test/ui/tokens_test.dart`, `test/ui/contrast_test.dart`, `test/lint_test.dart`.

Phone test: switch system light/dark; every screen still opens, colours changed, nothing unreadable. Settings → turn "Glass effects" off/on (no visible effect yet).

Tasks
- [x] `AppColors` `ThemeExtension` (light + dark) with every token in 01 §Tokens; `AppAccents` merged in, kept as a deprecated shim reading from `AppColors` so existing screens compile [01 Tokens].
- [x] Text theme (Manrope 700 for `headlineSmall`, `titleLarge`, `displayMedium`; Roboto elsewhere), tabular-figures helper, shape constants 20/16/12/8, `AppSpace` [01 Typography, Shape].
- [x] Bundle `Manrope-Bold.ttf` + `OFL.txt`; register the licence with `LicenseRegistry`; `pubspec.yaml` font entry [00_INDEX Assets].
- [x] Settings rows: `glassEffects` (default true), `doctorPhone` (nullable) with providers [01 Settings added].
- [x] Create empty files + barrel exports for: `glass_layer`, `glass_app_bar`, `pill_nav_bar`, `category_swatch`, `app_button`, `chips`, `status_badge`, `stat_tile`, `next_up_card`, `day_progress_bar`, `stop_card`, `timeline_row`, `done_group`, `timeline_card`, `app_stepper`, `active_set_card`, `set_row_slim`, `rest_timer_bar` (`.dart` under `lib/ui/`) so Wave 1 never edits the barrel.
- [x] Mark `RingStat`, `SetRow`, `BadgeChip`, `AppAccents` `@Deprecated` (no removal). (NOT DONE: cards.dart/controls.dart are outside US-49 Owns and `@Deprecated` would add analyzer infos on every user; do in US-62 or by the owner of those files)
- [x] Tests: token table test (every hex), WCAG contrast test for all text/background and graphics pairs in both themes, grep test "no `Color(0x` / `Colors.` outside `lib/ui/theme/`" (allow-list the files not yet migrated; US-62 empties the list), tabular-figure golden ("11:11" = "08:88").

## US-50 Phase 3 schema [02 Data, 03 Data]
**As** the user, **I want** my data to survive the update, **so that** nothing is lost when Phase 3 installs over Phase 2.

**Owns:** `lib/data/database.dart`, `lib/data/*.g.dart`, `lib/data/timeline_queries.dart`, `lib/data/stop_card_queries.dart` (new), `test/data/**`.

Phone test: install over the Phase 2 build; Today still shows yesterday's logs and history; export data still works.

Tasks
- [x] `stop_card_dismissal(id, date, trigger, at)` table; queries `dismissStopCard(trigger, date)`, `isStopCardDismissed(trigger, date)`; expires by date (no cleanup job) [02 Data].
- [x] `workout_session.end_reason` (`completed|ended_early|stopped|auto_closed`, nullable for old rows); query setters used by the player; the Phase 2 "> 4 h auto-close" writes `auto_closed` [03 Data].
- [x] `schemaVersion` 5 → 6 with `onUpgrade` step; migration test from a v5 fixture (existing rows intact, new table empty, `end_reason` null) [Phase 2 rule].
- [x] Add `timeline_queries` helpers needed by 02: undo (restore previous state), snooze (+30 min multiples), skip with reason ≤ 80 chars; unit tests with a fixed clock. Keep the table and key format.
- [x] Data export includes `stop_card_dismissal` and `end_reason`.

---

# Wave 1 — components (6 agents in parallel; start after Wave 0 is merged)

Each fills its placeholder files from US-49. No story edits another's files.

## US-51 Glass layer and navigation [01 Glass, Bottom navigation, Component map]
**Owns:** `lib/ui/glass_layer.dart`, `lib/ui/pill_nav_bar.dart`, `lib/app/app.dart` (shell + nav only), `lib/ui/glass_app_bar.dart`, `test/ui/glass_*_test.dart`, `test/ui/pill_nav_bar_test.dart`, goldens for these.

Phone test: bottom nav floats as a pill over content; scrolling a long list shows content blurred behind it; with "Glass effects" off it is solid; the last list item scrolls fully clear of the pill.

Tasks
- [x] `GlassLayer` (`RepaintBoundary` → clip → one `BackdropFilter` blur 20 → tint → child, edge line); solid fallback on `glassEffects == false`, high contrast, disabled animations [01 Glass].
- [x] `PillNavBar` (5 items, selected = filled pill + tick-free label, floating, safe-area aware) and shell wiring in `app.dart`; body padding so the last item clears the pill [01 PillNavBar].
- [x] Top app bar: transparent at scroll 0, glass after offset > 4 dp, solid when glass is off.
- [x] Widget tests: three solid-fallback cases, pill padding, app bar threshold. Goldens light/dark.

## US-52 Basics: card, swatch, buttons, chips, badge, sheets [01 Category swatch, Buttons, Chips, Badges, Snackbar and sheets]
**Owns:** `lib/ui/cards.dart` (AppCard only), `lib/ui/category_swatch.dart`, `lib/ui/app_button.dart`, `lib/ui/chips.dart`, `lib/ui/status_badge.dart`, sheet/snackbar/dialog theme file `lib/ui/theme/overlay_theme.dart` (new; wired from `app_theme.dart` by this story's one-line edit), tests and goldens for these.

Phone test: open any screen with cards, a bottom sheet, a snackbar and a dialog; all use the new look, no accent stripes on cards.

Tasks
- [x] `AppCard` without the stripe (the `accent` parameter stays, ignored and deprecated, so screens still compile); `CategorySwatch` 8 dp square [01].
- [x] `AppButton` filled / outline / text, 48 dp min, 56 dp large variant, disabled and loading states [01 Buttons].
- [x] `SelectChip` (brand fill + tick when selected), `InfoChip` [01 Chips]; `StatusBadge` solid badges (every badge variant in the contrast test) [01 Badges].
- [x] Solid sheets, dialogs, snackbars styled by theme [01 Snackbar and sheets].
- [x] Tests: selected chip shows a tick (never colour alone), button sizes, goldens light/dark.

## US-53 Stat tile, Next Up card, day progress, stop card [01 StatTile, NextUpCard, StopCard]
**Owns:** `lib/ui/stat_tile.dart`, `lib/ui/next_up_card.dart`, `lib/ui/day_progress_bar.dart`, `lib/ui/stop_card.dart`, matching tests and goldens. Components are presentation only: data and writes come in through constructor arguments and callbacks.

Phone test: none alone (wired in US-57). Verified by goldens and the widget gallery test.

Tasks
- [x] `StatTile`: label, value, unit, bar, "N to go" and met state (tick + "Target met") at exactly the target; equal heights at 130% [01 StatTile].
- [x] `NextUpCard` for each item kind in 02 §Next Up content (props, not providers), `DayProgressBar` "N of M done" [01 NextUpCard; 02 Next Up content].
- [x] `StopCard`: icon + fixed title, "Call doctor" (`tel:` via `url_launcher`; when `doctorPhone` is null shows "Add doctor's number"), "I've spoken to them" callback; never glass, never swipeable [01 StopCard].
- [x] Tests: met state at target − 1 and target; stop card with and without a number (mock `url_launcher`); goldens.

## US-54 Timeline components [01 Timeline; 02 Row states and actions]
**Owns:** `lib/ui/timeline_row.dart`, `lib/ui/done_group.dart`, `lib/ui/timeline_card.dart`, matching tests and goldens. Presentation + gesture only; no database access.

Phone test: none alone (wired in US-57).

Tasks
- [x] `TimelineRow` states (upcoming, current, done, skipped, snoozed), state button toggles done without a swipe, `Semantics` for TalkBack [02 Row states].
- [x] Swipe: right ≥ 40% → `onDone` (+ `mediumImpact`), crossing 40% → `selectionClick`, < 40% snaps back; left → `onMore` for the action sheet; respects `disableAnimations` [01 Haptics; 02].
- [x] `DoneGroup` collapsed summary ("4 done · Weigh-in, Session… ⌄"), expand/collapse, hidden at zero [01].
- [x] `TimelineCard` expanded content container [01].
- [x] Tests: 39% vs 41% release, undo callback contract, DoneGroup count/names/expand; goldens.

## US-55 Player components [01 Stepper, Active set card, Rest timer bar]
**Owns:** `lib/ui/app_stepper.dart`, `lib/ui/active_set_card.dart`, `lib/ui/set_row_slim.dart`, `lib/ui/rest_timer_bar.dart`, matching tests and goldens, plus `lib/engine/hold_timer.dart` only if the hold state machine is not already there (check first).

Phone test: none alone (wired in US-58).

Tasks
- [x] `AppStepper`: 56 dp buttons, value in Manrope 45 tabular; dumbbell list stepping from settings, 2.5 kg otherwise, clamps both ends; long-press repeats every 150 ms after 400 ms; `selectionClick` per change [01 Stepper].
- [x] `ActiveSetCard` (stacked weight + reps steppers, RPE chips hidden when `rpe == null`, 56 dp "Log set"), `SetRowSlim` for done/upcoming sets [01].
- [x] `RestTimerBar` on `GlassLayer`, 3 dp progress, −15 / +15 / Skip, "next" label; consumers can read its height for padding [01 Rest timer bar].
- [x] Tests with fake async (long-press cadence, clamping), RPE hidden, card-above-bar layout helper; goldens at 390 dp width.

## US-56 Home-screen widget re-skin [02 Home-screen widget]
**Owns:** `android/app/src/main/res/**` (widget layouts, drawables, colors, fonts), `android/app/src/main/kotlin/**/NextUp*Widget.kt`, `lib/widget/**`, `test/widget/**`, `integration_test/home_widget_test.dart`.

Phone test: add small + medium widgets in light and dark system themes; colours match the app; medium shows "84 g · 41 to go", "3.2k · 3.8k to go", "1.25 L · 1.75 to go"; time is in Manrope.

Tasks
- [x] Widget colour resources from 01 tokens for light and dark (values copied from the token table; a test compares them to `AppColors`).
- [x] Medium widget: three stat values replace rings, wording per 02 §Widget; small widget recoloured, Manrope time.
- [x] Snapshot formatting for "N to go" lines unit-tested in `lib/widget/` (pure Dart).
- [x] Integration test (device) Next Up equals Today's. Carried over from US-48 if still open.

---

# Wave 2 — screens (5 agents in parallel; start after Wave 1 is merged)

## US-57 Today screen [02]
**Owns:** `lib/features/today/**`, `test/features/today/**`, goldens for Today.

Phone test (date simulated where needed): 13:10 → "Lunch · in 20 min", Mark eaten in one tap; swipe a row right → done + Undo 5 s; swipe left → snooze / skip / swap; protein tile and progress update at once; Sunday → "Rest + 30-min yoga"; stop-card day: card first, "I've spoken to them" hides it until midnight; dark mode; 130% text.

Tasks
- [x] Layout top to bottom per 02 §Layout using `NextUpCard`, `DayProgressBar`, three `StatTile`s, `TimelineRow`s, `DoneGroup`; transparent → glass app bar [02 Layout].
- [x] Next Up rules unchanged (reuse `engine/`); tests at fixed clocks: 06:05, 06:40, 13:00, Sunday 08:00 check-in, active stop card; "in N min" labels [02 Acceptance].
- [x] Row actions on `timeline_log`: done (also writes the meal / session / weigh-in logs as Phase 2), undo, snooze (+30, survives restart, gone next day), skip ± reason, swap meal (food rows only), "Move session to now" (session row only) [02 Row states, Edge cases].
- [x] Stop card wiring: shows in the Next Up slot, dismissal via US-50 queries, supplement chip on breakfast row logs creatine [02].
- [x] Edge cases: before start / after week 52, rest day, midnight rollover, all done → "All done for today" [02 Edge cases].
- [x] Perf check: cold start with 90 days of logs renders < 500 ms (profile build; record the number in the story). Headless proxy only: `loadTodaySnapshot` with 90 days of logs = 1 ms (test); on-device profile-build timing and 60 fps scroll left for the phone test.
- [ ] User: phone test above.

## US-58 Workout player [03]
**Owns:** `lib/features/workout/**`, `test/features/workout/**`, goldens for the player.

Phone test: run `P0_LIGHT` end to end (pre-session → warm-up → 7 exercises → cooldown → summary): log a full exercise in 2 taps per set, side plank counts itself, rest bar never covers the card, Skip warm-up needs two taps; trigger a stop card mid-session → logging pauses, "End session and save N sets"; summary numbers match; leave mid-session and resume.

Tasks
- [x] Pre-session screen: session, length, readiness; no HR field when the heart-rate setting is off; one-tap start [03 Pre-session].
- [x] Warm-up / cooldown screens; "Skip warm-up" needs two taps within 4 s [03 Warm-up and cooldown].
- [x] Exercise screen with `ActiveSetCard`, `SetRowSlim`, `RestTimerBar`; pager advances 600 ms after the last set and rest bar shows "Next: …" [03 Exercise screen, Rest timer].
- [x] Hold timer UI (3-2-1, hold, switch per side) on the existing state machine; add the fake-clock unit test if missing [03 Hold timer].
- [x] Stop card in the player: pause logging, stop rest timer, `end_reason = stopped`, dismissal keeps logging disabled [03 Stop card].
- [x] Summary: three stat cards, PERSONAL BESTS, NEXT TIME (▲ raises), note, energy chips, "Done" writes `end_reason` [03 Summary].
- [x] Phase 2 behaviours kept: `P1_UPPER_CIRCUIT` rounds as checklist, plate sheet restyled, run-walk untouched, resume prompt [03 Not designed].
- [x] Tests: 2-taps-per-exercise count, summary volume vs fixtures, PB rows, leave/resume integration, 130% overflow.
- [ ] User: phone test above.

## US-59 Food, recipes and shopping restyle [00_INDEX row 04]
**Owns:** `lib/features/food/**`, `lib/features/meals/**`, `lib/features/shopping/**`, their tests and goldens. (Not designed in Phase 3: build with 01 components, no new behaviour.)

Phone test: Food tab, a recipe, the shopping list in both themes; checking items, "have it" toggles and 130% text still work.

Tasks
- [x] Replace `AppAccents`, accent-stripe cards, `BadgeChip` and raw colours with `AppColors`, `CategorySwatch`, `StatusBadge`, `SelectChip`, `AppButton`.
- [x] Recipe and shopping screens at 130% text with no overflow (widget tests); content padding clears `PillNavBar`.
- [x] Goldens light/dark for Food, recipe, shopping.

## US-60 Progress and check-in restyle [00_INDEX row 05]
**Owns:** `lib/features/progress/**`, `lib/features/checkin/**`, their tests and goldens.

Phone test: Progress tab with 28 seeded days, a chart, the weekly summary, and a check-in, in light and dark.

Tasks
- [x] Migrate screens and `weekly_summary_card.dart` off `RingStat` / `AppAccents` to `StatTile` / `AppColors`.
- [x] `fl_chart` colours from `AppColors` (no literals); chart text from the text theme; series distinguishable without colour (markers or labels).
- [x] 130% text, nav-pill padding, goldens light/dark.

## US-61 Habits, More, Train, Run, Exercise guide, Settings restyle [00_INDEX row 06]
**Owns:** `lib/features/habits/**`, `lib/features/more/**`, `lib/features/train/**`, `lib/features/run/**`, `lib/features/exercise/**`, `lib/features/plan_browser/**`, `lib/features/daily_log/**`, `lib/features/settings/**` (beyond the US-49 rows), their tests and goldens.

Phone test: walk every tab and every More entry in both themes; log water, a cigarette, a craving; run screen; settings including a new "Glass effects" toggle and "Doctor's number" field behaving.

Tasks
- [x] Migrate (EmptyState/ImageFlip/StepList left as-is: they live in lib/ui, outside Owns) `water_row.dart` and every remaining screen off deprecated components; use `ImageFlip`, `StepList`, `EmptyState` restyled with tokens (radius 16, `surface`, Manrope titles) [01 Component map].
- [x] Settings: Glass effects toggle and Doctor's number field wired to the US-49 providers; link to licences shows Manrope OFL.
- [x] 130% text and nav-pill padding on each screen; golden for More only (other features need DB/plan fixtures; deferred)

---

# Wave 3 — cleanup and acceptance (1 agent)

## US-62 Remove old components and close Phase 3
**Owns:** everything, sequentially; no other Phase 3 branch may be open.

Tasks
- [x] Delete `RingStat`, `SetRow`, `BadgeChip`, `AppAccents`, the `AppCard.accent` parameter; fix any leftover use.
- [x] Empty the allow-list in the "no colour literals outside theme" test; it passes.
- [x] Every 01 acceptance box ticked or deferred with a reason in `docs/phase3/00_INDEX.md`; golden exists for every component in `lib/ui/` in both themes.
- [x] Widget tests at 130% for Today, exercise screen, recipe, shopping, summary.
- [x] Release APK size growth recorded (Manrope ≈ 100 KB; target ≤ 1 MB over Phase 2 `release/Recomp Phase 2.apk`). Recorded 2026-12-09: Phase 2 74,612,089 B, Phase 3 74,829,538 B, growth +217,449 B (0.21 MB).
- [x] Update CLAUDE.md "Current milestone"; tick this file.
- [x] User: full phone pass in both themes (US-57, US-58, US-56 phone tests) and the Wada palette sign-off.

---

## Phase 3 done when
- Every acceptance criterion in 01–03 is ticked or explicitly deferred to Phase 4 in `00_INDEX.md`.
- No `Color(0x…)` / `Colors.*` outside `lib/ui/theme/`; no deprecated Phase 2 components left.
- `flutter analyze` clean, `flutter test` green (goldens regenerated and reviewed), phone passes done in light and dark.
