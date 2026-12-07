# 07 — Habits: smoking, sleep, steps, water

## Goal

Make the daily habits behind the plan quick to log and motivating to keep: quitting smoking above all, then sleep, steps and water. Phase 1 has counters; Phase 2 adds context, encouragement and a home-screen widget.

## Smoking (highest priority)

### Screen (More → Habits → Smoking, and the compact row on Today)

```
┌──────────────────────────────────────┐
│ Week 1 target: 9 a day               │
│ Today  ●●●●●●●○○   7 of 9            │  dots fill as logged
│ [ + Log a cigarette ]                │  big button, 56 dp
│ [ I have a craving ]                 │
│──────────────────────────────────────│
│ Quit date: Mon 15 Feb 2027 · 70 days │
│ Money saved: ₹1,240 · this week ₹180 │
│ Smoke-free days: 0 · best 0          │
│──────────────────────────────────────│
│ WHAT'S IMPROVING                     │
│ ✓ 20 min after last cigarette: heart rate settles │
│ ○ 2 weeks: circulation and breathing improve │
│ …                                    │
│ Quitline 1800-11-2356  [ Call ]      │
└──────────────────────────────────────┘
```

### Rules

- **Target:** `max(0, 10 − week)` (SPEC §5.9). From week 10, the target is 0 and the screen switches to "smoke-free mode": the big number becomes smoke-free days.
- **Logging a cigarette** asks one optional question: the trigger (after tea · after meal · stress · boredom · with friends · other). One tap, skippable. Triggers feed a weekly insight: "Most cigarettes this week came after tea (5 of 9)."
- **Money saved:** (baseline 10 − logged) × price per cigarette (Settings, default ₹18), summed from the start date. Never negative for a day.
- **Craving button:** a full-screen 4-minute timer with a breathing animation (inhale 4 s, exhale 6 s), plus quick options: drink water · 10 squats · walk 5 min. When the timer ends: "Craving passed?" (Yes → logged as a resisted craving; No → logs a cigarette with no judgement).
- **Resisted cravings** are counted and shown on the weekly summary (06).
- **Health timeline** uses general, well-established milestones (20 minutes, 12 hours, 2 weeks to 3 months, 1 year), worded carefully: "starts to", "begins to". Store the text in `assets/content/quit_milestones.json` so it can be reviewed in one place. Claude Code should draft this text from a reputable public-health source and cite the source in the file.
- **A slip after the quit date:** log it normally. The streak resets, but the screen shows "Slips happen. Your quit date still stands" and the trigger insight. No red alarms.

## Sleep

- **Log:** bedtime and wake time (two time pickers, defaults from the last entry) on the morning weigh-in card (04). Hours are computed.
- **Wind-down reminder** at 22:15 (23:00 on class nights). Class nights come from Settings (multi-select weekdays) or a per-week override.
- **Weekly insight:** average sleep, and class-night vs other-night averages.
- **Phone-in-bed nudge:** the wind-down notification text rotates through practical tips (audiobook on a sleep timer, grayscale, phone across the room).

## Steps

- **Phase 2:** manual entry (from the fit band) on the weigh-in card or the steps ring.
- **Hourly stand reminder** on weekdays 10:00–18:00 (Phase 1 notification), now with a "Done" action button that logs +300 steps as an estimate. Settings can turn the estimate off.
- Phase 3: read steps from Health Connect automatically.

## Water

- **Ring on Today**, with quick-add buttons: +250 ml, +500 ml, +1 L bottle (sizes editable).
- **Target:** `dailyTargets.waterL`, + 0.5 L on training days, + 0.5 L on rajma, chole or sprouts days (02 cooking rule), + 0.5 L from April to June (Pune heat).
- No hourly water reminders by default. They're easy to turn on in Settings.

## Home-screen widget (Android, `home_widget` package)

Small (2 × 2) and medium (4 × 2) sizes:

| Size | Content |
| --- | --- |
| Small | Next Up title + time, one action button (e.g. "Log cigarette" when no other action is due) |
| Medium | Next Up + rings (protein, steps, water) + cigarette count vs target |

- Updates on every relevant log write, and every 30 minutes via WorkManager.
- Tapping the widget opens the app at the matching screen.

## Storage

| Table | Change |
| --- | --- |
| `cigarette_log` | New: id, timestamp, trigger (nullable). Replaces the daily count; the daily count becomes a view. |
| `craving_log` | New: id, timestamp, resisted (bool), action used |
| `daily_log` | Add: bedtime, wake_time |
| `settings` | Add: cigarette price, class nights, water quick-add sizes, step estimate on/off |

Migrate existing daily cigarette counts into `cigarette_log` as entries at 12:00 with no trigger.

## Acceptance criteria

- [ ] The target follows `max(0, 10 − week)`; smoke-free mode starts on 8 Feb 2027 (week 10) (unit test with a fixed clock).
- [ ] Money saved is correct over a fixture of 14 days, and never negative per day (unit test).
- [ ] The craving timer survives screen-off and ends with the prompt (widget test).
- [ ] The trigger insight names the most common trigger for the week (unit test).
- [ ] The widget shows the same Next Up as Today (integration test on Android).
- [ ] The data migration from Phase 1 counts keeps daily totals unchanged (migration test).
