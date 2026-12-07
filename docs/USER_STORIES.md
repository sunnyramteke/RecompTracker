# Recomp Tracker — User Stories and Tasks

Derived from `docs/SPEC.md` (section numbers in brackets). Stories are in build order and map to milestones M1–M5 (SPEC §12).

**Definition of done for every story**
- A debug/release APK installs on the phone (`flutter run` or `flutter build apk`) and the "Phone test" steps pass.
- Engine rules touched have unit tests in `test/engine/`. `flutter test` and `flutter analyze` are clean.
- Works in airplane mode.

**Time-travel note.** The plan starts 2026-12-07, so most states (deload, phase 2, week 31) can't be reached on a real phone for months. Story US-02 adds a debug "Simulated date" setting. Phone tests below that name a date use it. This is a testing aid, not in the SPEC; it must be hidden in release builds.

---

## M1 — Plan, clock, read-only Today

_Verified 2026-12-06: `flutter analyze` clean, `flutter test` 49/49 pass (engine, plan and widget tests incl. all §13 dated cases). Phone tests not run on a device; release-build hiding of Debug relies on `kDebugMode`._

### US-01 Install the app and see it run
**As** the user, **I want** the app to install and open on my phone, **so that** I can test every later story on a real device.

Phone test
1. Install the APK. App opens to a Today placeholder with no crash.
2. Airplane mode on, reopen: still works.
3. First launch shows "This app follows a general plan and does not replace your doctor" once; it does not reappear on the next launch. [§14]

Tasks
- [x] Add packages from SPEC §3 (M1 subset; drift, fl_chart, notifications, file/share packages arrive with their milestones); register `assets/plan/plan.json` in `pubspec.yaml`.
- [x] Create the folder layout [§2]; copy plan to `test/fixtures/plan.json`.
- [x] `app/`: go_router, theme (light/dark), bottom navigation shell with Today, Plan, Settings.
- [x] First-launch disclaimer dialog (flag stored in shared prefs or the `settings` table later).
- [x] Verify Android `minSdk` and app label.

### US-02 Plan loads, is validated, and the date can be simulated
**As** the user, **I want** the plan loaded and checked on launch, **so that** a bad plan fails loudly instead of showing wrong data.

Phone test
1. Launch: no error screen.
2. Settings → Debug → "Simulated date": pick 2027-01-25. Today screen header changes accordingly. Clear it: back to the real date.
3. Release build: the Debug section is absent.

Tasks
- [x] `core/range.dart`: `Range(min, max)`, parses scalar or `[min, max]`, `rpe` string "7-8" keeping the raw string [§4.1].
- [x] `plan/` freezed models for every top-level key [§4.2]; null `repMin/repMax` = AMRAP.
- [x] Loader: documents-folder `plan.json` wins over the asset [§10 step 3].
- [x] Validation: parses; every workout id in `schedule` exists; every food id in `mealPlan` exists; recomputed `mealPlanTotals` within ±1 [§10, §13].
- [x] Unknown schedule token → plain text plus logged warning, never a crash [§4.3].
- [x] `core/clock.dart`: injectable `Clock`; Riverpod provider with the debug override.
- [x] Tests: Range parsing, loader, each validation failure.
- [x] If the data looks wrong, stop and report. Do not edit `plan.json` (CLAUDE.md).

### US-03 Today shows the right week and phase
**As** the user, **I want** to open the app and see which week, phase and deload state today is, **so that** I know where I am in the 52 weeks.

Phone test (simulated date)
| Date | Expect |
| --- | --- |
| 2026-12-06 | "Plan starts 7 December" screen |
| 2026-12-07 | Week 1, Phase 0, no deload badge |
| 2027-01-25 | Week 8, Phase 1, **Deload** badge |
| 2027-12-06 | "Plan complete — import the next plan" |

Tasks
- [x] `engine/plan_clock.dart`: week, phase, phaseWeek, isDeload, before-start and after-52 states [§5.1].
- [x] Today header with week/phase/deload badges; the two special screens [§7].
- [x] Check-in due and photo-analysis-due banners on the right days (2026-12-20, 2027-01-31) [§5.7, §13].
- [x] Tests: every dated case in §13 that concerns the clock.

### US-04 Today shows what session to do
**As** the user, **I want** today's session shown on the Today screen, **so that** at 06:00 I know what I'm doing without opening a PDF.

Phone test (simulated date)
| Date | Expect |
| --- | --- |
| 2026-12-07 | `P0_LIGHT` session card |
| 2026-12-20 | Rest + yoga checklist, check-in due |
| 2026-12-21 | `P1_FBA` |
| 2026-12-23 | `P1_FBB` |
| 2026-12-28 | `P1_FBB` (alternation flips in even phase week) |
| 2027-03-15 | `P2_UA` |
| 2027-07-05 | `P2_UA` with the Phase 3 banner |

