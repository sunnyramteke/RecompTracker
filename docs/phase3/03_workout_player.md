# 03 — Workout player (Phase 3)

Replaces the screen layouts of Phase 2 `05_workout_player.md`. The Phase 2 **flow**, **progression suggestion**, **timers**, **plate calculator**, **personal-best rules**, **interruption and recovery** and **settings** stay as specified there. Visual reference: `prototypes/player.html` (session `P0_LIGHT`).

## Goal

Logging a set takes one tap when the suggestion is right and about three when it isn't, with controls big enough for sweaty hands. The screen always shows what to do now, how to do it, and how long to rest.

## User stories

- As the user, I see the session, its length and my readiness before I start, and start with one tap.
- As the user, on each exercise I see the prescription, last time and the suggested weight, and log the set as suggested with one tap on "Log set".
- As the user, I change the weight with large − / + buttons (long-press to move fast) and optionally tap an RPE.
- As the user, after logging, a rest timer runs at the bottom without covering the next set, and I can add or remove 15 s or skip.
- As the user, timed holds (side plank) count down for me, per side, and log themselves.
- As the user, if a stop card is triggered mid-session, logging pauses, I'm told to stop and call my doctor, and I can end the session with my sets saved.
- As the user, the summary shows time, sets, volume, personal bests and what to expect next time.

## Data

No new tables. Uses the Phase 2 session tables, `personal_best`, the summary note and energy rating, and 02's `stop_card_dismissal`.

