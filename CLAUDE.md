# Recomp Tracker

Personal Flutter app that runs a 12-month body recomposition plan: today's workout, meals, supplements and habits, set-by-set logging, and 2-week check-ins.

## Read first

- `docs/SPEC.md` — the app specification. Build to it; section numbers are referenced below.
- `assets/plan/plan.json` — the plan as data. Source of truth for all plan content in code.
- `docs/plan/recomp_plan.md` — the human-readable plan (reasoning, cues, wording). Reference only; never parse it.
- `docs/phase2/00_INDEX.md` — Phase 2 feature specs; build in the order listed there.
- `docs/phase2/STORIES.md` — Phase 2 stories and tasks (US-24 onward); tick tasks as they land.
- `assets/content/*.json` — exercise library and recipes; never edit them to make code pass.
- `docs/phase2/reference/shopping_reference.py` — generate shopping-list test fixtures from it.

## Rules

- Never edit `assets/plan/plan.json` to make code work. If the data looks wrong, stop and say so.
- `lib/engine/` is pure Dart: no Flutter, Drift or Riverpod imports. Every rule in SPEC §5 gets unit tests in `test/engine/`, including the dated cases in SPEC §13.
- Inject the clock; never call `DateTime.now()` inside the engine. Dates are local Asia/Kolkata calendar dates; week 1 starts 2026-12-07.
- Parse every number-or-`[min, max]` field through the `Range` type (SPEC §4.1).
- The app suggests changes; it never applies plan adjustments without the user accepting them.
- No photos are stored, only the `PHOTO_SUMMARY` line.
- Units: kg, cm, kcal, g, L. No unit conversion in v1.
- Never commit anything. The user commits. Do not run `git commit`, and do not push.
- Always tick completed tasks in `docs/phase2/STORIES.md` (`- [x]`) as soon as they land, in the same turn.
- If a task needs the user to do something (phone test, keystore, a decision), add it as an unticked task, say so, and stop. Do not start the next task or story until the user confirms it is done.

## Stack

Flutter (stable), Riverpod with codegen, Drift, freezed + json_serializable, go_router, fl_chart, flutter_local_notifications.

## Commands

- `dart run build_runner build --delete-conflicting-outputs` after changing models or tables
- `flutter test` before every commit
- `flutter analyze` must be clean

## Current milestone

Phase 1 (M1–M5, SPEC §12): complete (2026-12-07).
Phase 2: US-24–28 done; US-29–31 built, awaiting phone tests; next story US-32.