Tasks
- [x] `engine/schedule_resolver.dart`: token split on `+`, `X|Y` alternation by phaseWeek parity [§5.2, §4.3].
- [x] Session card per token type: workout (name, exercise count), timer card, checklist, run card, activity log, plain-text fallback [§4.3].
- [x] Phase 3 banner from `phase3Changes` [§4.3].
- [x] Deload view: sets = ceil(sets/2), load hint 90% (shown, not yet logged) [§5.2].
- [x] Tests: every dated schedule case in §13; every schedule token resolves.

### US-05 Today shows runs, meals, supplements and targets
**As** the user, **I want** the day's runs, menu, supplements, kcal target and counters targets on Today, **so that** everything for the day is on one screen.

Phone test (simulated date)
| Date | Expect |
| --- | --- |
| 2026-12-22 | Run-walk "8x(1 min jog + 2 min walk)" + core + upper circuit |
| 2027-03-08 | Maintenance week, 2,250 kcal |
| 2027-03-15 | 1,900–1,950 kcal |
| 2027-04-21 | Deload, easy 25 min run, ashwagandha **not** listed |
| 2027-05-05 | "5x800 m @ 5:50/km" |
| 2027-05-19 | Ashwagandha listed once its condition is toggled on |
| 2027-02-08 | Cigarette target 0 |
| 2027-07-05 | 2,250–2,300 kcal; week-31 meal additions present |

Tasks
- [x] `engine/running.dart`: resolver per phase, deload and test-week rules [§5.3].
- [x] `engine/nutrition.dart`: kcal target (targets → maintenance override), 1,700 floor message, menu by weekday, week-31 additions, empty slot "300 ml water" [§5.6].
- [x] `engine/supplements.dart`: due logic, ashwagandha cycle, `stopIf` list [§5.8].
- [x] `engine/smoking.dart`: `max(0, 10 − week)` [§5.9].
- [x] Today sections: meals by time (read-only), supplements due, steps/water/cigarette targets.
- [x] Settings switches for supplement conditions (stored in memory for M1; persisted in M2).
- [x] "Stop and call doctor" card reachable from Today [§14].
- [x] Tests: all remaining §13 dated cases.

### US-06 Browse the plan
**As** the user, **I want** to look up any exercise cue or phase rule, **so that** I can find wording without leaving the app.

Phone test: Plan tab → a workout → an exercise shows its cue in 2 taps. Phases, meals and rules lists are readable.

Tasks
- [x] `features/plan_browser/`: phases, workouts → exercises (cue, sets × reps, RPE), meal plan, progression and adjustment rules text [§7].
- [x] Reuse the same plan providers as Today.

---

## M2 — Database and workout logging

### US-07 Data survives restarts
**As** the user, **I want** settings and logs stored on the phone, **so that** nothing is lost when I close the app.

Phone test: toggle a supplement condition, force-stop the app, reopen: still set.

Tasks
- [x] Drift tables per SPEC §6 and `settings` key/value; DAOs and repositories.
- [x] Move US-05 switches and the disclaimer flag into `settings`.
- [x] Schema version and migration stub; a test opening an in-memory DB.
- [x] `dart run build_runner build --delete-conflicting-outputs`.

### US-08 Set up equipment
**As** the user, **I want** to enter my dumbbell sizes, cable step and rack/beta-blocker switches, **so that** load suggestions fit my gym.

Phone test: Settings → Equipment: edit dumbbell list and cable step; values persist after restart. Beta-blocker and rack switches present.

Tasks
- [x] Settings UI and repository for dumbbell sizes (default list), cable step (2.5), beta-blocker, rack available, class nights [§6, §7].
- [x] `engine/equipment.dart` exercise-id → equipment map covering every exercise id in `plan.json` (test fails if one is missing) [§5.4].

### US-09 Log a workout set by set
**As** the user, **I want** to run through a workout and log each set in about two taps, **so that** logging doesn't slow me down.

Phone test
1. Today → Start workout. Warm-up checklist → first exercise shows cue, target sets × reps, RPE, suggested load.
2. Save a set with defaults (2 taps); rest timer starts automatically and vibrates when done.
3. Swap an exercise to a substitute; set is logged against the substitute's id.
4. Finish, then kill the app mid-workout and reopen: the in-progress session resumes.
5. Cooldown checklist completes the session.

Tasks
- [x] Workout player: warm-up → exercises → cooldown [§7].
- [x] AMRAP display ("Max minus 2" from cue); seconds-based and per-side exercises [§4.1].
- [x] Set fields with +/- steppers, prefilled from suggestion; `set_log` writes with `is_substitute`.
- [x] Rest timer (foreground, vibration) starting on save.
- [x] Substitute picker from `substitutes`.
- [x] `workout_session` row with phase, week, deload and light-day flags; resume of an unfinished session.
- [x] Circuit support for `P1_UPPER_CIRCUIT` (`rounds`, `restBetweenRoundsSec`).

