# 06 — Progress tab (Phase 3)

Replaces the Progress tab layout of Phase 2 `06`. The weekly summary rules, chart content, target band, gap rule, milestone status rule, streak rules and the `weekly_summary` table stay as Phase 2 `06`. Visual reference: `prototypes/tabs.html` → Progress.

## Goal

Answer "Is it working?" on one screen: distance to the next milestone, six key numbers with their trend, and recent wins. Each number opens its full chart.

## User stories

- As the user, I see the week-12 milestone with how far each target is, without a verdict until there's enough data.
- As the user, I see six tiles (weight, waist, strength, cigarettes, steps, sleep) with this week's value, the change and a small trend line.
- As the user, I tap Weight and see the chart with my weigh-ins inside the target band, for 4 weeks, 12 weeks or all.
- As the user, on Monday the weekly summary card sits at the top until I dismiss it.

## Data

No new tables. Uses Phase 1 logs, `personal_best` (Phase 2 05), `weekly_summary` (Phase 2 06), `plan.json` `milestones`, `profile` (start values) and `nutritionTargets` / `dailyTargets`.

Tile model (engine, unit-tested):

```json
{ "id": "weight", "label": "Weight", "value": 66.2, "unit": "kg",
  "change": { "text": "+0.2 since start", "tone": "neutral" },
  "spark": [66.4, 66.3, 66.2], "color": "brand", "chart": "weight" }
```

`tone` ∈ `good` | `neutral`. There is no "bad" tone: changes away from the goal are shown as neutral text, never red.

## Screens

```
┌──────────────────────────────────────┐
│ Progress                 Week 1 of 52│
│ ┌──────────────────────────────────┐ │  (Monday) WeeklySummaryCard, dismissible
│ └──────────────────────────────────┘ │
│ ┌──────────────────────────────────┐ │
│ │NEXT MILESTONE · WEEK 12  28 Feb · 81 days│
│ │Status shows from week 4, once there's a trend.│
│ │Weight   ░░░░░░░░░░   66.2 → 62–63 kg │  MilestoneRow × 5
│ │Waist    ░░░░░░░░░░   90 → ≤ 85 cm    │
│ │Pull-ups ░░░░░░░░░░   0 → 2–4         │
│ │Push-ups              — → 20          │
│ │Run                   — → Jog 20 min  │
│ └──────────────────────────────────┘ │
│ THIS WEEK          tap a tile for its chart │
│ ┌───────────────┐ ┌───────────────┐  │  MetricTile grid (2 × 3)
│ │Weight         │ │Waist          │  │
│ │66.2 kg        │ │90 cm          │  │
│ │+0.2 since start│ │Baseline · next 20 Dec│
│ │╲___           │ │────           │  │
│ └───────────────┘ └───────────────┘  │
│ │Goblet squat e1RM│ │Cigarettes a day│ │
│ │16.7 kg ▲ 3.3  │ │8.5  ▼ 1.5     │  │
│ │Steps a day    │ │Sleep          │  │
│ PERSONAL BESTS                       │
│ [PB] Goblet squat · 12.5 kg × 10     │
│ STREAKS                current · best│
│ Logging (weight)        3 days · 3   │
│ Past weekly summaries                │
└──────────────────────────────────────┘

Chart (pushed)
┌──────────────────────────────────────┐
│ ←  Weight                            │
│ [✓4 wk] [12 wk] [All]                │
│ ┌──────────────────────────────────┐ │
│ │66.2 kg today · 7-day avg 66.3    │ │
│ │ ▒▒▒▒ band ▒▒▒ ● ● ●              │ │  fl_chart
│ │ 7 Dec      21 Dec       3 Jan    │ │
│ │ ▒ Target band to week 12  ● Weigh-in │
│ └──────────────────────────────────┘ │
│ Wed 9 Dec                  66.2 kg   │  entries list
└──────────────────────────────────────┘
```

## Rules

### Order

1. Top app bar: "Progress" + "Week N of 52".
2. Weekly summary card (Mondays until dismissed, Phase 2 06). Before the first one exists: a `surface2` info card "Your first weekly summary arrives Mon 14 Dec." (date = first Monday after week 1 ends).
3. Next milestone card.
4. "THIS WEEK" metric tiles.
5. Personal bests (latest 5), Streaks, then text button "Past weekly summaries".

### Weekly summary card

`surface` card, radius 16: "WEEK N SUMMARY" label, the Phase 2 06 lines as rows (label `muted`, value `ink`, tabular), the Highlight line with a PB badge when it is a PB, and "Focus: ‹text›" in weight 500. A text button "Dismiss" hides it (sets `dismissed`). The same card is shown on Today on Mondays, between the stat tiles and the Next Up card (02 §Layout).

### Milestone card

