# Phase 2 — User stories and tasks

Derived from `docs/phase2/00_INDEX.md` and feature files 01–09 (file numbers in brackets). Stories run in the index's build order and continue the Phase 1 numbering (US-24 onward). Each story = one PR.

**Rules for every story**
- New rules live in `lib/engine/` (pure Dart) with tests in `test/engine/`, same as Phase 1.
- Every new table or column bumps `schemaVersion` with an `onUpgrade` step and a migration test (Phase 1 is at v1 with no migrations yet).
- Never edit `plan.json`, `exercise_library.json` or `recipes.json` to make code pass. If data looks wrong, stop and say so.
- New packages in Phase 2: `wakelock_plus`, `connectivity_plus` (offline check for video links), `home_widget`, `workmanager`. Add each with the story that first needs it.
- Phone tests that name a date use the debug "Simulated date" setting.

---

## P2-00 — Phase 1 carry-over

### US-24 Finish Phase 1
**As** the user, **I want** the leftover Phase 1 gaps closed, **so that** Phase 2 builds on a complete, releasable app.

Phone test: export data, uninstall the debug build, install the release APK (see `docs/RELEASE.md`; a different signing key cannot update in place). Saturday in week 3: the run card has a Run / Sport switch; Sport + minutes logs to `activity_log`. During a run-walk the screen stays on and cues keep sounding. Settings → Clear plan overrides asks to confirm, then Today's kcal target returns to the plan. Walk through SPEC §13 and §14 on the phone.

Tasks
- [x] Release signing config (keystore outside the repo, `key.properties` git-ignored) and `flutter build apk --release` [US-23]. _Verified with a throwaway keystore; real keystore is yours to create (`docs/RELEASE.md`)._
- [x] Settings → "Clear plan overrides" with a confirm dialog; sets `plan_override.active = false`, rows kept for history and export [US-21].
- [x] `LONG_RUN_OR_SPORT` Run / Sport switch on the run screen; sport + minutes writes `activity_log` (first writer of that table). The sport's name is not stored (table has no column) [US-20].
- [x] `wakelock_plus` during the run timer: keeps the screen on while timing. Cues still stop if the phone is locked (no foreground service) [US-20].
- [x] Debug-only seeder (Settings → Debug): 28 days of daily logs, goblet-squat sessions and two waist measurements, so check-in and Progress can be tested [US-17].
- [x] User: SPEC §13/§14 phone walkthrough; passed 2026-12-07, recorded under M5 in `docs/USER_STORIES.md`.

---

## P2-01 — Design system [08]

### US-25 Theme and tokens
**As** the user, **I want** one consistent, readable look in light and dark, **so that** the app is easy to use at the gym and at night.

Phone test: switch the system between light and dark: every screen follows; after 20:00 the app goes dark when "Theme: auto" is set. Numbers don't jiggle as they change (tabular figures).

Tasks
- [x] `lib/ui/theme/`: `ColorScheme.fromSeed(#2E7D6B)`, `AppAccents` `ThemeExtension` (training, food, habits, success, warning, danger) for both themes [08 Theme].
- [x] Type scale from the table; tabular figures helper; `AppSpace` constants; radii and tonal surfaces [08 Typography, Spacing].
- [x] Theme setting: system / light / dark / auto-after-20:00. _Auto = dark 20:00–06:00 IST, else system; re-evaluated on settings change and app resume, not by a timer._
- [x] Remove hard-coded colours outside `lib/ui/theme/` (replace the Phase 1 `Colors.teal` seed).

### US-26 Component kit
**As** the developer, **I want** shared components with golden tests, **so that** every Phase 2 screen is built from the same tested pieces.

Tasks
- [x] `lib/ui/`: `AppCard`, `NextUpCard`, `RingStat`, `Stepper` (long-press repeat), `SetRow`, `RestTimerBar`, `BadgeChip`, `StepList`, `EmptyState`, `StopCard`. `ImageFlip` arrives in US-29 [08 Components].
- [x] Motion constants (150/250/400 ms, `easeOutCubic`); skip non-essential motion when `MediaQuery.disableAnimations` (widget test) [08 Motion].
- [x] `AppHaptics` for the four events in the haptics table [08 Haptics].
- [x] Golden test per component in both themes.

