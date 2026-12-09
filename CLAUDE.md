# Recomp Tracker

Personal Flutter app that runs a 12-month body recomposition plan: today's workout, meals, supplements and habits, set-by-set logging, and 2-week check-ins.

## Read first

- `docs/SPEC.md` — the app specification. Build to it; section numbers are referenced below.
- `assets/plan/plan.json` — the plan as data. Source of truth for all plan content in code.
- `docs/plan/recomp_plan.md` — the human-readable plan (reasoning, cues, wording). Reference only; never parse it.
- `docs/phase2/00_INDEX.md` — Phase 2 feature specs; build in the order listed there.
- `docs/phase2/STORIES.md` — Phase 2 stories and tasks (US-24 onward); tick tasks as they land.
- `assets/content/*.json` — exercise library and recipes; never edit them to make code pass.
- `docs/phase3/00_INDEX.md` — Phase 3 (UI/UX refresh) decisions and feature specs 01–08; build in the order listed there. `docs/phase3/prototypes/*.html` are the visual reference; when a prototype and a spec disagree, the spec wins.
- `docs/phase3/STORIES.md` — Phase 3 stories (US-49 onward), grouped in waves for parallel agents; tick tasks as they land.
- `docs/phase2/reference/shopping_reference.py` — generate shopping-list test fixtures from it.

## Rules

- Never edit `assets/plan/plan.json` to make code work. If the data looks wrong, stop and say so.
- `lib/engine/` is pure Dart: no Flutter, Drift or Riverpod imports. Every rule in SPEC §5 gets unit tests in `test/engine/`, including the dated cases in SPEC §13.
- Inject the clock; never call `DateTime.now()` inside the engine. Dates are local Asia/Kolkata calendar dates; week 1 starts 2026-12-07.
- Parse every number-or-`[min, max]` field through the `Range` type (SPEC §4.1).
- The app suggests changes; it never applies plan adjustments without the user accepting them.
- No photos are stored, only the `PHOTO_SUMMARY` line.
- Units: kg, cm, kcal, g, L. No unit conversion in v1.
- Always tick completed tasks in `docs/phase2/STORIES.md` or `docs/phase3/STORIES.md` (`- [x]`) as soon as they land, in the same turn.

### Phase 3 (UI/UX refresh)

- Supersedes Phase 2 `08_design_system.md`, and the screen layouts of Phase 2 `04` and `05`. Behaviour (Next Up rules, flow, timers, PB rules, recovery) stays as Phase 2 specified.
- No hard-coded colours, radii or text styles outside `lib/ui/theme/`. Widgets read `AppColors.of(context)` and `Theme.of(context).textTheme`. Build screens from `lib/ui/` components.
- Palette is Wada No. 179; text ≥ 4.5:1 and graphics ≥ 3:1 in both themes. Never edit token values without re-running the contrast test. Check every acceptance criterion in light and dark and at 130% text scale.
- Glass only on `PillNavBar`, the scrolled top app bar and `RestTimerBar`; never on content, sheets or `StopCard`. Honour `glassEffects`, high contrast and disabled animations.
- Colour never carries meaning alone (tick icons, "Skipped" chip, fixed stop-card title).
- `timeline_log` is the spec's `day_item_state`; do not add a second table. Schema changes for Phase 3 are only in US-50 (v6); other stories must not touch `lib/data/database.dart` tables.
- Parallel agents: each story owns the files in its "Owns" line in `docs/phase3/STORIES.md`; do not edit outside it (report instead). One branch / worktree per story (`p3/us-NN-slug`) off `phase3/ui`; start a wave only after the previous one is merged and green. Old Phase 2 components stay (deprecated) until US-62.
- Never commit hand-merged `*.g.dart`; re-run build_runner after a rebase.
- Navigation: `DashboardScreen` holds the tab roots (IndexedStack) and the `PillNavBar`. Every other screen is a separate route on the root navigator opened with `context.push(AppRoutes…)`, never `context.go`; it covers the dashboard, so the pill is hidden on all pushed screens (`docs/phase3/00_INDEX.md` §Navigation model). Start-up goes through `/splash` (`08_splash.md`).


## Stack

Flutter (stable), Riverpod with codegen, Drift, freezed + json_serializable, go_router, fl_chart, flutter_local_notifications.

## Commands

- `dart run build_runner build --delete-conflicting-outputs` after changing models or tables
- `flutter test` before every commit
- `flutter analyze` must be clean

## Current milestone

Phase 1 (M1–M5, SPEC §12): complete (2026-12-07).
Phase 2: US-24–48 built; awaiting phone tests (US-32–36, US-43, US-48) and your review of the quit-milestone text (US-46).
Phase 3 (UI/UX refresh, US-49–77): built and merged, including the four-tab rework (US-63–76) and US-77 acceptance: cross-tab integration test, 04–07 acceptance walked (one deferral to the US-70 phone test, see `docs/phase3/00_INDEX.md` §Acceptance walk), no colour literals outside `lib/ui/theme/`, release APK 71.94 MB (+0.78 MB vs Phase 2). Awaiting the user's phone passes in light and dark at 130% (US-56, US-57, US-58, US-77, plus each tab story's phone test), running `integration_test/navigation_test.dart` on the phone, and the Wada palette sign-off.