One column is added to the session table (if Phase 2 doesn't already have it):

| Column | Type | Values |
| --- | --- | --- |
| `end_reason` | TEXT | `completed` \| `ended_early` \| `stopped` (stop card) \| `auto_closed` (> 4 h, Phase 2 rule) |

Inputs from `plan.json` per exercise (unchanged): `id`, `name`, `sets`, `repMin`, `repMax`, `unit` (`reps` \| `sec`), `perSide`, `rpe` (string or null), `restSec`, `cue`, `substitutes`. Equipment type (dumbbell / barbell / machine / bodyweight) comes from the exercise library (Phase 2 01). Example for the active set state held in memory:

```json
{ "exerciseId": "goblet_squat", "setIndex": 1, "weightKg": 12.5, "reps": 10, "rpe": null, "suggested": true }
```

## Screens

```
Pre-session                         Exercise screen
┌──────────────────────────────┐    ┌──────────────────────────────┐
│ ✕  Light full body           │    │ ✕  Light full body   ▬○○○○○○ │  top bar (glass once scrolled)
│    Before you start          │    │    12:04 · 3 of 14 sets      │
│ Light full body              │    │ ┌──────────────────────────┐ │
│ [Week 1 · Settle in]         │    │ │[photo] 1 / 7             │ │
│ About 43 min · 7 ex · 14 sets│    │ │        Goblet squat    ⓘ │ │
│ ┌──────────────────────────┐ │    │ │ 2 × 10 · RPE 5–6 · 75 s  │ │
│ │✓ Readiness logged        │ │    │ │ Last time: 10 kg × 10, 10│ │
│ │  Sleep 7.2 h · HR 64     │ │    │ │ ▲ Suggested 12.5 kg      │ │
│ └──────────────────────────┘ │    │ └──────────────────────────┘ │
│ EXERCISES · SWIPE LEFT TO    │    │ │Set 1  12.5 kg × 10 · RPE 6  [PB]│
│ SUBSTITUTE                   │    │ ┌──────────────────────────┐ │
│ [img] Goblet squat           │    │ │Set 2 of 2   Last: 10 × 10│ │
│       2 × 10 · RPE 5–6 · 75 s│    │ │ [−]     12.5      [+]    │ │
│ [img] Dumbbell bench press   │    │ │           kg             │ │
│ …                            │    │ │ [−]      10       [+]    │ │
│ [        Start session     ] │    │ │          reps            │ │
└──────────────────────────────┘    │ │ RPE [6][7][8][9][10]     │ │
                                    │ │ [ ✓ Log set            ] │ │
Hold timer (unit: sec)              │ └──────────────────────────┘ │
┌──────────────────────────────┐    │ ┌──────────────────────────┐ │
│ Set 1 of 2 · each side       │    │ │💡 CUE Elbows inside knees│ │
│     Hold · left side         │    │ └──────────────────────────┘ │
│          0:16                │    │ [ + Add set ]  Swap exercise │
│ [  Stop  ]   [ ✓ Done ]      │    │  ‹ Previous        Next ›    │
└──────────────────────────────┘    │▬▬▬▬▬▬▬▬▬░░░░░░░░░░░░░░░░░░░░│  RestTimerBar (glass)
                                    │⏱ 1:12 Rest · next Set 2 [−15][+15] Skip│
Summary                             └──────────────────────────────┘
┌──────────────────────────────┐
│ Session done                 │    Stop state (exercise screen)
│ Nice work                    │    ┌──────────────────────────────┐
│ [Time 48 min][Sets 14/14][Volume 2,350 kg] │ │⛔ Stop and call your doctor  │
│ PERSONAL BESTS               │    │You reported chest pain…      │
│ [PB] Goblet squat 12.5 × 10  │    │[Call doctor][I've spoken…]   │
│ NEXT TIME                    │    └──────────────────────────────┘
│ Goblet squat        ▲ 15 kg  │    [ End session and save 3 sets ]
│ …                            │    Set 1  Paused
│ HOW DID IT FEEL? (OPTIONAL)  │
│ [                          ] │
│ ENERGY [1][2][3][✓4][5]      │
│ [            Done          ] │
└──────────────────────────────┘
```

## Rules

### General

- Full screen: no `PillNavBar`. Screen padding 16; content bottom padding = rest bar height (≈ 64 dp) + 56 dp so the active card is never covered.
- Keep the screen awake during the session (`wakelock_plus`, Phase 2).
- Top app bar (glass once scrolled): close button (✕, 48 dp) · title (session name, `bodyMedium` 500) over a status line (`labelSmall` `muted`, tabular): "Before you start" on pre-session; "Warm-up · m:ss" / "Cooldown · m:ss"; "m:ss · N of M sets" on exercise screens · on exercise screens a progress dots row (6 dp dots, gap 4; done exercises `success`, current a 16 dp `brand` bar, others `hairline`).
- Close (✕) after the session has started → dialog "Leave session? Your sets are saved and you can resume." with "Resume later" (closes the player, Phase 2 resume rule applies) and "Keep training". Before start → closes without a dialog.

### Pre-session

- Title (`headlineSmall`), badges (Week · phase, Deload, Light day — 01 §Badges), then "About N min · E exercises · S sets" (`muted`, tabular). N uses the Phase 2 formula: Σ sets × (45 s + rest) + 10 min warm-up + 6 min cooldown, rounded to minutes.
- Readiness card: if logged today, a `surface` card with a success tick, "Readiness logged" and "Sleep X h · waking HR Y · normal day" (or "light day: <reason>"). If not logged, the card contains the two Phase 2 fields (sleep hours, waking HR) and a "Save" secondary button; the light-day switch (SPEC §5.5) applies on save. When the heart-rate setting is off (beta-blocker switch), the HR field and text are omitted.
- Exercise list: one `surface` card, rows 56 dp min: 44 dp thumbnail (start photo, radius 10; placeholder icon on `surface2` if missing) · name (`bodyMedium` 500) over "S × R[ s][ each side][ · RPE x] · rest s" (`muted`). Swipe left on a row → substitute picker (Phase 2).
- Primary 56 dp full-width "Start session" → starts the session clock and opens the warm-up.

### Warm-up and cooldown

- Title, "About 10 min" / "5–8 min" · "N of M done".
- Checklist card: rows 56 dp, leading 48 dp state button (done tick / upcoming ring, as 01 timeline icons), item text `bodyMedium`; done rows' text at 62%.
- Primary 56 dp: "Start exercises" (warm-up) / "Finish session" (cooldown).
- Text button "Skip warm-up" / "Skip cooldown": first tap changes the label to "Tap again to skip warm-up"; second tap skips. Label resets after 4 s.
- Items come from `plan.json.warmup` and the plan's cooldown list.

### Exercise screen

- Horizontal pager, one exercise per page (Phase 2). Also "‹ Previous" / "Next ›" text buttons at the bottom (last page: "Cooldown ›").
- Header card (`surface`, radius 16, padding 14): 72 dp start/end photo (`ImageFlip`, Phase 2 01) · "i / N" (`labelSmall` `muted`) · name (`titleLarge`) + ⓘ button (opens the guide, returns to the same set) · prescription line (`bodyMedium`, tabular) · "Last time: 10 kg × 10, 10" (`muted`, 13) · suggestion line when the progression engine raised the weight: "▲ Suggested 12.5 kg · all sets hit 10" in `success` 12/500.
- Set list (gap 10): done sets → `SetRowSlim` (PB badge on PB sets); current set → `ActiveSetCard`; later sets → pending `SetRowSlim`.
- `ActiveSetCard` per 01: pre-filled with the suggested weight and the top of the rep range; for AMRAP (`repMax == null`) reps start at last session's reps + 1 and the header shows the cue; weight row omitted for bodyweight exercises; RPE row hidden when `rpe` is null.
- "Log set" → saves the set (blank RPE = 8 for the engine, Phase 2), haptic `mediumImpact`, PB check (Phase 2 rule; on PB: badge on the row, `heavyImpact`, 2.5 s snackbar "Personal best · ‹exercise› ‹w› kg × ‹r›"), then starts the rest timer with `restSec` and makes the next set active.
- After the last set of an exercise: a 1-line "‹Exercise› done" card appears, and after 600 ms the pager moves to the next exercise (cancel by swiping back); the rest timer keeps running with "Next: ‹exercise›". After the last exercise → cooldown.
- Cue card (`surface`, radius 16): bulb icon (`brand`), "CUE" label, cue text `bodyLarge`. Rotates through the library cues each set (Phase 2).
- Row: "+ Add set" (secondary) · "Swap exercise" (text → substitutes from `plan.json`; if none, snackbar "No substitutes listed for this exercise").

### Hold timer (`unit: "sec"`)

- Replaces the steppers and RPE in the `ActiveSetCard` (01). States: idle ("Target 20 s each side", value = target, "Start hold") → countdown 3-2-1 ("Get ready", `selectionClick` each second) → holding ("Hold · left side", m:ss counting down) → for `perSide`: "Switch sides" haptic + snackbar, 3-2-1 again, "Hold · right side" → auto-log at 0 with the target seconds.
- "✓ Done" during a hold logs the seconds actually held (target − remaining, min 1). "Stop" cancels without logging.
- Timer state survives screen-off (Phase 2 timer state machine).

### Rest timer

`RestTimerBar` per 01, behaviour per Phase 2 05 §4 (light haptic at 10 s; end pattern + notification if backgrounded). Starting a hold or logging a set while resting cancels the remaining rest.

### Stop card in the player

- If a stop card becomes active during the session (the existing chest-pain flag or a supplement `stopIf`), the exercise screen shows `StopCard` at the top, the active set becomes a slim "Paused" row, logging is disabled, the rest timer stops, and a secondary full-width button reads "End session and save N sets".
- "End session…" → summary with `end_reason = stopped`. "I've spoken to them" hides the card for today (02 dismissal) but logging stays disabled for the rest of this session; the user ends the session from the same button.
- The stop card never offers "continue training".

### Summary

- Top bar without close; title "Session done", session name under it.
- Heading "Nice work" (`headlineSmall`). Three stat cards (`surface`, radius 16): Time (minutes), Sets (done/planned), Volume (Σ kg × reps of weighted sets, Indian digit grouping, e.g. "2,350 kg").
- "PERSONAL BESTS" list (only if any): PB badge + "‹exercise› · ‹w› kg × ‹r›".
- "NEXT TIME" list: each weighted exercise with the engine's next suggestion; raised weights show "▲ 15 kg" in `success` 500.
- "HOW DID IT FEEL? (OPTIONAL)" text area (radius 12, `hairline` border, max 500 chars). "ENERGY" 1–5 `SelectChip`s (48 dp tall, equal width), optional.
- Primary 56 dp "Done" → saves note, energy and `end_reason`, returns to Today with the session item done.

### Not designed in Phase 3 (keep Phase 2 behaviour, restyle with 01 tokens)

- `P1_UPPER_CIRCUIT` round layout: build as a `TimelineCard`-style checklist of exercises with the rest bar between rounds.
- Plate calculator sheet: solid bottom sheet, values in Manrope.
- Run-walk interval sessions: unchanged from Phase 1/2 until a Phase 3 spec covers them.

## Out of scope

- Video, music control, heart-rate zones (heart rate stays off when the beta-blocker switch is on).
- Editing a logged set from the exercise screen (Phase 2 behaviour: tap a done set → edit sheet, restyled only).
- Social sharing of the summary.

## Acceptance criteria

- [ ] With suggested values correct, logging a full 2-set exercise takes 2 taps (widget test counts taps); changing the weight by one step and logging takes 2 taps per set.
- [ ] Steppers are stacked, buttons are 56 × 56 dp, values use Manrope 45 with tabular figures; at 390 dp width nothing is clipped (golden test, light and dark).
- [ ] Dumbbell weight steps follow the Settings dumbbell list; machine and barbell step 2.5 kg; long-press repeats (widget test with fake async).
- [ ] RPE chips are hidden for exercises with `rpe: null` (dead bug, side plank in `P0_LIGHT`).
- [ ] Logging a set shows the rest bar with `restSec`, −15 / +15 / Skip work, and the active card is never covered (widget test checks the card's bottom is above the bar's top).
- [ ] After the last set, the pager advances after 600 ms and the rest bar shows "Next: ‹exercise›" (widget test).
- [ ] Side plank (20 s, per side) runs 3-2-1, left hold, switch, 3-2-1, right hold, then logs 20 s (timer state machine unit test with a fake clock).
- [ ] "Skip warm-up" needs two taps within 4 s (widget test).
- [ ] An active stop card pauses logging, hides "Log set", stops the rest timer, and "End session and save N sets" saves with `end_reason = stopped` (widget test).
- [ ] The summary volume equals Σ kg × reps over weighted sets; PB rows match `personal_best` rows written this session (test with fixture history).
- [ ] Closing mid-session shows the leave dialog; "Resume later" keeps all logged sets and the Phase 2 resume prompt appears on reopen (integration test).
- [ ] With the heart-rate setting off, the pre-session readiness shows no HR field or text.
- [ ] At 130% text scale, the exercise screen and summary have no overflow (widget tests).