### US-27 Five-tab navigation and screen states
**As** the user, **I want** Today · Train · Food · Progress · More tabs, **so that** I always know where things are.

Phone test: each tab opens; the workout player and cooking view are full screen with no bottom bar; back from them returns to the same tab. Large font (130%) causes no overflow.

Tasks
- [x] go_router `StatefulShellRoute` with 5 branches; move existing screens under Train / Food / More as listed [08 Navigation]. _Player and run screen are full screen (root navigator)._
- [x] Loading / empty / error states on every screen using `EmptyState` (closes the Phase 1 US-23 item). _Plan load/error, Today messages, missing workout. Progress has no empty state of its own._
- [x] Semantics labels or tooltips on icon-only buttons; done/deload never shown by colour alone [08 Accessibility]. _Audited: already in place._
- [x] Widget tests at `textScaler` 1.3 for Today and Player. _Recipe (all 28 recipes) and Shopping added with US-38 / US-41._
- [X] User: phone test above (each tab opens, full-screen player/run, back returns to the same tab, 130% font).

---

## P2-02 — Media and offline content [09]

### US-28 Load and validate bundled content
**As** the user, **I want** all guides and recipes to work offline and never crash on missing content, **so that** I can use them in a basement gym.

Phone test: flight mode, fresh install: Settings → About shows content credits; (debug) "Content health" lists no problems.

Tasks
- [x] `tools/gen_asset_list.sh`; register `assets/content/` and every `assets/exercises/<folder>/` in `pubspec.yaml` [09 Asset registration]. _Script prints the lines; output pasted into `pubspec.yaml`. Re-run it when exercise folders change._
- [x] freezed models for `exercise_library.json` and `recipes.json`. A `null` `source` means no photo; treat it as `match: none` (the data uses `null`, the spec says `none`).
- [x] `ContentRepository` loaded once via `compute`; Riverpod providers.
- [x] Validation (assert in debug, log in release) + `flutter test` content tests: every plan exercise id and substitute in the library; every plan food in `recipes.foods`; every `recipeId` and ingredient id resolves; every `images[]` path loads with `rootBundle.load` [09 Loading].
- [x] Settings → About: content credits (Free Exercise DB, Unlicense); debug-only content-health list [09 Credits].
- [x] Record Phase 1 release APK size now as the baseline for the ≤ 10 MB budget check. _65,319,975 B (`Recomp Phase 1.apk`), in `docs/RELEASE.md`._
- [X] User: phone test above (flight mode, fresh install: Settings → About shows credits; debug build: "Content health" says No problems).

---

## P2-03 — Exercise guide [01]

### US-29 Exercise guide page
**As** the user, **I want** start/end photos, 3 cues and common mistakes for each exercise, **so that** no exercise name is a guess.

Phone test: open Face pull: photos cross-fade Start ⇄ Finish; tap pauses; swipe steps. Goblet squat shows "Photo shows a close variation". Copenhagen shows the muscle placeholder, no apology text. "Your history" shows the last 3 top sets. Tapping a substitute opens its guide.

Tasks
- [x] `ImageFlip` (1.2 s hold, 300 ms fade, tap/swipe; side by side when animations are disabled); `cacheWidth` set [01 A, 09 Images]. _`lib/ui/image_flip.dart`; `cacheWidth` = screen width × pixel ratio, shared with the player's precache._
- [x] Guide screen: muscle chips (display-name map), level, DO / AVOID, "Full instructions" expander, substitutes, history from the DB (top sets + best e1RM). _`lib/features/exercise/exercise_guide.dart`: screen at `/train/exercises/:id` and a bottom sheet._
- [x] Fallback: a plan exercise without a library entry shows the plan `cue` + `EmptyState` and logs a content warning.
- [x] Test iterating `plan.json`: all 38 exercises and their substitutes open with cues and mistakes; `close` caption on the 10; placeholder on the 2.

- [X] User: phone test above (Face pull flip/tap/swipe, Goblet squat caption, Copenhagen placeholder, history, substitute).