### US-10 The app suggests my next load
**As** the user, **I want** last session's numbers beside each set and a suggested load, **so that** I progress without keeping notes.

Phone test: log a session where every set hits `repMax` at RPE ≤ 8; next session shows the increment for that equipment. Log a miss: load holds. Three flat sessions: a −10% suggestion appears. Deload week (2027-01-25): sets halved, load 90%.

Tasks
- [x] `engine/progression.dart`: increase / hold / stall / AMRAP / deload 90% / equipment increments [§5.4].
- [x] Epley e1RM for sets ≤ 10 reps.
- [x] Show last session numbers next to each set field.
- [x] Tests: each rule and boundary (RPE 8 vs 8.5, repMax−1, 3-session stall).

### US-11 Bad-day rule lightens my workout
**As** the user, **I want** to enter last night's sleep and waking HR, **so that** the app switches me to a light day when I'm under-recovered.

Phone test: sleep 5.5 → light-day banner and shortened session (warm-up, first exercise, mobility). Waking HR 10+ above the 7-day average → same, but only with at least 4 readings. Beta-blocker switch on: HR test ignored.

Tasks
- [x] Readiness card on Today (2 fields) [§7].
- [x] `engine/readiness.dart` [§5.5] and tests including the < 4 readings case.
- [x] Apply the light-day cut to the session resolver.

---

## M3 — Daily logging, meals, supplements, smoking, notifications

_Verified 2026-12-06: `flutter analyze` clean, `flutter test` 81/81 pass, `flutter build apk --debug` builds. Phone tests not run on a device (notifications firing, reboot, dialer). Reminders are Android-only and scheduled 14 days ahead, topped up each time the app opens or resumes._

### US-12 Morning log in under 20 seconds
**As** the user, **I want** to log weight, HR, sleep, steps, water, cigarettes and energy quickly, **so that** the data for check-ins exists.

Phone test: from Today, enter weight, HR and sleep and save in under 20 s. Steps/water/cigarette counters on Today update the same day's row. Edit yesterday's entry.

Tasks
- [x] `features/daily_log/` form and quick counters writing to `daily_log` [§6, §7].
- [x] Validation ranges (weight, HR, sleep) with friendly errors.
- [x] Date picker to edit past days.

### US-13 Tick meals and swap foods
**As** the user, **I want** to tick meals and swap a slot for other foods, **so that** my real intake is recorded.

Phone test: Meals screen shows today's menu with macros per slot. Tick a meal; swap a slot's foods; day totals vs target update live; restart: swaps persist. Protein hit auto-ticks when logged protein ≥ target min, or can be ticked manually.

Tasks
- [x] `features/meals/`; `meal_log` writes with `swapped_food_ids` [§6].
- [x] Day totals from foods; swaps replace slot items; protein hit rule [§5.6].
- [x] Ticks also available on Today.

### US-14 Supplements checklist
**As** the user, **I want** to tick supplements due today and be warned about stop conditions, **so that** I follow the schedule safely.

Phone test: due supplements listed with timing; tick persists; isabgol shows "2 h apart from medicine"; a `stopIf` warning card has "Stop and call doctor", which disables that supplement.

Tasks
- [x] `supplement_log` writes; timing text per §5.8.
- [x] Warning card and disable action stored in `settings`.

### US-15 Cut down smoking
**As** the user, **I want** a one-tap cigarette counter, a craving timer and the quitline, **so that** I stick to the taper.

Phone test: tap +1 on Today; counter vs target and smoke-free days update. Craving button starts a 4-minute timer with the breathing cue. Quitline button opens the dialer with 1800-11-2356.

Tasks
- [x] Counter, smoke-free streak, quitline `tel:` link, craving timer [§5.9].
- [x] Tests for streak calculation.

### US-16 Reminders at the right times
**As** the user, **I want** notifications through the day, **so that** I follow the plan without opening the app.

Phone test: set notification times a couple of minutes ahead; they fire with the app closed and after a phone reboot. Session name appears in the 06:25 message on training days only; isabgol appears in the 22:45 message only when due; class-night switch changes 22:15 vs 23:00.

Tasks
- [x] `notifications/` scheduling from SPEC §9 using `timezone` (Asia/Kolkata); Android 13 permission and exact-alarm handling.
- [x] Editable times in Settings; reschedule on change and on week rollover.
- [x] Check-in-due notification every 14 days.

---

## M4 — Check-in, report, progress

_Code lives in `lib/engine/checkin.dart` (adjustments, report, milestones), not separate files. Report is covered by a line-by-line test, not a golden file._

### US-17 Two-week check-in with a suggestion
**As** the user, **I want** a wizard that collects measurements and tells me what to adjust, **so that** the plan adapts to my results.

