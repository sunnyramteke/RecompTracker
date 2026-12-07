# 01 — Exercise guide

## Goal

Every exercise in the plan has a guide that shows how to do it, so names like "Pallof press" or "Copenhagen side plank" are never a guess. The guide works offline and is one tap away from the workout player.

## User stories

- Mid-workout, I tap the exercise name and see the start and end position, plus 3 cues, in under 2 seconds.
- Before a new phase, I browse the library to learn the new exercises.
- If my gym lacks equipment, I see the substitutes and open their guides too.

## Data: `assets/content/exercise_library.json`

```json
{
  "version": 1,
  "source": "https://github.com/yuhonas/free-exercise-db",
  "exercises": {
    "face_pull": {
      "id": "face_pull",
      "source": { "dataset": "free-exercise-db", "id": "Face_Pull", "match": "exact", "license": "Unlicense (public domain)" },
      "images": ["assets/exercises/Face_Pull/0.jpg", "assets/exercises/Face_Pull/1.jpg"],
      "primaryMuscles": ["shoulders"],
      "secondaryMuscles": ["middle back"],
      "level": "intermediate",
      "instructions": ["…steps from the dataset…"],
      "cues": ["Rope at forehead height", "Pull to forehead, thumbs back", "Pause and squeeze rear shoulders"],
      "mistakes": ["Pulling to chest", "Leaning back"]
    }
  }
}
```

- Keys are the plan's exercise ids (the same ids as `plan.json` workouts). The library holds 45 entries: all 38 plan exercises, `landmine_press` (a substitute), and 6 Phase 3 extras (`plank`, `box_jump`, `broad_jump`, `explosive_pushup`, `cable_crunch`, `dip`).
- `source.match`:
  - `exact`: the photos show this exercise.
  - `close`: the photos show a close variant. Show the caption "Photo shows a close variation", e.g. a kettlebell for the goblet squat or a barbell for the Bulgarian split squat.
  - `none`: no photo (`copenhagen`, `landmine_press`). Use the placeholder.
- `cues` and `mistakes` are written for this plan and take priority over `instructions`.
- `instructions` come from the dataset. Show them under a "Full instructions" expander.

## Screens

### A. Exercise guide (full screen or tall bottom sheet)

```
┌──────────────────────────────────────┐
│ ←  Face pull                      ⋮  │
│ ┌──────────────────────────────────┐ │
│ │   [ photo: start ⇄ end ]        │ │  ImageFlip, 16:10
│ │   ● ○   "Start"                   │ │
│ └──────────────────────────────────┘ │
│ Shoulders · Middle back   Intermediate│  muscle chips + level
│                                      │
│ DO                                   │
│ 1  Rope at forehead height           │
│ 2  Pull to forehead, thumbs back     │
│ 3  Pause and squeeze rear shoulders  │
│                                      │
│ AVOID                                │
│ ✕  Pulling to chest                  │
│ ✕  Leaning back                      │
│                                      │
│ ▸ Full instructions                  │
│ ▸ Substitutes:  Cable row  ›         │
│ ▸ Your history: last 80 kg … (from DB)│
└──────────────────────────────────────┘
```

- **ImageFlip:** cross-fades between `0.jpg` (start) and `1.jpg` (end) every 1.2 s with a 300 ms fade, pausing at each pose. Tap to pause or play; swipe to step through. The caption changes "Start" / "Finish". With `disableAnimations` on, show the two images side by side.
- **Your history:** the last 3 sessions' top sets and the best estimated 1RM, from the Phase 1 database.
- **Substitutes:** from the plan exercise's `substitutes`. Tapping one opens that guide.

### B. Library (Train tab → Exercises)

- Search box and filter chips: muscle group, equipment, "In this phase".
- A grid of cards: thumbnail (`0.jpg`, decoded at small size), name, primary muscle.
- Sort: exercises in today's workout first, then this phase, then A–Z.

### C. Entry points

| From | Action |
| --- | --- |
| Workout player, exercise header | Tap the name or the ⓘ icon → guide as a bottom sheet (player state kept) |
| Workout player, first time an exercise appears | An inline "New exercise — see how" banner above the first set. It doesn't show again after the guide has been opened once (store `guide_seen` per exercise). |
| Plan browser | Tap any exercise |
| Today → "Next up" card | "Preview workout" lists the exercises with thumbnails |

## Rules

- Guide content comes only from `exercise_library.json`. Sets, reps and RPE come from the plan.
- A plan exercise with no library entry shows the plan's own `cue` plus the `EmptyState` placeholder, and logs a content warning. It never crashes.
- Muscle names are shown in title case. Keep a small map for display: "middle back" → "Mid back", "lats" → "Lats".

## Out of scope

Video, audio coaching, rep counting with the camera, and user-uploaded photos.

## Acceptance criteria

- [ ] All 38 plan exercises and their substitutes open a guide with cues and mistakes (test iterates over `plan.json`).
- [ ] The guide opens from the player in ≤ 300 ms on a mid-range phone, with images precached.
- [ ] The `close` caption shows for the 10 exercises with close-match photos; the placeholder shows for the 2 with none.
- [ ] The first-time banner shows once per exercise and is gone after the guide is opened.
- [ ] Library search finds "pull" → pull-up, pull-up negative, pulldown, pull-through, face pull.
- [ ] Works in flight mode.