### US-30 Exercise library
**As** the user, **I want** to browse and search all exercises, **so that** I can learn the next phase's moves ahead of time.

Phone test: Train → Exercises: today's exercises first, then this phase, then A–Z. Search "pull" → pull-up, pull-up negative, pulldown, pull-through, face pull. Filter chips narrow by muscle, equipment, "In this phase".

Tasks
- [x] Library grid with small thumbnails, search, filter chips, sort order [01 B]. _Train → Exercises. Equipment for the 7 library-only extras falls back to Bodyweight (not in `equipmentOf`)._
- [x] Search/sort in a pure function with unit tests (the "pull" case).

- [X] User: phone test above (search "pull", sort order, filter chips).

### US-31 Guide entry points
**As** the user, **I want** the guide one tap from wherever I see an exercise, **so that** I can check form mid-workout.

Phone test: in the player, tap the exercise name → guide sheet → back to the same set. First time an exercise appears, a "New exercise — see how" banner shows; after opening the guide it never shows again.

Tasks
- [x] Bottom-sheet guide from the player header (name or ⓘ), keeping player state. _Root-navigator sheet; substitutes open inside it._
- [x] `guide_seen` per exercise in `settings`; first-time banner.
- [x] Plan browser exercise taps → guide; Today "Preview workout" list with thumbnails [01 C].
- [x] Precache the next exercise's images when the player moves (`precacheImage`).

- [X] User: phone test above (player guide sheet keeps the set, first-time banner, Plan/Today taps).

---

## P2-04 — Workout player redesign [05]

### US-32 Pre-session and warm-up
**As** the user, **I want** to see what's coming and how long it takes before I start, **so that** I can plan my morning.

Phone test: Start → sheet with session name, estimated time, deload/light-day badge, readiness fields if not logged, exercise list with thumbnails. Swipe left on an exercise → substitute. Warm-up checklist; "Skip warm-up" needs a second tap.

Tasks
- [x] `engine/session_estimate.dart`: sets × (45 s + rest) + 10 min warm-up + 6 min cooldown, with tests.
- [x] Pre-session sheet; readiness inline (reuses `engine/readiness.dart`) with the light-day reason. _Shown before the first set of a session; `ReadinessCard` is now shared with Today._
- [x] Warm-up checklist with confirm-to-skip.

- [ ] User: phone test above (Start → sheet, swipe-left swap, readiness fields, warm-up skip needs 2 taps).

### US-33 One exercise at a time, logged in one tap
**As** the user, **I want** the suggested set pre-filled so one tap logs it, **so that** logging never slows my workout.

Phone test: a 3-set exercise with correct suggestions logs in 3 taps. RPE chips are optional. After the last set the pager slides to the next exercise (swipe back cancels). Plank runs a hold timer with 3-2-1; Copenhagen runs twice with "Switch sides". An AMRAP set starts at last reps + 1. The Phase 1 upper circuit shows rounds.

Tasks
- [x] Horizontal pager, header (target, last time, suggestion with reason), `SetRow` list, rotating cue, add set, swap [05 §3]. _Page per exercise, then cool-down; rotating cue cycles the plan cue then the library cues._
- [x] Active set pre-filled with suggested weight and top of rep range; blank RPE counts as 8 in progression.
- [x] `engine/set_timer.dart` state machine for time-based and per-side sets; unit tests.
- [x] AMRAP start value; round-based circuit layout.
- [x] Auto-advance (600 ms, cancellable) with an on/off setting. _Setting in Settings → Workout player._
- [x] Widget test counting taps for a 3-set exercise.

- [ ] User: phone test above (3 taps for 3 sets, RPE chips optional, auto-advance and swipe-back cancel, plank 3-2-1, Copenhagen sides, AMRAP start, circuit rounds).

### US-34 Rest timer that survives the background
**As** the user, **I want** the rest timer to alert me even if I switch apps, **so that** I don't over-rest.

Phone test: tick a set → sticky timer shows the next set; +15 / −15 / Skip work. 10 s left: light haptic. At 0: 3 heavy haptics + sound (if not silent). Switch to another app: a notification fires at 0. Screen stays on during the session and turns off normally after the summary.

