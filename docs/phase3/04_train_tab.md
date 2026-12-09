# 04 — Train tab (Phase 3)

Restyles and lays out the Train tab named in Phase 2 `08` §Navigation ("this week's sessions, the exercise library, run log"). Exercise guide content and library rules stay as Phase 2 `01`. Visual reference: `prototypes/tabs.html` → Train.

## Goal

Show the whole training week at a glance, make today's session one tap from Start, and keep the exercise library, run log and plan one tap away.

## User stories

- As the user, I open Train and see which days this week are done, which is today, and how many sessions are left.
- As the user, I tap Friday to see what's planned and preview its exercises.
- As the user, after training, today's card shows "Done 06:34 · 52 min · 14 of 14 sets" and a link to the summary.
- As the user, I search the library for "pull" and find every pulling exercise, whatever filter is on.

## Data

No new tables. Reads:

| Input | From |
| --- | --- |
| Day items for Mon–Sun of the current plan week | `schedule[phase][weekday]` tokens (SPEC §4.3, §5.2), resolved per date |
| Done state per day | Session table (strength finished), activity / walk / run logs, checklist logs (yoga, mobility) |
| Session log line | Session table: `started_at`, duration, sets done / planned, `end_reason` (03) |
| Badges | Deload, Light day (SPEC §5.5), Maintenance week |

Day summary model (derived in the engine, unit-tested):

```json
{ "date": "2026-12-11", "weekday": "Fri", "tokens": ["P0_LIGHT"], "title": "Light full body",
  "subtitle": "7 exercises · about 43 min", "kind": "strength", "isRest": false, "isToday": false,
  "status": "upcoming", "badges": [] }
```

`status` ∈ `done` | `partial` | `upcoming` | `missed` | `rest`. A day is `done` when its main token is done (strength session finished; WALK30 / run / sport logged; REST+YOGA → yoga checklist done counts, but rest days show `rest` regardless). `partial` = some but not all tokens done (e.g. walk done, mobility not). `missed` = a past day not done.

Titles per token: strength key → workout `name`; `WALK30+MOBILITY` → "Walk 30 min + mobility"; `RUNWALK…` → "Run-walk + core"; `SPORT_EASY` → "Football, badminton or swim"; `REST+YOGA` → "Rest + 30-min yoga"; others per SPEC §4.3 screen names.

## Screens

```
┌──────────────────────────────────────┐
│ Train                 Week 1 · Settle in │  top app bar (glass when scrolled)
│ ┌──────────────────────────────────┐ │
│ │ Mon Tue [Wed] Thu Fri Sat Sun    │ │  WeekStrip
│ │  ✓   ✓   (✓)   ○   ○   ○   –     │ │
│ │  7   8    9   10  11  12  13     │ │
│ │ ▬▬▬▬▬▬▬▬░░░░░░░░    3 of 6 sessions│ │
│ └──────────────────────────────────┘ │
│ ┌──────────────────────────────────┐ │
│ │■ TODAY · 06:30                   │ │  SessionCard (selected day)
│ │Light full body                   │ │
│ │Done 06:34 · 52 min · 14 of 14 sets│ │
│ │[ View summary ]     Exercises    │ │
│ └──────────────────────────────────┘ │
│ THIS WEEK                            │
│ ✓ Mon ■ Light full body              │  day rows
│ ✓ Tue ■ Walk 30 min + mobility       │
│ ✓ Wed ■ Light full body        today │
│ ○ Thu ■ Walk 30 min + mobility       │
│ ○ Fri ■ Light full body              │
│ ○ Sat ■ Football, badminton or swim  │
│   Sun ■ Rest + 30-min yoga           │
│ [Exercises] [Run log] [Plan]         │  link tiles
│  ╭────────────────────────────────╮  │
│  │ Today [▣Train] Food Prog More  │  │
└──────────────────────────────────────┘

Exercises (pushed screen, nav bar stays; not drawn here)
┌──────────────────────────────────────┐
│ ←  Exercises                         │
│ [ Search exercises              ]    │
│ [✓ This week] [In this phase] [All] [Muscle ▾] [Equipment ▾] │
│ ┌────────┐ ┌────────┐                │  2-column grid
│ │ photo  │ │ photo  │                │
│ │Goblet squat│DB bench press│        │
│ │Quads · Glutes│Chest · Triceps│     │
│ └────────┘ └────────┘                │
└──────────────────────────────────────┘
```

## Rules

### Week strip

- One `surface` card (radius 16, padding 10 × 6) with 7 equal day buttons (Mon–Sun of the current plan week).
- Each day: weekday short name (`labelSmall`/12, `muted`), a 30 dp status dot, date number (tabular).
  - `done`: `success` fill, `onSuccess` tick. `partial`: `success` ring 2 dp with a half fill. `upcoming`: 1.5 dp `muted` ring. `missed`: 1.5 dp dashed `muted` ring. `rest`: an en dash in `muted`.
  - Today: weekday and date in `ink` weight 500, plus a 2 dp `brand` outline 2 dp outside the dot.
  - Selected day: `surface2` background, radius 12. Default selection = today.