Phone test: with seeded data, wizard runs measurements → tests (every 4 weeks) → `PHOTO_SUMMARY` paste (every 8 weeks) → result. Suggestion appears with accept/skip; skipping changes nothing; accepting adds a `plan_override` and changes the kcal target on Today. Fewer than 10 weigh-ins in a window shows "not enough data".

Tasks
- [x] `engine/adjustments.dart`: weeks 1–30 table in order, weeks 31–52 rule, extra flags [§5.7].
- [x] Boundary tests at −1.5, −1.0, −0.6, −0.4 and the ≥ 10 weigh-ins gate [§13].
- [x] 1,700 kcal floor → "talk to your doctor" [§5.6].
- [x] Wizard UI; writes `measurement`, `performance_test`, `photo_summary`, `checkin`, `plan_override`.
- [ ] Debug seeder for ~28 days of fake data (debug builds only). _Not built; carried to Phase 2 (P2-00)._

### US-18 Share the check-in report
**As** the user, **I want** one tap to generate the report text, **so that** I can send it to my coach or an AI.

Phone test: the final wizard step produces text in the SPEC §8 format and opens the share sheet.

Tasks
- [x] `engine/report.dart` producing §8 text; golden test.
- [x] Share via `share_plus`.

### US-19 See progress and milestones
**As** the user, **I want** charts and a milestone table, **so that** I can see whether I'm on track.

Phone test: weight (daily + 7-day average), waist, e1RM for squat/deadlift/bench/pull-ups, 5 km time and cigarettes per day charts render, including with gaps. Milestone table shows met / close (within 10%) / behind.

Tasks
- [x] `features/progress/` with fl_chart; gap-tolerant series.
- [x] `engine/milestones.dart` [§5.10] with tests.

---

## M5 — Import, export, runs, polish

_Reviewed 2026-12-07: `flutter analyze` clean, `flutter test` 104/104 pass. Open items below are carried into `docs/phase2/STORIES.md` (P2-00)._

### US-20 Run timer
**As** the user, **I want** an interval timer for run-walk and intervals, **so that** I can run without watching the clock.

Phone test: phase 1 run-walk plays a vibration or sound cue at each segment; works with the screen off; manual distance and time entry saved to `run_log`. Saturday picker offers long run or sport; test week shows the 5 km time trial.

Tasks
- [ ] Segment parser for run-walk and interval entries; timer with audio/vibration and foreground service or wakelock. _Parser, timer and cues done; no wakelock/foreground service, so cues may stop with the screen off. Carried to P2-00._
- [x] Manual entry form; `run_log` and `activity_log` writes.
- [ ] `LONG_RUN_OR_SPORT` picker. _Today only shows "or a sport"; no picker, `activity_log` never written. Carried to P2-00._

### US-21 Replace the plan with a newer one
**As** the user, **I want** to import a new `plan.json`, **so that** the plan can change without losing logs.

Phone test: import a file with higher `meta.version`: Today updates immediately and logs remain. Import an invalid file or one with the same or lower version: rejected with a clear reason, old plan still active.

Tasks
- [x] File picker; validation per §10 step 2; save to the documents folder.
- [x] Hot-swap the plan provider; never touch the DB; overrides stay unless cleared.
- [ ] Setting to clear overrides. _Not built. Carried to P2-00._

### US-22 Export my data
**As** the user, **I want** to export everything, **so that** I have a backup and data for check-ins.

Phone test: Settings → Export data opens the share sheet with one JSON file plus one CSV per table; files open correctly.

Tasks
- [x] Exporter over all tables [§11]; zip or multi-file share.
- [x] Tests on CSV escaping (notes with commas/newlines).

### US-23 Polish and release
**As** the user, **I want** a stable, accessible build, **so that** I can rely on it daily.

Phone test: dark mode, large font size, and a full day of use at the simulated dates without crashes; release APK installs.

Tasks
- [ ] Empty/loading/error states on every screen. _App-level only. Folded into Phase 2 design system (08)._
- [x] "Stop and call doctor" reachable from Today in every state [§14].
- [ ] Release signing and `flutter build apk --release`. _Still debug-signed. Carried to P2-00._
- [ ] Final walk through §13 and §14 on the phone. _Needs the user on a device. Carried to P2-00._

---

## Open questions
- Simulated-date setting (US-02) is an addition to the SPEC; confirm.
- Are the "Mood" and "Libido" fields in the §8 report logged anywhere? `daily_log` has only `energy_1_10`; the report also needs mood, libido, pain notes and missed-session reasons. A schema change or dropping those lines is needed before US-18.
- SPEC §5.1 puts the first check-in on 2026-12-20 (a Sunday, day 14), but §13 labels that date as week 2. This is consistent; noted only so tests use the same convention.