Tasks
- [x] `RestTimerBar` on wall-clock end time (not a counting tick), so it's correct after background. _Haptic at 10 s and 3 heavy haptics at 0 are driven by the player._
- [x] Scheduled local notification at the end time; cancelled on skip/resume. _Scheduled when the app is backgrounded, cancelled on resume/skip/adjust._
- [x] `wakelock_plus` for the session (setting, default on); release on summary or exit.
- [x] Settings: rest-end sound on/off. _No silent-mode check: plays the system alert sound._

- [ ] User: phone test above (sticky bar, ±15, Skip, haptics, background notification at 0, screen stays on).

### US-35 Plate calculator
**As** the user, **I want** to see which plates to load, **so that** I don't do arithmetic between sets.

Phone test: tap 62.5 kg on bench → "bar 20 + each side: 20, 1.25". An impossible weight offers the nearest loadable one.

Tasks
- [x] `engine/plates.dart` (bar weight, available plates; nearest loadable weight) with tests for 20–150 kg in 2.5 kg steps.
- [x] Settings: bar weight (20), plates (1.25, 2.5, 5, 10, 15, 20).
- [x] Sheet on barbell exercises only (from the equipment map).

- [ ] User: phone test above (62.5 kg bench plates, impossible weight offers nearest).

### US-36 Personal bests, summary and recovery
**As** the user, **I want** a summary with my PBs and next session's targets, **so that** I can see progress the moment I finish.

Phone test: beat a previous e1RM → success badge on the set + one heavy haptic. Summary shows duration, sets done/planned, volume, PBs, "Next time", note and 1–5 energy. Kill the app mid-session → reopen → "Resume session (started 06:34)?" with all sets. A session left open > 4 h is closed automatically.

Tasks
- [x] `personal_best` table (exercise_id, date, kind, value) — schema v2 + migration test. _Also adds `workout_session.energy` and `set_log.logged_at`._
- [x] `engine/personal_best.dart`: e1RM PB (Epley, ≤ 10 reps) and most-reps-at-weight; tests with fixture history.
- [x] Summary screen; "Next time" from the progression engine; note + energy saved on `workout_session` (add columns if missing).
- [x] Resume prompt with start time; auto-close after 4 h.

- [ ] User: phone test above (PB badge and heavy haptic, summary, kill-app resume, 4 h auto-close).

---

## P2-05 — Recipes and cooking [02]

### US-37 Kitchen units
**As** the user, **I want** quantities in teaspoons, pinches and sprigs, **so that** I can cook without a scale for small things.

Tasks
- [x] `lib/engine/kitchen_units.dart` per the table [02 Kitchen units].
- [x] Unit tests: 5 ml oil → "1 tsp"; 0.5 g turmeric → "¼ tsp"; 0.3 g turmeric → "a pinch"; 0.1 bunch coriander → "a few sprigs"; salt and hing rules; grams rounded to 5 g above 20 g. _Salt ≥ ¼ tsp shows "to taste (about X tsp)"; only powders, salt and hing say "a pinch"._

### US-38 Meal detail and recipe view
**As** the user, **I want** each meal's dishes with ingredients and numbered steps, **so that** what I cook matches the plan's calories.

Phone test: Food → Lunch → macros and items; salad shows its prep note inline. Open chicken curry: scale to 3 servings → every quantity triples; tick ingredients and steps; the screen stays on. Close and reopen: ticks reset. "Find a video" opens YouTube search; in flight mode it's disabled with "Needs internet".

Tasks
- [x] Meal detail screen (items, prep notes, swap, mark eaten) [02 A].
- [x] Recipe screen: servings 1–6, in-memory ticks, batch/quick notes, wakelock while open [02 B].
- [x] `engine/recipe_scale.dart` with the chicken-curry × 3 test.
- [x] Video button: `https://www.youtube.com/results?search_query=` + encoded `youtubeSearch`, `LaunchMode.externalApplication`; disabled offline via `connectivity_plus` [09 External links].

### US-39 Recipe list and Sunday batch cook
**As** the user, **I want** a recipe list and a weekly batch-cook plan, **so that** Sunday prep covers the week.

