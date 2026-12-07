# 05 — Workout player redesign

## Goal

Logging a set takes one tap when the suggested numbers are right and three taps when they're not. The player shows what to do, how to do it, and when to start the next set, without the user hunting for anything.

## Current state (Phase 1)

The player lists exercises with fields for each set, a rest timer and a substitute picker. It works, but it is a form, not a guide.

## Flow

```
Pre-session ─► Warm-up ─► Exercise 1 ─► … ─► Exercise N ─► Cooldown ─► Summary
   (readiness)   (checklist)  (set by set, rest timer)            (checklist)   (PBs, volume, next time)
```

### 1. Pre-session sheet

- Session name, estimated time (sum of sets × (45 s + rest) + 10 min warm-up + 6 min cooldown), and a deload or light-day badge.
- The readiness check (sleep hours, waking heart rate) if not already logged today. A light day switches the session (SPEC §5.5) and shows why.
- An exercise list with thumbnails. Swipe left on one to pick a substitute.
- Button: **Start session**.

### 2. Warm-up

The checklist from `plan.json.warmup`. Each item can be ticked. "Skip warm-up" needs a second tap (it's discouraged, not blocked).

### 3. Exercise screen (one exercise at a time, horizontal pager)

```
┌──────────────────────────────────────┐
│ 2 / 7   Dumbbell bench press      ⓘ  │  tap name or ⓘ → guide (01)
│ [thumb]  3 × 8–10 · RPE 7–8 · 90 s   │
│ Last time: 14 kg × 10, 10, 9          │
│ ▲ Suggested: 16 kg (all sets hit 10)  │  progression engine
│──────────────────────────────────────│
│ Set 1   16 kg   ×  8–10   RPE ●●●○  ✓ │  SetRow, done
│ Set 2  [ − 16 + ] [ − 10 + ] 7 8 9  ◯ │  SetRow, active (large)
│ Set 3   16 kg   ×  —                  │  SetRow, pending
│──────────────────────────────────────│
│ Cue: Shoulder blades pinched and down │  rotates through cues each set
│ [ + Add set ]        [ Swap exercise ] │
└──────────────────────────────────────┘
│ ⏱ 1:12  Rest · next: Set 3      +15 s │  RestTimerBar (sticky)
```

- The active set is pre-filled with the suggested weight and the top of the rep range. One tap on ✓ logs it as is.
- **RPE chips** (6, 7, 8, 9, 10) are optional. If left blank, the progression engine counts the set as RPE 8.
- Ticking a set starts the rest timer with the exercise's `restSec`, then advances the active row.
- After the last set, the pager slides to the next exercise automatically (600 ms delay; can be cancelled by swiping back).
- **Time-based sets** (`unit: "sec"`): the reps stepper becomes a hold timer with Start, a 3-2-1 countdown, and an auto-stop at the target.
- **Per-side** (`perSide: true`): shows "each side". The timer runs twice with a "Switch sides" haptic between.
- **AMRAP** (`repMax == null`): the reps stepper starts at last session's reps + 1. Show the cue, e.g. "Max minus 2".
- **P1_UPPER_CIRCUIT:** a round-based layout. Exercises are shown as a list, ticked in order; the rest timer runs between rounds.

### 4. Rest timer

- Sticky bar at the bottom, never covering the active set.
- Controls: +15 s, −15 s, Skip.
- At 10 s left: a light haptic. At 0: the "Rest timer ends" pattern (08), plus a local notification if the app is in the background.
- Keep the screen on during a session (`wakelock_plus`). Release it on summary or exit.

### 5. Plate calculator (barbell lifts only)

Tap the weight on a barbell exercise to see the plates per side, given the bar weight (Settings, default 20 kg) and the user's available plates (Settings, default 1.25, 2.5, 5, 10, 15, 20 kg).

```
60 kg  →  bar 20 + each side: 20
62.5 kg →  bar 20 + each side: 20, 1.25
```

If the weight can't be made exactly, show the nearest weight that can and offer to use it.

### 6. Summary

- Duration, sets done / planned, total volume (kg × reps), and personal bests (heaviest weight at a given rep count, or best estimated 1RM).
- "Next time" list: what the progression engine will suggest for each exercise.
- One optional note field ("How did it feel?") and a 1–5 energy rating.
- Button: **Done**. Returns to Today with the session card ticked.

## Personal bests

- A set is a PB if its estimated 1RM (Epley, ≤ 10 reps) beats every earlier set of that exercise, or if it's the most reps ever at that weight.
- When a PB is logged: a success-colour badge on the set, one `heavyImpact` haptic, and a line in the summary. No full-screen animation.
- PBs are stored (`personal_best` table: exercise_id, date, kind, value) for Progress (06).

## Interruption and recovery

- The session state is saved after every set. If the app is killed, reopening it offers "Resume session (started 06:34)?"
- Sessions left unfinished for more than 4 hours are closed automatically with the sets logged so far.

## New settings

Bar weight · available plates · dumbbell sizes (already in Phase 1) · auto-advance on/off · rest-end sound on/off · keep screen on (default on).

## Acceptance criteria

- [ ] With suggested values correct, logging a full 3-set exercise takes 3 taps (widget test counts taps).
- [ ] The rest timer survives the app going to the background and fires a notification at 0.
- [ ] Killing the app mid-session and reopening it offers to resume with all logged sets intact.
- [ ] Time-based and per-side sets run their timers correctly (unit tests on the timer state machine).
- [ ] The plate calculator gives the correct plates for 20–150 kg in 2.5 kg steps with default plates (unit test), and the nearest possible weight otherwise.
- [ ] A PB badge appears on the qualifying set and the PB is saved (test with fixture history).
- [ ] The guide (01) opens from the player and returns to the same set.
