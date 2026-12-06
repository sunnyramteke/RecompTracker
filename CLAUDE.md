# Recomp Tracker

Personal Flutter app that runs a 12-month body recomposition plan: today's workout, meals, supplements and habits, set-by-set logging, and 2-week check-ins.

## Read first

- `docs/SPEC.md` — the app specification. Build to it; section numbers are referenced below.
- `assets/plan/plan.json` — the plan as data. Source of truth for all plan content in code.
- `docs/plan/recomp_plan.md` — the human-readable plan (reasoning, cues, wording). Reference only; never parse it.

## Rules

- Never edit `assets/plan/plan.json` to make code work. If the data looks wrong, stop and say so.
- `lib/engine/` is pure Dart: no Flutter, Drift or Riverpod imports. Every rule in SPEC §5 gets unit tests in `test/engine/`, including the dated cases in SPEC §13.
- Inject the clock; never call `DateTime.now()` inside the engine. Dates are local Asia/Kolkata calendar dates; week 1 starts 2026-12-07.
- Parse every number-or-`[min, max]` field through the `Range` type (SPEC §4.1).
- The app suggests changes; it never applies plan adjustments without the user accepting them.
- No photos are stored, only the `PHOTO_SUMMARY` line.
- Units: kg, cm, kcal, g, L. No unit conversion in v1.

## Stack

Flutter (stable), Riverpod with codegen, Drift, freezed + json_serializable, go_router, fl_chart, flutter_local_notifications.

## Commands

- `dart run build_runner build --delete-conflicting-outputs` after changing models or tables
- `flutter test` before every commit
- `flutter analyze` must be clean

## Current milestone

M1 (SPEC §12): plan models + loader + validation, plan clock, schedule resolver, read-only Today screen, engine tests.