Phone test: Food → Recipes: "This week" first; filters Breakfast/Lunch/Dinner/Snack/Batch-cookable/Under 15 min. Food → Batch cook lists chicken curry × 4, dal tadka × 5, hung curd × 5 for a week-1–30 menu. Swapping a food shows each option's recipe time.

Tasks
- [x] Recipe list with meal-time filters derived from `mealPlan` slots [02 C]. _pre / mm / eve / late slots count as Snack; "Under 15 min" includes 15._
- [x] `engine/batch_cook.dart` (servings = occurrences in the 7-day menu, incl. week-31 additions) with the golden counts above [02 D]. _Real data gives chicken curry × 4, dal tadka × 5, hung curd × 5. On Sunday the screen shows the coming week._
- [x] Recipe time on swap options [02 Swaps].

---

## P2-06 — Shopping list [03]

### US-40 Shopping-list engine
**As** the developer, **I want** a Dart port of the reference algorithm, **so that** lists match the agreed golden outputs.

Tasks
- [x] `lib/engine/shopping.dart` ported from `docs/phase2/reference/shopping_reference.py`: period, daily need (+ week-31 adds), expand, home-made curd, classify, round (loose step / least-waste then fewest packs), low-use warning, subtract "have", sort [03 Algorithm]. _A Sunday shop covers the plan week starting the next day; calendar month pro-rates its last week. Output matches `shopping_reference.py` on all 4 examples._
- [x] Golden tests from `reference/examples/*.txt` (week_1, two_weeks, four_weeks, four_weeks_from_week_29) and the golden-values table.
- [x] Unit tests: packs for eggs 20 / 40 / 7, milk 1.7 L, hung curd 500 g; spices only under pantry; freezer moves chicken/fish to 2-week top-ups in month mode; home-made curd conversion.

### US-41 Shopping screen
**As** the user, **I want** a weekly, 2-week or monthly list I can tick off and share, **so that** I buy the right amounts.

Phone test: Food → Shopping → 1 wk / 2 wk / Month. Tick items → they sink and strike through; restart → ticks remain; ⟳ keeps ticks on unchanged items. Long-press → "Used in…". Share → WhatsApp text with unticked items by section. Have at home → "have enough" removes an item. Monthly mode: Sunday Today card "Fresh top-up: N items".

Tasks
- [x] Tables `shopping_list`, `shopping_item`, `shopping_have` + migration test [03 Storage]. _Schema v4._
- [x] Shopping screen, tick/regenerate behaviour, "Used in" sheet, share text [03 A, B].
- [x] Have-at-home screen [03 C].
- [x] Settings: shopping day, default period, people (1–4), freezer, home-made curd.
- [x] Top-up reminder card hook for Today (rendered in US-43). _`ShoppingTopUpCard` is already on Today: Month mode, shopping day only._

---

## P2-07 — Today redesign [04]

### US-42 Timeline and Next Up rules
**As** the user, **I want** the app to pick the one thing to do next, **so that** I don't have to read the whole day.

Tasks
- [x] `engine/day_timeline.dart`: items from the resolved day (weigh-in, session, meals with supplement chips, walks 14:00/20:30, mobility, wind-down 22:15/23:00) and their done rules [04 Timeline]. _Empty slots are "300 ml water" rows; any open row past its time counts as current; walks auto-done needs hourly steps, which aren't stored yet, so walks are ticked by swipe._
- [x] `engine/next_up.dart`: the 7 rules in order [04 Next Up]. _Session window runs to the later of 09:00 or session time + 2 h (so "Move session to now" works). Rule 7 prefers a current item (e.g. an expired snooze) over the next upcoming one._
- [x] Unit tests with a fixed clock: 06:05 → weigh-in; 06:40 with weigh-in done → session; 13:00 → lunch; Sunday 08:00 on a check-in day → check-in; active stop card always wins.
- [x] `timeline_log` table for ticks, skips (with reason) and snoozes (Decision 1); schema bump + migration test. _Schema v5. Skip reasons now feed the US-45 sick-day streak rule._

