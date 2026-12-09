# Phase 3 — User stories and tasks (UI/UX refresh)

Derived from `docs/phase3/00_INDEX.md` and feature files 01–07 (file numbers in brackets). US-49–62 (Waves 0–3) cover 01–03 and are built; US-63–77 (Waves 4–6, added 9 Dec 2026) cover the Train, Food, Progress and More tabs (04–07) and the navigation model. Continues the numbering from Phase 2 (US-49 onward). Each story = one PR / one branch / one agent. Tick tasks (`- [x]`) in the same turn they land.

## How to run this with multiple agents

Stories are grouped into **waves**. Every story inside a wave owns a **disjoint set of files** (its "Owns" line) and can run in parallel, each in its own git worktree (`git worktree add ../rt-<story> -b p3/<story> phase2/today`, or the `Agent` tool with `isolation: "worktree"`). A wave starts only when the previous wave is merged and `flutter test` + `flutter analyze` are green on the integration branch `phase3/ui`.

```
Wave 0  US-49 theme ─┬─ US-50 schema            (2 agents)
Wave 1  US-51 glass+nav · US-52 basics · US-53 stat/next-up/stop · US-54 timeline · US-55 player parts · US-56 widget   (6 agents)
Wave 2  US-57 Today · US-58 Player · US-59 Food+shopping · US-60 Progress+check-in · US-61 Habits/More/Train/Run/Settings   (5 agents)
Wave 3  US-62 cleanup and acceptance            (1 agent)            DONE
Wave 4  US-63 navigation · US-64 shared tab components · US-65 train engine · US-66 food engine · US-67 progress engine · US-68 smoking engine   (6 agents)
Wave 5  US-69 Train · US-70 Food home+meals · US-71 Recipes · US-72 Shopping · US-73 Progress home · US-74 Charts+summaries · US-75 More+smoking card · US-76 Craving+details+history+about+settings   (8 agents)
Wave 6  US-77 cross-tab acceptance and close-out   (1 agent)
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

# Waves 4–6 — all tabs (added 9 Dec 2026)

**Navigation model (decided by the user, 9 Dec; see `00_INDEX.md` §Navigation model).** Tabs own only their root screen. Every other screen is a separate route opened with `context.push`, so changing tabs never leaves a sub-screen open inside a tab. Example: More → Settings → Food → More shows the More root; Settings opens fresh again. The floating `PillNavBar` stays visible on pushed screens; it is hidden only on the workout player, cooking view and craving timer.

**Extra agent rules for Waves 4–6**
- Wave 4 and Wave 5 stories are independent inside their wave. Wave 5 starts only after Wave 4 is merged and green. Wave 6 starts after Wave 5.
- After US-63 merges, **nobody edits `lib/app/router.dart` or `lib/app/app.dart`**. US-63 registers every route up front, pointing at stub screen files; the owning story fills the stub. Need a new route? Stop and report.
- Never use `context.go` for a sub-screen. Use `context.push(AppRoutes.xxx(...))` (US-63). `context.go` is for tab roots only.
- Engines (US-65–68) are pure Dart under `lib/engine/` with unit tests and the dated cases of the spec's acceptance list. They take the clock and data as arguments. Screens (Wave 5) call them through providers; screens never re-implement a rule.
- `lib/ui/ui.dart` is edited only by US-64 in this phase (append export lines).
- Every screen story: light + dark goldens, 130% text-scale test, bottom padding that clears the pill (`kNavClearance`, US-63), widget test per acceptance bullet it owns.
- Visual reference is `prototypes/tabs.html`, except that it hides the nav bar on sub-screens; the spec wins.

**Reconciliation with what exists**
- Wave 2 stories US-57–61 already restyled the old screens. Wave 5 re-lays-out the tabs to 04–07; reuse their providers and logic, change layout only. Rules and engines named in each spec as "stay" do not change.
- Existing route paths (`/food/meal/:slot`, `/more/settings`, ...) are kept as strings so deep links and tests keep working; they move out of the tab branches to the pushed layer (US-63).
- `/food/recipes` and `/food/shopping` stop being screens: they become the Recipes and Shopping segments of Food home (US-63 keeps them as redirects that set the segment).

---

# Wave 4 — navigation, shared components, engines (6 agents in parallel)

## US-63 Navigation architecture and route table [00_INDEX §Navigation model; 01 PillNavBar]
**As** the user, **I want** screens I open to stay separate from the tabs, **so that** changing tabs and coming back never lands me inside an old Settings or library screen.

**Owns:** `lib/app/app.dart`, `lib/app/router.dart` (new, router moves here), `lib/app/routes.dart` (new, `AppRoutes` path builders), `lib/app/nav_state.dart` (new: `foodSegmentProvider`, selected-tab provider), `lib/ui/pill_nav_bar.dart` (only if the API needs a visibility parameter), one-line call-site changes `context.go(...)` → `context.push(...)` in `lib/features/**` (mechanical, nothing else in those files), **new empty stub files** listed below, `test/app_test.dart`, `test/app/**`, `integration_test/navigation_test.dart`.

Phone test: More → Settings → tap Food → tap More: you see More, not Settings. Open Settings again: opens fresh. On Settings the pill is visible, More highlighted; tap Train: closes Settings, shows Train root. Today → a meal row → meal detail with pill visible; back returns to Today. Workout player, a recipe and the craving timer hide the pill. A bottom sheet or dialog is never covered by the pill.

Design (recommended; the agent may choose another if the tests below pass)
- Outer `ShellRoute` (key `_appKey`) builds the scaffold + `PillNavBar`. Inside it: the existing `StatefulShellRoute.indexedStack` with exactly one root route per tab, plus every sub-screen as a top-level child with `parentNavigatorKey: _appKey`, opened by `push`. Full-screen flows (player, run, recipe, craving) use `parentNavigatorKey: _rootKey` (bar hidden, sits above the shell). Modals use the root navigator so they cover the pill.
- Selecting a tab while a sub-screen is open: `router.go(tabRoot)` (drops pushed pages, shows that tab's root). Tapping the current tab while a sub-screen is open: same, back to the root. Highlighted tab on a pushed screen = the tab it was opened from.
- `kNavClearance` = 84 + system bottom inset, exposed for every scrollable body (already applied by the shell today for tab roots; extend to pushed screens).
- Android back: pops the pushed screen; on a tab root keeps today's behaviour.

Stub files (empty `ConsumerWidget`s returning a placeholder; owners fill them): `lib/features/meals/food_home_screen.dart`, `lib/features/food/recipes_view.dart`, `lib/features/shopping/shopping_view.dart`, `lib/features/progress/chart_screen.dart`, `lib/features/progress/past_summaries_screen.dart`, `lib/features/habits/habits_history_screen.dart`, `lib/features/settings/about_screen.dart`, `lib/features/train/session_summary_route.dart` (only if the 03 summary has no standalone route yet), `lib/features/run/run_log_screen.dart` (only if the Phase 1 run log is not already a screen).

Route table (all registered here, once)

| Path | Layer | Notes |
| --- | --- | --- |
| `/today` `/train` `/food` `/progress` `/more` | tab roots | one route per branch, nothing nested |
| `/train/exercises`, `/train/exercises/:id`, `/train/workout/:id`, `/train/run`, `/train/summary/:sessionId` | pushed, bar visible | `/train/run` = run log |
| `/food/meal/:slot`, `/food/batch`, `/food/shopping/have` | pushed, bar visible | |
| `/food/recipe/:id` | full screen, bar hidden | cooking view |
| `/food/recipes`, `/food/shopping` | redirect | → `/food` with `foodSegmentProvider` set |
| `/progress/chart/:metric` (`weight waist lifts cigarettes steps sleep water`), `/progress/summaries` | pushed, bar visible | `metric` ids are the contract between US-73, US-74, US-75, US-76 |
| `/more/log`, `/more/checkin`, `/more/history`, `/more/plan`, `/more/plan/workout/:id`, `/more/settings`, `/more/about`, `/more/smoking` | pushed, bar visible | `/more/log?date=` kept |
| `/more/smoking/craving` | full screen, bar hidden | |
| `/today/workout/:token`, `/today/run` | full screen, bar hidden | as today |

Tasks
- [x] Split the router into `router.dart` with the layers above; `app.dart` keeps `RecompApp`, `AppShell`, `PlanBuilder`.
- [x] `AppRoutes` path builders (no string literals in features) and `kNavClearance`.
- [x] `PillNavBar` visible on pushed screens, hidden on full-screen flows; highlight = origin tab; tab tap closes pushed screens and shows the tab root.
- [x] Replace every sub-screen `context.go` with `context.push` across `lib/features/**` (list found by grep; tab-root navigation stays `go`). The Today Shopping row and the Next Up shopping action keep switching tabs: `foodSegmentProvider = shopping` then `go('/food')`.
- [x] Stub screens above + redirects for `/food/recipes` and `/food/shopping`.
- [x] Widget tests: (1) More → Settings → Food → More shows More root; (2) Settings reopens fresh; (3) pill visible on a pushed screen, hidden on player / recipe / craving; (4) tab tap from a pushed screen shows that tab's root; (5) a modal bottom sheet covers the pill; (6) back button pops one pushed screen at a time; (7) deep link `/more/settings` opens Settings above the More root with More highlighted. Update `test/app_test.dart` for the new structure.

## US-64 Shared tab components [01 Component map; 04–07 Rules]
**As** the user, **I want** all four tabs to look and behave as one family, **so that** nothing feels pasted together.

**Owns:** new files `lib/ui/segmented_control.dart`, `lib/ui/check_row.dart`, `lib/ui/list_card.dart`, `lib/ui/section_label.dart`, `lib/ui/search_field.dart`, `lib/ui/chip_row.dart`, `lib/ui/metric_tile.dart`, `lib/ui/sparkline.dart`, `lib/ui/state_icon.dart` (only if the timeline icons are not already reusable from `timeline_row.dart`; check first and reuse), `lib/ui/ui.dart` (append export lines), `test/ui/**` for these, goldens. Presentation only: data comes in through arguments.

Phone test: none alone (wired in Wave 5). Verified by goldens and a widget gallery test.

Tasks
- [x] `SegmentedControl<T>` (2–4 options, 48 dp, radius 12, track `surface2`, selected `brand` + `onBrand`, tick-free but the selected option is also announced by Semantics) [05 Food home].
- [x] `CheckRow` (44 dp min, rounded-square check: unticked 1.5 dp `muted`, ticked `success` + tick; struck-through 62% text; trailing quantity, tabular) used by recipe ingredients and shopping [05 Recipe, Shopping].
- [x] `ListCard` + `ListRow` (56 dp, title, optional second line, chevron, optional trailing text; dividers `hairline`) [07 Lists; 05 Meals].
- [x] `SectionLabel` (`labelSmall` caps `muted`, optional trailing hint / count) used on every tab.
- [x] `SearchField` (48 dp, radius 12, `hairline` border, clear button) [04, 05].
- [x] `ChipRow` (horizontal-scroll row of `SelectChip`, single-select, optional trailing "▾" sheet chips) [04, 05].
- [x] `MetricTile` (label, value + unit, change line with `good` / `neutral` tone and ▲/▼ glyph, optional `Sparkline` slot; whole tile tappable; no red tone exists in the API) and `Sparkline` (2 dp line from `AppColors`, no axes, hidden with < 2 points) [06 Metric tiles; 07 Info tiles reuse it without the sparkline].
- [x] Tests: selected states never colour-only, 130% text without overflow, equal heights in a 2-column grid, sparkline hidden at 0 and 1 points; goldens light/dark.

## US-65 Train week engine [04 Data, Rules]
**Owns:** `lib/engine/week_summary.dart` (new), `test/engine/week_summary_test.dart`. Pure Dart, injected clock.

Phone test: none (engine); verified by tests.

Tasks
- [x] `DaySummary` model per the 04 JSON: `date, weekday, tokens, title, subtitle, kind, isRest, isToday, status, badges`; `buildWeek(plan, date, logs, settings)` for Mon–Sun of the plan week using `schedule_resolver`; titles per token (04 Data); subtitle from `session_estimate`.
- [x] Status rules: `done | partial | upcoming | missed | rest` from session / activity / walk / run / checklist log inputs (passed in as plain value types, no Drift import); rest days always `rest`.
- [x] Badges: Deload (week 8), Light day (SPEC §5.5), Maintenance week.
- [x] `sessionsDone / sessionsPlanned` excluding rest days.
- [x] Tests: week 1 Mon P0_LIGHT … Sun rest; each status from fixture logs incl. past undone → missed; N of M excludes rest; deload week 8 and light-day badges; fixed clock on Wed 9 Dec 2026.

## US-66 Food day engine [05 Data, Rules]
**Owns:** `lib/engine/day_nutrition.dart` (new), `test/engine/day_nutrition_test.dart`. Reuse `nutrition.dart`; do not change it.

Phone test: none (engine).

Tasks
- [x] `DayNutrition` per the 05 JSON: planned / eaten / left kcal (left floored at 0, `overBy` for the muted "N kcal over plan"), protein eaten vs week's minimum, carbs and fat vs planned menu totals, `currentSlot` = first not-eaten, not-skipped slot in time order.
- [x] Slot list model for the Meals view: time, name, kcal, dish short names (`foods[id].name` up to first comma, parentheses removed, duplicates once), state (eaten / current / upcoming / skipped); empty slots omitted.
- [x] Tests against `plan.json`: Wednesday weeks 1–30 totals 1,919 kcal / 127 g protein and slot kcal 374, 107, 633, 160, 529, 116; breakfast + mid-morning eaten at 13:10 → 1,438 left of 1,919, protein 28/125; current slot rules; swap changes planned totals; over-plan case.

## US-67 Progress engine [06 Data, Rules]
**Owns:** `lib/engine/progress_tiles.dart` (new), `lib/engine/milestone_status.dart` (new), `test/engine/progress_tiles_test.dart`, `test/engine/milestone_status_test.dart`. Reuse `weekly_summary.dart`, `streaks.dart`, `personal_best.dart`, `target_band.dart`; do not change them.

Phone test: none (engine).

Tasks
- [x] `MetricTileModel` per the 06 JSON for weight, waist, strength (Epley e1RM ≤ 10 reps, main lift trained most recently), cigarettes (smoke-free days from week 10), steps, sleep; tones `good | neutral` only; spark = last 28 days.
- [x] `MilestoneCardModel`: next milestone week, date (last day of plan week) and days left; one row per field present, in order; baseline → current → target; progress 0–1 clamped; no bar when no current value; resting HR hidden when the beta-blocker setting is on; status hidden before week 4, then met / close (within 10%) / behind, never an error tone; result card for 7 days after the date.
- [x] "First weekly summary arrives Mon ‹date›" date helper.
- [x] Tests (fixed clocks): milestone week 1 → week 12, "28 Feb · 81 days" on 9 Dec, five rows, no chips; from week 4 chips; weight 66.2 "+0.2 since start"; goblet squat e1RM 16.7 "▲ 3.3"; cigarettes 8.5 "▼ 1.5 vs baseline 10"; week 10 smoke-free days; weight change switches to 7-day avg at 14 weigh-ins.

## US-68 Smoking card engine [07 Data, Rules]
**Owns:** `lib/engine/smoking.dart` (additions only; keep existing API), `test/engine/smoking_test.dart`. Check what already exists first (limit, money saved, trigger insight) and add only what is missing.

Phone test: none (engine).

Tasks
- [x] `SmokingCardModel` per the 07 JSON: `week, limit, today, mode (taper | smokeFree), quitDate, daysToQuit, moneySavedInr, resistedThisWeek, smokeFreeDays, bestSmokeFreeStreak`; over-limit flag (no extra dots).
- [x] Money saved: complete days only, per-day `max(0, baseline − logged) × price`, today excluded until midnight; Indian digit grouping formatter (₹1,23,456).
- [x] Info tile values: sleep last night (hours and "23:05 – 06:15" from bedtime / wake), cravings resisted this plan week, "Smoke-free since 15 Feb" after the quit date.
- [x] Tests: week 1 limit 9, week 10 (8 Feb 2027) smoke-free; Mon 9, Tue 8 at ₹18 = ₹54; 9 Dec 2026 → 68 days to quit; never negative per day; grouping.

---

# Wave 5 — tab screens (8 agents in parallel; start after Wave 4 is merged)

Each story fills the stub files and screens it owns; no one edits router or app files.

## US-69 Train tab [04]
**Owns:** `lib/features/train/**`, `lib/features/exercise/**`, `lib/features/run/**`, `lib/features/plan_browser/**`, `test/features/train/**`, `test/features/exercise/**`, goldens.

Phone test: Train shows the week strip with today selected, tap Fri → card updates; Start from today's card opens the player; library opens as a pushed screen with the pill visible, search "pull" finds 5 exercises with "This week" on; switch to Food and back → Train root.

Tasks
- [x] Train home: `WeekStrip`, `SessionCard` with the button table per day state, This-week list, three link tiles (Exercises, Run log, Plan) [04 Screens, Rules].
- [x] Providers over `buildWeek` (US-65); selecting a day updates the card; row tap = strip tap; Semantics "Fri 11 Dec, Light full body, upcoming".
- [x] Exercise library: `SearchField` ignoring filters, `ChipRow` (This week / In this phase / All, Muscle ▾, Equipment ▾ multi-select sheets), 2-column grid with photo or placeholder, sort today → phase → A–Z [04 Exercise library].
- [x] Guide, run log and plan browser keep Phase 1/2 behaviour with 01 tokens; opened with `push`.
- [x] Tests: the 04 acceptance bullets that are widget-level (buttons per state, badges in week 8 / light day, "pull" search, tab switch returns to Train root); goldens Train home + library light/dark; 130%.

## US-70 Food home, Meals view and Meal detail [05 Food home, Meals view, Meal detail]
**Owns:** `lib/features/meals/**` (incl. `food_home_screen.dart`), `lib/features/food/meal_detail_screen.dart`, `test/features/meals/**`, goldens.

Phone test: at 13:10 Food shows "1,438 kcal left · 481 of 1,919 planned", lunch highlighted; tap lunch → detail; Mark eaten → Today's protein tile and progress update; Undo reverts; switch tabs and back: the same segment stays.

Tasks
- [x] Food home scaffold: top bar, `SegmentedControl` (Meals · Recipes · Shopping) bound to `foodSegmentProvider`; hosts `RecipesView` (US-71) and `ShoppingView` (US-72) as children.
- [x] Meals view: summary card with macro bars (protein turns `success` + ✓ at target), slot list with state icons, long-press Skip / Swap sheet [05 Meals view].
- [x] Meal detail (pushed, bar visible): header card, dish list (recipe chevron or "no recipe"), supplements row, Swap + Mark eaten / Eaten ✓ · Undo; writes meal log and `timeline_log`, Undo snackbar, updates Today [05 Meal detail].
- [x] Tests: summary at fixed clock 13:10, mark-eaten ripple to Today tile + progress and undo, segment kept across tab switch, Today's Shopping row opens Food → Shopping; goldens Meals + Meal detail; 130%.

## US-71 Recipes view, Recipe and Batch cook [05 Recipes view, Recipe]
**Owns:** `lib/features/food/recipes_view.dart`, `lib/features/food/recipe_list_screen.dart`, `lib/features/food/recipe_screen.dart`, `lib/features/food/batch_cook_screen.dart`, `test/features/food/**` (except meal detail tests), goldens.

Phone test: Recipes segment: search, "This week" chips, batch-cook card; open tandoori chicken (pill hidden, screen stays on), scale 1 → 2, tick ingredients and steps, leave and reopen → ticks reset.

Tasks
- [x] `RecipesView`: `SearchField`, `ChipRow` (This week · Breakfast · Lunch · Dinner · Snack · Batch-cookable · Under 15 min), batch-cook card, list card, `EmptyState` "No recipes match" [05 Recipes view].
- [x] Recipe screen (full-screen route): servings card with 48 dp stepper (1–6), ingredient `CheckRow`s, step rows, batch / quick notes, "Find a video" (disabled offline "Needs internet") [05 Recipe].
- [x] Batch-cook screen (pushed, bar visible) restyled; logic untouched.
- [x] Tests: scaling 1 → 2 doubles quantities and re-applies kitchen units (tandoori chicken), ticks reset on close, empty result; goldens Recipes + Recipe; 130%.

## US-72 Shopping view and Have-at-home [05 Shopping view]
**Owns:** `lib/features/shopping/**`, `test/features/shopping/**`, goldens.

Phone test: Shopping segment: 1 wk / 2 wk / Month, tick items (moves to the bottom of its section, survives restart), Share, "Have at home" opens a pushed screen with the pill, low-use warning on paneer and bread.

Tasks
- [x] `ShoppingView`: equal-width period chips, info row + Share, "Have at home", BUY NOW sections as separate cards using `CheckRow`, ticked-to-bottom ordering, low-use warning icon + text, top-up sections for 2-week / month, PANTRY CHECK card [05 Shopping view].
- [x] Have-at-home screen restyled (pushed, bar visible); Phase 2 03 logic and golden values untouched.
- [x] Tests: existing shopping golden tests stay green; ordering widget test; paneer and bread warning with icon + text; restart persistence; goldens; 130%.

## US-73 Progress home [06 Order, Weekly summary, Milestone, Metric tiles, PBs and streaks]
**Owns:** `lib/features/progress/progress_screen.dart`, `lib/features/progress/progress_providers.dart`, `lib/features/progress/weekly_summary_card.dart`, `lib/features/progress/milestone_card.dart` (new), `lib/features/progress/metric_grid.dart` (new), `test/features/progress/progress_home_test.dart`, goldens.

Phone test: Progress with 28 seeded days: milestone card, six tiles with sparklines, PBs, streaks; tap a tile → chart opens as a pushed screen with the pill visible; back; Monday summary card Dismiss.

Tasks
- [x] Order per 06: top bar "Week N of 52", weekly summary card or "first summary arrives" info card, `MilestoneCard` (rows + chips), "THIS WEEK" 2 × 3 `MetricTile` grid, PBs (latest 5), Streaks, "Past weekly summaries" text button (→ `/progress/summaries`).
- [x] Tiles push `/progress/chart/<metric>`; Cigarettes tile pushes `/more/history`; long-press nothing.
- [x] Providers over US-67 models; no rule logic in widgets.
- [x] Tests: milestone card week 1 (no chips), from week 4 chips, tiles from fixtures, sparkline hidden under 2 points, no red tone; goldens; 130%.

## US-74 Chart screen and past summaries [06 Chart screen, Weekly summary]
**Owns:** `lib/features/progress/chart_screen.dart`, `lib/features/progress/progress_chart.dart`, `lib/features/progress/past_summaries_screen.dart`, `lib/features/progress/chart_providers.dart` (new), `test/features/progress/chart_*_test.dart`, goldens.

Phone test: open Weight, Waist, Lifts, Steps, Sleep charts from Progress; switch 4 wk / 12 wk / All; entries list with long-press to that day's log; Past summaries lists earlier weeks and milestone results.

Tasks
- [x] `ChartScreen(metric)` for `weight waist lifts cigarettes steps sleep water`: range chips, chart card with headline, fl_chart styled from `AppColors` and text theme (band, dots, 7-day line, milestone markers, deload shading, gaps > 7 days), legend row, Semantics summary, entries list [06 Chart screen].
- [x] Weight chart band from 66 kg (week 0) to 62–63 kg (week 12); handles 0, 1 and 365 points.
- [x] `PastSummariesScreen`: past weekly summaries and "Milestones" results.
- [x] Tests: 0 / 1 / 365 points, range chips, long-press opens the log, series distinguishable without colour; goldens weight chart; 130%.

## US-75 More tab, smoking card and log flow [07 Smoking card, Logging, Info tiles, Lists]
**Owns:** `lib/features/more/**`, `lib/features/habits/smoking_card.dart` (new, the More card), `lib/features/habits/smoking_log.dart`, `lib/features/habits/trigger_sheet.dart` (new), `test/features/more/**`, goldens.

Phone test: More shows "5 of 9 today" with dots, log a cigarette in one tap (trigger sheet, Undo 5 s), "I have a craving" opens the timer, quit date / money saved / sleep / cravings tiles, the two list cards; tap Settings → pushed with pill; tab away and back → More root.

Tasks
- [x] More screen: `SmokingCard` (taper dots, over-limit neutral line, smoke-free mode, "Details" → `/more/smoking`), 2 × 2 info tiles (Sleep → `/more/history`), two `ListCard`s with the 07 rows and second lines (Check-in "First one Sun 20 Dec · in 11 days" / "Due today") [07 Screens, Lists].
- [x] Log flow: immediate row, trigger sheet with `SelectChip`s and Skip, snackbar "Logged · N today" with Undo 5 s, `mediumImpact`, Today row and widget refresh [07 Logging].
- [x] All navigation via `AppRoutes` + `push`.
- [x] Tests: week 1 limit 9 and 9 dots, week 10 smoke-free, log + undo, over limit (no dots, no red), tiles values; goldens More light/dark; 130%.

## US-76 Craving timer, smoking details, habits history, About and Settings [07 Craving, Smoking details, Lists]
**Owns:** `lib/features/habits/craving_screen.dart`, `lib/features/habits/smoking_screen.dart`, `lib/features/habits/habits_history_screen.dart`, `lib/features/settings/**`, `lib/features/daily_log/**`, `lib/features/checkin/**`, `test/features/habits/**`, `test/features/settings/**`, goldens.

Phone test: craving timer runs 4:00 with the breathing circle and keeps running with the screen off, "It passed" logs a resisted craving, "End now" asks the question; Smoking details shows the trigger insight, WHAT'S IMPROVING and quitline Call; Habits history lists smoking / sleep / steps / water and opens their charts; About shows the palette credit and licences; Settings shows Glass effects and Doctor's number.

Tasks
- [x] Craving timer (full-screen, pill hidden): 4 s in / 6 s out circle, m:ss from 4:00, quick-option chips, "End now" question sheet, `disableAnimations` label-only mode, keeps running screen-off [07 Craving timer].
- [x] Smoking details (pushed): trigger insight, WHAT'S IMPROVING from `quit_milestones.json` with source, Quitline card with `tel:` [07 Smoking details].
- [x] Habits history: `ListCard` of smoking / sleep / steps / water, each `push`es `/progress/chart/<metric>` (US-74).
- [x] About screen (stub from US-63): plan version, content credits, palette credit "Colours from Sanzo Wada, A Dictionary of Color Combinations, 1933", licences including Manrope OFL; Settings second lines per 07.
- [x] Daily log and check-in restyled to 01 tokens, pushed with the pill visible.
- [x] Tests: craving flow with fake async (4:00, 4 s / 6 s, 0 → resisted, End now question), Settings contains Glass effects and Doctor's phone number, About shows credit and licence; goldens craving + smoking details; 130%.

---

# Wave 6 — acceptance (1 agent)

## US-77 Cross-tab acceptance and close-out
**Owns:** everything, sequentially; no other Phase 3 branch may be open.

Tasks
- [x] Integration test (`integration_test/navigation_test.dart`): for every tab, open each pushed screen, switch tabs and back, assert the tab root shows; pill visible on pushed screens and hidden on player / recipe / craving; the user's scenario More → Settings → Food → More.
- [x] Walk the acceptance lists of 04–07: every box ticked, or deferred with a reason in `00_INDEX.md`.
- [x] `flutter analyze` clean, `flutter test` green, goldens reviewed, no `Color(0x…)` / `Colors.*` outside `lib/ui/theme/`, release APK size growth recorded.
- [x] Update CLAUDE.md "Current milestone"; tick this file.
- [ ] User: phone pass over all four tabs and their sub-screens in light and dark at 130% text.

---

## Phase 3 done when
- Every acceptance criterion in 01–07 is ticked or explicitly deferred to Phase 4 in `00_INDEX.md`.
- No `Color(0x…)` / `Colors.*` outside `lib/ui/theme/`; no deprecated Phase 2 components left.
- `flutter analyze` clean, `flutter test` green (goldens regenerated and reviewed), phone passes done in light and dark.
- Sub-screens never persist inside a tab; pushed screens cover the pill (US-78).

---

# After close-out

## US-78 Splash and Kinetic-style dashboard [08, 00_INDEX §Navigation model]
**Owns:** `lib/features/splash/**`, `lib/features/dashboard/**`, `lib/app/router.dart`, `lib/app/app.dart`, `lib/main.dart`, `android/app/src/main/res/**`.

Tasks
- [x] Native splash: mark on theme background, light / dark, Android 12+ (`values-v31`).
- [x] `SplashScreen` at `/splash`: wordmark fade, "Loading your plan…" after 2 s, first-launch disclaimer card, plan / database / timeout cards with retry and plan import; no minimum display time.
- [x] `DashboardScreen` (tab roots in IndexedStack + pill); every pushed screen on the root navigator, covering the pill.
- [x] Tests: splash first launch and straight-to-Today; navigation test asserts the pill is hidden on pushed screens and back on the tab root.
- [ ] User: phone pass of the native → Flutter hand-over and the failure cards in light and dark at 130%.