- Under the days: 6 dp progress bar (track `surface2`, fill `brand`) + "N of M sessions" (`labelSmall`, `muted`), counting non-rest days with status `done`.
- Tap a day → selects it (updates the session card); 150 ms background fade. Semantics: "Fri 11 Dec, Light full body, upcoming".

### Session card (selected day)

- `surface`, radius 16, padding 14. Top line (`labelSmall` caps, `muted`): `CategorySwatch` (training; habits for rest days) + "TODAY · 06:30" or "FRI 11 DEC · 06:30" (session time from Settings; "ALL DAY" for rest).
- Title `titleLarge`; subtitle (`bodyMedium`, `muted`): the log line when done, otherwise "N exercises · about M min" (Phase 2 05 estimate) or the token's description.
- Badges (Deload, Light day, Maintenance week) under the title when they apply (01 §Badges).
- Buttons (row, gap 8, 48 dp):

| Day state | Left | Right |
| --- | --- | --- |
| Today, not done, strength | secondary "Preview" → pre-session sheet (03) | primary "Start" → player |
| Today, not done, walk / run / sport | secondary "Details" | primary "Start" → timer / run card / activity log (Phase 1) |
| Done | secondary "View summary" → session summary (03) or activity log | text "Exercises" → read-only exercise list |
| Future | secondary "Preview" | — (no Start; "Move session to now" stays on Today, 02) |
| Missed (past, not done) | secondary "Log it now" → manual log (Phase 1) | — |
| Rest | primary "Open yoga checklist" | — |

### This week list

- `surface` card of 7 rows (min height 52): state icon (01 timeline icons; rest days none) · weekday (`muted`, 34 dp column) · `CategorySwatch` · title · "today" meta in `brand` 500 for today.
- Tap a row = tap that day in the strip (selects it and scrolls the session card into view).

### Link tiles

Three equal tiles (`surface`, radius 16, min height 72, padding 12 × 10): icon in `brand` (24 dp) + label (`labelLarge` 500) + caption (`labelSmall`, `muted`):

| Tile | Caption | Opens |
| --- | --- | --- |
| Exercises | "45 in library" (count from `exercise_library.json`) | Library screen |
| Run log | "From week 3" before the first run token in the plan; afterwards "Last: ‹date› · ‹time›" | Phase 1 run log, restyled |
| Plan | "52 weeks" | Plan browser (Phase 1), restyled |

### Exercise library (pushed screen)

- Pushed route with a back button; the `PillNavBar` stays visible (00_INDEX §Navigation model; same for every tab's sub-screens) and the list gets the pill's bottom padding.
- Search field (48 dp, radius 12, `hairline` border). **Search ignores the filter chips**: with a non-empty query it matches names across the whole library (case-insensitive, substring). Empty query → filter applies.
- Filter chips (`SelectChip`, single-select, horizontal scroll): "This week" (default; exercises in this plan week's sessions), "In this phase", "All", plus "Muscle ▾" and "Equipment ▾" opening multi-select sheets.
- Grid: 2 columns, gap 8. Card: `surface`, radius 16; 88 dp tall start photo (`cacheWidth` set, Phase 2 09) or placeholder icon on `surface2`; name (`labelLarge` 500, 2 lines max) and primary muscles (`labelSmall`, `muted`).
- Sort: today's session first, then this phase, then A–Z (Phase 2 01).
- Tap → exercise guide (Phase 2 01), restyled with 01 tokens.

### Run log and plan browser

Not redesigned in Phase 3: keep the Phase 1 screens and apply 01 tokens (cards radius 16, Manrope titles, tabular numbers, solid badges).

## Out of scope

- Browsing other weeks from the strip (use the plan browser).
- Rescheduling sessions by drag.
- Run-log redesign, GPS tracking.

## Acceptance criteria

- [x] For week 1 (Phase 0) the strip shows Mon P0_LIGHT, Tue walk + mobility, Wed P0_LIGHT, Thu walk + mobility, Fri P0_LIGHT, Sat sport, Sun rest (unit test on the day-summary builder with a fixed clock).
- [x] Day status rules: done / partial / upcoming / missed / rest computed correctly from fixture logs, including a past undone day → missed (unit tests).
- [x] "N of M sessions" excludes rest days (unit test).
- [x] The session card shows the correct buttons for each state in the table (widget tests: today-not-done, done, future, missed, rest).
- [x] Deload and light-day badges appear on the card in deload week 8 and on a light day (widget test).
- [x] Library search "pull" returns lat pulldown, pull-up, pull-up negative, pull-through and face pull even with "This week" selected (widget test).
- [x] The nav bar stays visible on the library and guide screens; switching to another tab and back shows the Train root, not the library (widget test).
- [x] Light and dark goldens for Train home and the library; no overflow at 130% text scale.