### US-43 New Today screen
**As** the user, **I want** a Today screen that changes through the day, **so that** opening the app always shows what matters now.

Phone test: header with week, phase and badges (Deload, Light day with reason, Maintenance week). Rings for protein, steps, water; marking lunch eaten moves the protein ring at once. Swipe right marks a row done; swipe left offers Skip (reason) or Snooze 30 min. Leave the app open across a minute boundary and across midnight: the card and date update. Sunday shows "Rest + 30-min yoga".

Tasks
- [x] Header + `BadgeChip`s; `RingStat` row with quick-add sheets [04 Rings, Header].
- [x] `NextUpCard`, re-evaluated on resume and every minute (`Stream.periodic` provider). _A minute-aligned timer provider (`nowProvider`) instead of `Stream.periodic`; it also rolls the date at midnight._
- [x] Timeline with done/current/upcoming groups, row → detail navigation, swipes; empty-slot water rows.
- [x] Supplement chip inside the meal row logs the supplement (integration test: creatine at breakfast). _Covered by a widget test._
- [x] Edge cases: before start / after week 52, Sunday yoga, midnight rollover, "Move session to now".
- [x] Habits row and shopping row (when due).
- [ ] Widget tests: swipe persists; rings update on meal eaten. Profile check: < 500 ms cold start with 90 days of seeded logs. _Widget tests done (`test/features/today_screen_test.dart`); the profile check needs the phone._
- [ ] User: phone test above.

---

## P2-08 — Progress and insights [06]

### US-44 Weekly summary
**As** the user, **I want** a Monday summary of last week with one focus, **so that** I know whether it's working.

Phone test: on a Monday (simulated), Today shows the summary card until dismissed; Progress keeps the list.

Tasks
- [x] `engine/weekly_summary.dart`: lines, highlight order, "one focus" rules [06 Weekly summary]; unit test against a hand-calculated fixture week. _Includes resisted cravings and the class-night sleep split. No summary is generated for a week with nothing logged._
- [x] `weekly_summary` table (id, week, json, created_at, dismissed) + migration test. _Schema v3._
- [x] Today card + Progress list. _Monday card with Details / Dismiss; Progress keeps the past summaries._

### US-45 Progress tab, charts and streaks
**As** the user, **I want** milestone bars, better charts and streaks, **so that** I can see progress in the plan's own terms.

Phone test: 4 wk / 12 wk / All switch. Milestone bars show met / close / behind. Weight chart shows the shaded target band; lift charts shade deload weeks; gaps over 7 days are not joined. Tap a point → date and value; long-press → that day's log. Streaks show current and best.

Tasks
- [x] "This week" block and milestone bars; result card when a milestone date passes (reuse the Phase 1 milestone rule) [06 Milestone progress]. _Result cards are recomputed from data, not stored._
- [x] `engine/target_band.dart`: linear from 66 kg at week 0 through the week 12/26/52 ranges; tests (62–63 at week 12, 60–61 at week 26).
- [x] Chart tabs Weight / Waist / Lifts / Run / Body; widget tests with 0, 1 and 365 points [06 Charts]. _Long-press opens that day's log (`/more/log?date=`). Run chart plots steady-run minutes: no table stores "longest continuous jog", so it is mostly empty in Phase 1._
- [x] `engine/streaks.dart`: training (weeks), protein, smoke-free, steps, logging; sick-day skip exception; tests [06 Streaks]. _The app passes no skip reasons until `timeline_log` lands in US-42._
- [x] Latest 5 PBs from `personal_best`.

---

## P2-09 — Habits [07]

### US-46 Smoking: log, cravings, money saved
**As** the user, **I want** each cigarette and craving logged with its trigger, **so that** I see my patterns and keep the quit date.

Phone test: + Log a cigarette → optional trigger chip → dots fill. Craving → 4-min breathing timer (inhale 4 s / exhale 6 s) that keeps running with the screen off → "Craving passed?". On 8 Feb 2027 (week 10) the screen switches to smoke-free mode. A slip after the quit date shows "Slips happen" with no red alarm. Money saved never drops for a day.