- Header: "NEXT MILESTONE · WEEK 12" (`labelSmall` caps) and "28 Feb · 81 days" (date = last day of that plan week; days from today).
- One row per field present in that `milestones` entry, in this order: weight, waist, pull-ups, push-ups, run, resting HR (resting HR hidden when the beta-blocker setting is on). Row grid: label (64 dp) · 6 dp bar · "now → target" (112 dp, right-aligned, tabular, `muted`).
- Bar = progress from the baseline (plan start value: `profile` or first logged test) to the target's nearer bound, clamped 0–100%, fill `brand`. No bar when there is no current value ("—").
- Status: hidden before plan week 4; from week 4, a trailing chip per row using the Phase 2 rule: met → `success` "✓ Met"; close (within 10%) → `InfoChip` "Close"; behind → `InfoChip` "Behind". Never red.
- When the milestone date passes: a result card (met / not met per field) replaces the header for 7 days and is kept under "Past weekly summaries" → "Milestones".

### Metric tiles

- 2-column grid, gap 8; tile = `surface`, radius 16, padding 12, min height 112, whole tile tappable.
- Content: label (12, `muted`) · value (Manrope 22, tabular) + unit (Roboto 12, `muted`) · change line (12; `good` tone = `success` weight 500 with ▲/▼ glyph, `neutral` = `muted`) · sparkline at the bottom (2 dp line in the tile's colour, last 28 days, no axes; hidden with fewer than 2 points).

| Tile | Value | Change line | Good when | Colour | Opens |
| --- | --- | --- | --- | --- | --- |
| Weight | Latest weigh-in | "±x since start" until 14 weigh-ins exist, then "±x vs last week (7-day avg)" | Moving down toward the band, or inside the band | `brand` | Weight chart |
| Waist | Latest measurement | "Baseline · next ‹check-in date›" or "±x since last" | Down | `brand` | Waist chart |
| Strength | e1RM (Epley, ≤ 10 reps) of the main lift trained most recently, from the Phase 2 06 list (squat or goblet squat, deadlift, bench, overhead press); label "‹lift› e1RM" | "▲ x since ‹previous session of that lift›" | Up | `training` | Lifts chart |
| Cigarettes a day | Average of complete days this week (from week 10: smoke-free days, label "Smoke-free days") | "▼ x vs baseline 10" | Down | `habits` | Habits history (07) |
| Steps a day | 7-day average | "Target 7k" (week's target) | ≥ target | `training` | Steps chart |
| Sleep | 7-day average hours | "Avg this week" | ≥ 7 h | `habits` | Sleep chart |

### Chart screen

- Pushed screen; app bar back + metric name.
- Range chips: 4 wk · 12 wk · All (single-select; default 4 wk).
- Chart card: headline value (Manrope 30) + context ("kg today · 7-day avg 66.3"); fl_chart with: gridlines in `hairline`, axis labels 11 `muted`, target band filled `surface2`, data dots 4 dp `brand`, 7-day average line 2 dp `brand`, milestone markers as dashed `muted` lines with a label, deload weeks shaded `track` on lift charts, gaps > 7 days not joined (Phase 2). Legend row under the chart (swatch + label). Semantics label summarises the series (count, first, last, inside/outside band).
- Below: entries list card (date · value), newest first; long-press opens that day's log (Phase 2).

### Personal bests and streaks

- PBs: `surface` list, rows with the Personal best badge, "‹exercise› · ‹w› kg × ‹r›" and the date (`muted`).
- Streaks: rows "‹streak›" with "current · best" on the right (tabular, `muted`); training streak counts weeks (Phase 2 rule incl. the sick-day exception). No streak notifications.

## Out of scope

- Body-photo storage or comparison (privacy decision, 6 Dec 2026).
- Custom tile picking or reordering.
- Export of charts as images.

## Acceptance criteria

- [ ] Milestone card for week 1 shows week 12, "28 Feb · 81 days" on 9 Dec, five rows (weight, waist, pull-ups, push-ups, run) and no status chips (unit + widget test, fixed clock).
- [ ] From week 4, status chips follow met / close (within 10%) / behind; no row is ever red (unit test).
- [ ] Tile values from fixture logs: weight 66.2 "+0.2 since start"; goblet squat e1RM 16.7 (Epley, 12.5 × 10) "▲ 3.3" vs Monday's 13.3; cigarettes 8.5 (Mon 9, Tue 8) "▼ 1.5 vs baseline 10" (unit tests).
- [ ] From week 10 the cigarettes tile becomes "Smoke-free days" (unit test with a fixed clock).
- [ ] Sparklines are hidden with fewer than 2 points; tiles never show a red tone (widget test).
- [ ] The weight chart draws the target band from 66 kg (week 0) to 62–63 kg (week 12) and handles 0, 1 and 365 points (Phase 2 tests, restyled).
- [ ] Before the first weekly summary exists, the info card shows the correct Monday date (unit test).
- [ ] Light and dark goldens for Progress and the weight chart; no overflow at 130% text scale.
