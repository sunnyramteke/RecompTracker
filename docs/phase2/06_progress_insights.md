# 06 — Progress and insights

## Goal

Answer "Is it working?" at a glance, in the plan's own terms: waist going down, lifts going up, weight trend in the target band, smoke-free days adding up. Phase 1 has the raw charts; Phase 2 adds summaries and context.

## Progress tab layout

```
┌──────────────────────────────────────┐
│ Progress            [4 wk|12 wk|All] │
│ THIS WEEK                            │
│ Weight 64.1 kg (−0.4) · Waist 88 (−1)│
│ Training 5/6 · Protein 6/7 days      │
│ Steps avg 8,450 · Smoke-free 3 days  │
│──────────────────────────────────────│
│ MILESTONE: Week 12 (28 Feb)          │
│ Weight 62–63   ████████░░  64.1      │
│ Waist ≤ 85     ██████░░░░  88        │
│ Pull-ups 2–4   ██░░░░░░░░  0         │
│ Push-ups 20    █████░░░░░  11        │
│──────────────────────────────────────│
│ [Weight] [Waist] [Lifts] [Run] [Body]│  chart tabs
│  chart                               │
│──────────────────────────────────────│
│ PERSONAL BESTS (latest 5)            │
│ STREAKS                              │
└──────────────────────────────────────┘
```

## Weekly summary card

Generated every Monday for the plan week that just ended. Shown on Today on Monday until dismissed, and kept in a list under Progress.

| Line | Rule |
| --- | --- |
| Weight | 7-day average vs previous 7-day average, with change |
| Waist | Latest measurement vs previous (only if measured in the last 14 days) |
| Training | Sessions done / scheduled (deload sessions count) |
| Protein | Days with protein hit / 7 |
| Steps | Average vs target |
| Habits | Cigarettes per day average, smoke-free days, average sleep |
| Highlight | The single best thing this week, picked in order: PB → milestone met → longest streak → biggest waist drop |
| One focus for next week | The first matching item: protein < 5 days → "Hit protein on 6 days"; training < 80% → "Get all sessions in"; steps < 90% of target → "Add the post-lunch walk"; sleep < 6.5 h → "In bed by 23:15 on class nights"; else "Keep going" |

## Charts (fl_chart)

| Tab | Content |
| --- | --- |
| Weight | Daily dots, 7-day average line, the target band for the phase (shaded), milestone markers |
| Waist | Measurement points with a straight line between, and the milestone targets as dashed lines |
| Lifts | Estimated 1RM per main lift (squat or goblet squat, deadlift, bench, overhead press, pull-ups as max reps); PBs as filled dots |
| Run | Phase 1: longest continuous jog (min). Phase 2+: 5 km time (lower is better, inverted axis) |
| Body | Shoulder-to-waist ratio (from measurements, if shoulder is logged), and the photo-analysis body-fat range as a band from `PHOTO_SUMMARY` entries |

Rules:

- **Target band for weight:** from the milestones, interpolate linearly from the start weight (66 kg, week 0) to the week 12, 26 and 52 ranges.
- **Gaps:** no interpolation across gaps > 7 days; show the gap.
- **Deload weeks:** shaded light grey on the lift charts so dips there don't alarm.
- Tapping a point shows the date and value; long-press opens that day's log.

## Milestone progress

For the next `milestones` entry: a bar per field with the current value, the target, and whether it's met, close (within 10%) or behind (Phase 1 rule). When a milestone date passes, show a result card: met / not met per field, and keep it in history.

## Streaks

| Streak | Counts a day when |
| --- | --- |
| Training | Every scheduled session in the plan week was done (counts weeks, not days) |
| Protein | Protein hit |
| Smoke-free | 0 cigarettes logged and the day is complete |
| Steps | Steps ≥ target |
| Logging | Weight logged |

- Show the current and best streak for each.
- One missed day doesn't reset the training streak if it was a logged skip with the reason "sick" (the "life happens" rule).
- No push notifications about breaking streaks. They create guilt, not habits.

## Data needed

Everything comes from Phase 1 tables plus `personal_best` (05) and `weekly_summary` (id, week, json, created_at, dismissed).

## Acceptance criteria

- [ ] The weekly summary for a fixture week matches hand-calculated values (unit test).
- [ ] The weight target band hits 62–63 kg at week 12 and 60–61 kg at week 26 (unit test on the interpolation).
- [ ] The chart handles 0, 1 and 365 data points without errors (widget tests).
- [ ] Deload weeks are shaded on the lift charts.
- [ ] Streak rules, including the sick-day exception, pass unit tests.