Tasks
- [x] `cigarette_log` and `craving_log` tables; migrate Phase 1 daily counts to entries at 12:00 (migration test: daily totals unchanged); daily count becomes a query [07 Storage]. _Schema v3. `daily_log.cigarettes` stays as a cached daily total, written only through `logCigarette` / `undoCigarette` / `setCigarettes`, so Phase 1 readers are unchanged._
- [x] `engine/smoking.dart` additions: money saved (baseline 10, price setting default ₹18, never negative per day), trigger insight, smoke-free mode switch; tests incl. the 14-day fixture.
- [x] Smoking screen and Today compact row; craving screen with quick actions; resisted cravings feed the weekly summary. _More → Smoking, `/more/smoking/craving`._
- [ ] `assets/content/quit_milestones.json`: draft from a cited public-health source, careful wording ("starts to", "begins to"). **User reviews the text before merge.** _Drafted from WHO "Tobacco: Health benefits of smoking cessation"; awaiting your review._

### US-47 Sleep, steps and water
**As** the user, **I want** quick sleep, steps and water logging with sensible targets, **so that** the habits behind the plan are easy to keep.

Phone test: weigh-in card has bedtime and wake time (defaults from last entry); hours computed. Stand reminder "Done" adds 300 steps (can be turned off). Water ring quick-adds +250 / +500 / +1 L; target rises on training days, rajma/chole/sprouts days and April–June. Wind-down notification text rotates tips.

Tasks
- [x] `daily_log` bedtime and wake_time columns + migration; sleep hours computed. _`SleepFields` on Today; the manual sleep box left `ReadinessCard` (it would overwrite computed hours)._
- [x] Sleep weekly insight (overall and class-night vs other nights) for the weekly summary. _`engine/sleep.dart` `sleepInsight`, shown on the summary's Habits line._
- [x] Notification action "Done" on the stand reminder → +300 steps; setting to disable. _Action opens the app (`showsUserInterface`) and is handled in the foreground / launch-details callback._
- [x] `engine/water_target.dart` with the four rules and tests; editable quick-add sizes. _Training day includes Saturday sport; walks, mobility and yoga don't count._
- [x] Rotating wind-down tips; optional hourly water reminders (off by default). _Water reminders 09:30–19:30._

### US-48 Home-screen widget
**As** the user, **I want** a home-screen widget, **so that** I can see Next Up and log a cigarette without opening the app.

Phone test: add small and medium widgets; they show the same Next Up as Today; logging in the app updates them; tapping opens the matching screen.

Tasks
- [x] `home_widget` + Android layouts (2 × 2, 4 × 2) [07 Widget].
- [x] Update on relevant log writes and every 30 min via `workmanager`. _Log writes: one debounced `db.tableUpdates()` listener; the database is opened with `shareAcrossIsolates` so background writes reach the app._
- [x] Deep links from widget taps; "Log cigarette" action. _`recomp://app/<route>`; the widget reads `loadTodaySnapshot`, the same source as Today._
- [ ] Integration test on Android: widget Next Up equals Today's. _Written in `integration_test/home_widget_test.dart`; not run (needs a device)._
- [ ] User: phone test above.

---

## Phase 2 done when
- Every acceptance criterion in files 01–09 is ticked or explicitly deferred to Phase 3 in `00_INDEX.md`.
- Release APK grows ≤ 10 MB over the Phase 1 baseline (US-28).
- `flutter analyze` clean, `flutter test` green, flight-mode walkthrough of guides and recipes passes on the phone.

## Decisions (7 December 2026)
1. **Timeline state:** add `timeline_log(date, item_key, state, reason, snooze_until)` in US-42, with a migration test. The sick-day streak rule in US-45 reads skip reasons from it.
2. **Chest-pain flag:** keep the Phase 1 static text on the doctor card. Next Up rule 1 fires only for supplement `stopIf`. A "pin the stop card" button is deferred to Phase 3.
3. **Library `source: null`:** handled in code as `match: none`; the data file is not edited.
4. **Quit-milestone text (US-46):** drafted from a cited source, and the user reviews it before merge.

## Open questions
- Phase 1 question still stands: mood / libido / pain notes in the §8 report.
