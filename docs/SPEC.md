# Recomp Tracker — App Specification

Version 1.0 · 6 December 2026 · Flutter (Android first, iOS later) · single user, offline-first

## 1. Purpose

A personal app that tells the user exactly what to do today (workout, meals, supplements, habits), records what was done, and every 14 days turns the logs into a check-in with suggested plan adjustments.

The plan itself is **data, not code**. Everything about the plan lives in `assets/plan/plan.json`. The app reads it, resolves "today", stores logs in a local database, and never edits `plan.json`. When the plan changes after a check-in, a new `plan.json` replaces the old one and all logs survive.

**Human-readable plan:** `docs/plan/recomp_plan.md`. This is the reference for wording, cues and reasoning. When the markdown and the JSON disagree, `plan.json` wins in code; flag the mismatch.

### Goals

- Open the app at 06:00 and see today's session, meals and supplements in one screen.
- Log a full workout set-by-set in under 30 seconds of tapping per exercise.
- Produce the 2-week check-in report with one tap.
- Work with no internet.

### Non-goals (v1)

- No accounts, backend, sync or social features.
- No calorie counting by barcode or food search. The meal plan is fixed; the user ticks meals or logs swaps.
- No medical advice. The app only applies the rules in `plan.json`.
- No photo storage. Photos stay in the phone gallery; the app stores only the `PHOTO_SUMMARY` line (the user's privacy choice).

## 2. Project layout

```
recomp_tracker/
├── CLAUDE.md                     # working notes for Claude Code
├── pubspec.yaml
├── assets/
│   └── plan/
│       └── plan.json             # ← recomp_plan_data.json, renamed
├── docs/
│   ├── SPEC.md                   # this file
│   └── plan/
│       └── recomp_plan.md        # ← "Body Recomposition Plan — 12-Month Roadmap", exported
├── lib/
│   ├── main.dart
│   ├── app/                      # router, theme, app shell
│   ├── core/                     # clock, date utils, Range type, constants
│   ├── plan/                     # plan.json models, loader, validation
│   ├── engine/                   # pure Dart rules: schedule, progression, nutrition, adjustments, supplements, smoking
│   ├── data/                     # Drift database, tables, DAOs, repositories
│   ├── features/
│   │   ├── today/
│   │   ├── workout/
│   │   ├── meals/
│   │   ├── daily_log/
│   │   ├── checkin/
│   │   ├── progress/
│   │   ├── plan_browser/
│   │   └── settings/
│   └── notifications/
└── test/
    ├── engine/                   # unit tests for every rule in §5
    └── fixtures/plan.json        # copy of the asset, frozen for tests
```

`pubspec.yaml` asset entry:

```yaml
flutter:
  assets:
    - assets/plan/plan.json
```

**Rule:** `lib/engine/` is pure Dart with no Flutter or database imports. It takes the plan, a date and log data, and returns plain objects. This makes every rule unit-testable.

## 3. Packages

| Need | Package |
| --- | --- |
| State management | `flutter_riverpod` (+ `riverpod_annotation`, `riverpod_generator`) |
| Local database | `drift`, `drift_flutter`, `sqlite3_flutter_libs` |
| JSON models | `freezed`, `json_serializable` |
| Routing | `go_router` |
| Charts | `fl_chart` |
| Notifications | `flutter_local_notifications`, `timezone` |
| File import/export | `file_picker`, `share_plus`, `path_provider` |
| Dates | `intl` |

## 4. Plan data contract (`plan.json`)

All dates are local dates in Asia/Kolkata. Units: kg, cm, kcal, g, L.

### 4.1 Value shapes to handle

The JSON mixes scalars and ranges. Parse these through one helper type:

- **Range:** a number `5` or a two-item list `[5, 8]`. Model it as `Range(min, max)`, where a scalar gives `min == max`.
- **Rep fields:** `repMin` / `repMax` can be `null`. That means "as many as possible" (AMRAP). The cue says how many to leave in reserve (for example, "Max minus 2").
- **`rpe`:** a string such as `"7-8"`, or `null`. Parse it into a Range and keep the raw string for display.
- **`unit`:** `"reps"` or `"sec"`. `perSide: true` means the number applies to each side.

### 4.2 Top-level keys

| Key | Use |
| --- | --- |
| `meta` | `version` (int), `startDate` (`2026-12-07`, a Monday), units |
| `profile` | Baseline body data. Display only. |
| `phases[]` | `id`, `name`, `weeks` [first, last], `start`, `end`, `entryCheck` text |
| `deloadWeeks[]` / `deloadRule` | Week numbers that are deloads |
| `schedule` | `schedule[phaseId][Mon..Sun]` = a token string (see 4.3) |
| `workouts` | Map of workout id → `{name, phase, exercises[]}`. `P1_UPPER_CIRCUIT` also has `rounds` and `restBetweenRoundsSec`. |
| `phase3Changes[]` | Text modifiers applied when the schedule token contains `P3` |
| `running` | `phase1[]` (run-walk by week), `phase2_intervals[]`, `phase2_long[]`, `phase3` (text by day), `tests[]` |
| `warmup[]`, `cooldown[]`, `dailyMobility[]` | Checklist strings |
| `progressionRules[]` | Text. The logic is in §5.4. |
| `nutritionTargets[]` | Targets by week range |
| `maintenanceWeeks` | `{weeks: [14, 26], kcal: 2250}` overrides the kcal target in those weeks |
| `dailyTargets` | water, salt, sugar, `steps[]` by week range |
| `mealSlots` | Slot id → time (`pre`, `bf`, `mm`, `lunch`, `eve`, `dinner`, `late`) |
| `foods` | Food id → name + kcal / proteinG / carbG / fatG / fibreG per serving |
| `mealPlan` | `mealPlan[Mon..Sun][slot]` = list of food ids (repeats mean 2 servings) |
| `mealPlanTotals` | Precomputed daily totals. Recompute in code and assert they match within ±1. |
| `mealPlanWeek31Add[]` | Extra items from week 31 |
| `supplements[]` | `id`, `name`, `dose`, `timing`, `startWeek`, `condition`, `cycle`, `stopIf[]`, `optional` |
| `smoking` | `baselinePerDay` 10, `quitDate`, `quitline` |
| `tracking` | Which metrics to log, how often; `checkInEveryDays` 14; `photoAnalysis` |
| `adjustmentRules[]` | Text versions of §5.6 |
| `milestones[]` | Targets at weeks 12, 26 and 52 |
| `photoBaseline` | Baseline from the 6 December 2026 photo analysis |

### 4.3 Schedule tokens

A day's value is one string. Split it on `+` into components. A component containing `|` is an alternation (see §5.2).

| Token | Meaning | Screen |
| --- | --- | --- |
| A key of `workouts` (`P0_LIGHT`, `P1_FBA`, …) | Strength session | Workout player |
| `P3` | Apply `phase3Changes` to the session | Banner on the workout |
| `WALK30` | 30-minute brisk walk | Timer card |
| `MOBILITY` | Daily mobility checklist | Checklist |
| `RUNWALK` | Phase 1 run-walk for this week (§5.3) | Run card |
| `CORE` | RKC plank 3 × 20–30 s, Pallof press 2 × 10/side, calf raise 2 × 15 | Checklist |
| `INTERVALS`, `TEMPO_OR_INTERVALS` | Wednesday quality run (§5.3) | Run card |
| `LONG_RUN_OR_SPORT` | Saturday long easy run, or sport (user picks) | Run card + picker |
| `SPORT_EASY`, `SPORT_OR_SWIM` | Football, badminton or swim, 45–60 min easy | Activity log |
| `REST`, `YOGA` | Rest day + 30-minute yoga flow | Checklist |

Any unknown token: show it as plain text and log a warning. Never crash.

## 5. Engine rules (pure Dart)

### 5.1 Plan clock

- `week = floor((date − startDate).inDays / 7) + 1`. Week 1 starts Monday 7 December 2026.
- `phase` = the phase whose `weeks` range contains `week`. `phaseWeek = week − phase.weeks[0] + 1`.
- `isDeload = deloadWeeks.contains(week)`.
- Before `startDate`: show a "Plan starts 7 December" screen. If `week > 52`: show "Plan complete — import the next plan" and keep logging working.
- Inject a `Clock` so tests can fix "today".

### 5.2 Today's session

1. Get `schedule[phase.id][weekdayShortName]`.
2. For alternation `X|Y`: use `X` when `phaseWeek` is odd, `Y` when even. With the stored strings, Phase 1 runs A-B-A in odd weeks and B-A-B in even weeks.
3. **Deload:** every exercise gets `sets = ceil(sets / 2)` and a suggested load of 90% of the last working weight. All runs become easy runs of the same duration.
4. **Light day** (§5.5): keep the warm-up, the first exercise and mobility only.

### 5.3 Running resolver

| Phase | Token | Source |
| --- | --- | --- |
| 0 | — | No runs (walks only) |
| 1 | `RUNWALK` | `running.phase1` entry whose `weeks` contains `week` |
| 2 | `INTERVALS` | `running.phase2_intervals` entry. **No entry** (weeks 20, 26, 30) or deload → 25 min easy run. |
| 2 | `LONG_RUN_OR_SPORT` | `running.phase2_long` entry; `min` is a Range |
| 3 | `TEMPO_OR_INTERVALS` | `running.phase3.wed`: tempo in odd `phaseWeek`, 1 km repeats in even `phaseWeek` |
| 3 | `LONG_RUN_OR_SPORT` | `running.phase3.sat` |
| any | Test week | If `running.tests` has this `week`, Saturday becomes a 5 km time trial with the stated target |

### 5.4 Progression (per exercise)

The exercise → equipment mapping is not in `plan.json`. Keep it in `lib/engine/equipment.dart` as a map from exercise id to `barbellUpper | barbellLower | dumbbell | cable | bodyweight`.

- **Increase** when, in the last session, every set reached `repMax` and every logged RPE was ≤ 8.
- **Increment:** barbell upper +2.5 kg; barbell lower +5 kg; dumbbell → next size in the user's dumbbell list (Settings); cable +1 stack step (default 2.5 kg, Settings); bodyweight → +1 rep target, or less assistance.
- **Hold** otherwise. Show last session's numbers beside each set field.
- **Stall:** no gain in either load or total reps across 3 sessions of that exercise → suggest −10% load.
- **AMRAP sets** (`repMax == null`): the target is last session's reps + 1.
- **Estimated 1RM** for charts: Epley, `w × (1 + reps / 30)`, for sets of 10 reps or fewer.
- **Substitutes:** the user can swap to any id in `substitutes`. Log the swap against the substitute's id.

### 5.5 Readiness (bad-day rule)

Light day if last night's sleep < 6 h, OR waking HR ≥ (7-day average + 10). With fewer than 4 HR readings in the last 7 days, skip the HR test. Settings has a "beta-blocker" switch: when on, the HR test is off.

### 5.6 Nutrition

- **kcal target** = the `nutritionTargets` entry for this week, then the `maintenanceWeeks` override, then plus the user's accepted `kcalOffset` (§5.7). Floor: never show below 1,700 kcal; if a rule would go lower, show "talk to your doctor" instead.
- **Menu** = `mealPlan[weekday]`. From week 31, append `mealPlanWeek31Add`. An empty slot shows "300 ml water".
- **Day totals** = the sum over food ids. Logged swaps replace a slot's items.
- **Protein hit** = logged protein ≥ target min, or the user ticks it manually.

### 5.7 Check-in and adjustment engine

Check-in day: every 14 days from `startDate` (first one: Sunday 20 December 2026). Photo analysis prompt: every 8 weeks (first one: Sunday 31 January 2027).

**Inputs:**
- `wNow` = mean weight over the last 14 days; `wPrev` = mean over the 14 days before. Each window needs ≥ 10 weigh-ins, or the result is "not enough data".
- `dW = wNow − wPrev` (negative = loss).
- `dWaist` = this check-in's waist − the last check-in's waist.

**Weeks 1–30, evaluated in this order (first match wins):**

| # | Condition | Suggestion |
| --- | --- | --- |
| 1 | `dW < −1.5` | +150 kcal |
| 2 | `dW > −0.4` and `dWaist ≤ −1.0` | No change (recomposition) |
| 3 | `dW > −0.4` and `dWaist ≥ 0` | −150 kcal **or** +2,000 steps (user picks one) |
| 4 | `−1.0 ≤ dW ≤ −0.6` | No change (on track) |
| 5 | anything else | No change |

**Weeks 31–52:** weight up > 1.0 kg over 4 weeks → −150 kcal. Otherwise no change.

**Extra flags** (shown as advice, not rules):
- 2+ main lifts whose e1RM dropped in 2 consecutive sessions → "+150 kcal on training days; check sleep".
- 7-day average waking HR up ≥ 5 vs the previous 7 days → "Easy runs only this week; tell your doctor if it continues".

The user must accept a suggestion before it applies. Accepted changes are stored as rows in `plan_override` (kcal offset or step offset, with date and reason).

### 5.8 Supplements

- Due when `week ≥ startWeek` and any `condition` is met. Conditions are switches in Settings ("Vitamin D low", "Constipated", "Fish fewer than 2×/week", "Liver and thyroid tests normal"). `startWeek: null` means it depends only on the condition.
- **Ashwagandha cycle** from week 8: on for 12 weeks, off for 4 (on 8–19, off 20–23, on 24–35, off 36–39, on 40–51).
- **Timing:** creatine with breakfast; whey per the meal plan; shilajit with lunch and dinner (dose as entered by the user from their doctor's note); isabgol at 22:45, shown with a "2 h apart from medicine" note.
- `stopIf` items show as a warning card with a "Stop and call doctor" button that disables the supplement.

### 5.9 Smoking

- Daily target = `max(0, 10 − week)`. Zero from week 10 (8 February 2027). Hard quit date: 15 February 2027.
- Log each cigarette with one tap. Show today vs target, days smoke-free and the quitline number (1800-11-2356) with a call button.
- A craving button starts a 4-minute timer with the breathing cue.

### 5.10 Milestones

On the Progress screen, compare the latest data to the next `milestones` entry and show each field as met, close (within 10%) or behind.

## 6. Local database (Drift)

| Table | Columns |
| --- | --- |
| `daily_log` | date (PK), weight_kg, waking_hr, sleep_h, steps, water_l, cigarettes, protein_hit, kcal, energy_1_10, notes |
| `workout_session` | id, date, workout_id, phase, week, is_deload, is_light_day, started_at, finished_at, notes |
| `set_log` | id, session_id, exercise_id, set_no, weight_kg, reps, seconds, rpe, is_substitute |
| `run_log` | id, date, type (runwalk / easy / interval / tempo / long / test), distance_km, duration_min, notes |
| `activity_log` | id, date, type (walk / sport / swim / yoga / mobility), minutes |
| `meal_log` | id, date, slot, eaten (bool), swapped_food_ids (JSON), kcal, protein_g |
| `supplement_log` | id, date, supplement_id, taken (bool), time |
| `measurement` | id, date, waist_cm, hip_cm, chest_cm, arm_cm, thigh_cm, shoulder_cm, bodyfat_scale_pct |
| `performance_test` | id, date, max_pushups, max_pullups, plank_s, sit_reach_cm, five_k_min |
| `checkin` | id, date, week, d_weight, d_waist, rule_fired, suggestion, accepted (bool), report_text |
| `photo_summary` | id, date, bf_low, bf_high, apt, rounded_shoulders, top_priority, raw_line |
| `lab_result` | id, date, marker, value, unit |
| `plan_override` | id, date, kind (kcal / steps), delta, reason, active |
| `settings` | key, value (dumbbell sizes, cable step, beta-blocker, class nights, rack available, notification times) |

## 7. Screens

| Screen | Contents | Done when |
| --- | --- | --- |
| **Today** | Week, phase and deload badges; readiness check (sleep + waking HR, 2 fields); today's session card; meals by time with tick boxes; supplements due; steps / water / cigarettes counters | Everything for the day is reachable from here in 1 tap |
| **Workout player** | Warm-up checklist → each exercise with cue, target sets × reps, RPE, last session's numbers, suggested load, rest timer, substitute picker → cooldown | Logging a set takes 2 taps when the defaults are right; the rest timer starts on save |
| **Run** | Interval timer for run-walk / intervals; manual entry of distance and time | Phase 1 run-walk plays with an audio or vibration cue per segment |
| **Meals** | Today's menu with macros per slot; swap a slot with foods from `foods`; day totals vs target | Totals update live; swaps persist |
| **Daily log** | Weight, HR, sleep, steps, water, cigarettes, energy | Morning entry in under 20 s |
| **Check-in** | Wizard: measurements → performance tests (every 4 weeks) → paste `PHOTO_SUMMARY` (every 8 weeks) → result of §5.7 → accept / skip → generate report | The report text matches §8 and opens the share sheet |
| **Progress** | Charts: weight (daily + 7-day average), waist, e1RM for squat / deadlift / bench / pull-ups, 5 km time, cigarettes per day; milestone table | Charts work with gaps in data |
| **Plan browser** | Read-only view of phases, workouts, meals and rules from `plan.json` | Any exercise's cue is findable in 2 taps |
| **Settings** | Equipment, dumbbell sizes, beta-blocker switch, supplement conditions, class nights, notification times, import plan, export data | Importing a valid `plan.json` hot-swaps the plan |

## 8. Check-in report (text the app generates)

```
CHECK-IN — Week {week}, Phase {phase} ({date})
Weight: 14-day avg {wNow} kg (prev {wPrev}, change {dW})
Waist {waist} | Hip {hip} | Chest {chest} | Arm {arm} | Thigh {thigh} cm | Scale BF {bf}%
Waking HR avg {hr} | Steps avg {steps} | Sleep avg {sleep} h | Cigarettes/day {cigs}
Top sets: Squat {w×r@rpe} | Deadlift {…} | Bench {…} | Pull-ups {…} | OHP {…}
Runs: {summary}
Missed sessions: {n} ({reasons}) | Missed meals: {n}
Pain / acidity / bloating: {notes}
Energy {e}/10 | Mood {m}/10 | Libido {l}/10
Rule fired: {rule} → {suggestion} ({accepted|skipped})
{PHOTO_SUMMARY line if any}
```

## 9. Notifications (default times, IST; editable)

| Time | Message | Days |
| --- | --- | --- |
| 06:00 | Water 300 ml + log weight and waking HR | Daily |
| 06:25 | Gym: {session name} | Training days |
| 07:55 | Breakfast + creatine | Daily |
| 10:30 | Tea + snack | Daily |
| 10:00–18:00, hourly | Stand and walk 3–5 min | Weekdays |
| 13:30 | Lunch (+ shilajit) | Daily |
| 14:00 | 10-minute walk | Daily |
| 16:30 | Snack + tea | Daily |
| 20:00 | Dinner (+ shilajit) | Daily |
| 20:30 | 10-minute walk | Daily |
| 22:45 | Post-class snack (+ isabgol if due) | Daily |
| 22:15 / 23:00 | Wind down, phone away | Non-class / class nights |
| 08:00 Sunday | Check-in due | Every 14 days |

## 10. Plan updates

1. Settings → "Import plan" → pick a `.json` file.
2. Validate: it parses; `meta.version` > the current version; every workout id named in `schedule` exists; every food id in `mealPlan` exists.
3. On success, save it to the app documents folder as `plan.json`. That copy wins over the bundled asset.
4. Never touch the database on import. Overrides stay unless the user clears them.

## 11. Export

Settings → "Export data": all tables as one JSON file + one CSV per table, shared via the share sheet. Used for backups and for sending data to an AI at check-ins.

## 12. Build order

| Milestone | Scope | Target |
| --- | --- | --- |
| M1 | Project setup, plan models + loader + validation, plan clock, schedule resolver, Today screen (read-only), engine tests | Week 1 |
| M2 | Drift database, workout player with set logging, progression engine, rest timer | Week 2 |
| M3 | Daily log, meals with ticks and swaps, supplements, smoking counter, notifications | Week 3 |
| M4 | Check-in wizard, adjustment engine, report, Progress charts, milestones | Week 4 |
| M5 | Plan import, data export, run timer, polish | Week 5–6 |

## 13. Acceptance tests (engine, fixed clock)

| Date | Expected |
| --- | --- |
| 2026-12-06 | Before start → "Plan starts 7 December" |
| 2026-12-07 (Mon) | Week 1, phase 0, `P0_LIGHT`, not deload |
| 2026-12-20 (Sun) | Week 2, `REST+YOGA`, check-in due |
| 2026-12-21 (Mon) | Week 3, phase 1, phaseWeek 1 → `P1_FBA` |
| 2026-12-22 (Tue) | Run-walk "8x(1 min jog + 2 min walk)" + core + upper circuit |
| 2026-12-23 (Wed) | `P1_FBB` |
| 2026-12-28 (Mon) | Week 4, phaseWeek 2 → `P1_FBB` |
| 2027-01-25 (Mon) | Week 8, phaseWeek 6 (even) → `P1_FBB`, deload: sets halved, load 90% |
| 2027-01-31 (Sun) | Photo analysis due |
| 2027-02-08 (Mon) | Week 10, cigarette target 0 |
| 2027-03-08 (Mon) | Week 14, maintenance week → 2,250 kcal |
| 2027-03-15 (Mon) | Week 15, phase 2 → `P2_UA`, 1,900–1,950 kcal |
| 2027-05-05 (Wed) | Week 22 → interval "5x800 m @ 5:50/km" |
| 2027-04-21 (Wed) | Week 20 → deload, easy 25 min run (no interval entry), ashwagandha off |
| 2027-05-19 (Wed) | Week 24 → ashwagandha on (if its condition switch is on) |
| 2027-07-05 (Mon) | Week 31, phase 3 → `P2_UA` + P3 banner, 2,250–2,300 kcal, week-31 meal additions |
| 2027-12-06 (Mon) | Week 53 → "Plan complete" |

Also assert: recomputed `mealPlanTotals` match the JSON within ±1; every schedule token resolves; the adjustment table in §5.7 gives the expected result at each boundary (−1.5, −1.0, −0.6, −0.4).

## 14. Safety and wording

- Show "This app follows a general plan and does not replace your doctor" in Settings and on first launch.
- The "Stop and call doctor" cards (supplement `stopIf`, chest pain during exercise) are always one tap from Today.
- The app suggests and never applies changes silently.
