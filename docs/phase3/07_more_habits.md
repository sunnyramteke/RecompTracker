# 07 — More tab and habits (Phase 3)

Lays out the More tab with smoking first, and restyles the Phase 2 `07` habit screens. Targets, money-saved maths, trigger insight, craving flow, health timeline source, sleep / steps / water rules, widget and storage stay as Phase 2 `07`. Visual reference: `prototypes/tabs.html` → More.

## Goal

Make quitting smoking the most reachable habit in the app: count, log and beat a craving from the More tab in one tap. Keep everything else (daily log, check-in, plan, settings) in a short, plain list below.

## User stories

- As the user, I open More and see "5 of 9 today" with dots, and log a cigarette with one tap and an optional trigger.
- As the user, when a craving hits I tap "I have a craving" and get a 4-minute breathing timer with quick alternatives.
- As the user, I see 68 days to my quit date and ₹54 saved so far.
- As the user, I reach Daily log, Check-in, Plan, Settings and About from a list without hunting.

## Data

No new tables. Uses `cigarette_log`, `craving_log`, `daily_log` (bedtime, wake time), settings (cigarette price, class nights) from Phase 2 07, `plan.json` `smoking` (`baselinePerDay` 10, `quitDate` 2027-02-15, `quitline`), and the plan clock.

Smoking card model (engine, unit-tested):

```json
{ "week": 1, "limit": 9, "today": 5, "mode": "taper", "quitDate": "2027-02-15", "daysToQuit": 68,
  "moneySavedInr": 54, "resistedThisWeek": 1, "smokeFreeDays": 0 }
```

- `limit = max(0, 10 − week)` (SPEC §5.9). `mode = "smokeFree"` when `limit == 0` (from week 10, 8 Feb 2027).
- `moneySavedInr` = Σ over complete days since start of `max(0, baseline − logged) × price` (default ₹18). Example: Mon 9, Tue 8 → (1 + 2) × 18 = ₹54. Today is added only after midnight.
- `daysToQuit` = days from today to `quitDate`; after the date: "Smoke-free since 15 Feb" with the smoke-free streak.

## Screens

```
More tab
┌──────────────────────────────────────┐
│ More                                 │
│ ┌──────────────────────────────────┐ │
│ │■ SMOKING · WEEK 1 LIMIT 9  Details│ │  SmokingCard
│ │ 5  of 9 today                    │ │
│ │ ● ● ● ● ● ○ ○ ○ ○                │ │
│ │ [ + Log a cigarette ] [ I have a craving ] │
│ └──────────────────────────────────┘ │
│ ┌───────────────┐ ┌───────────────┐  │  info tiles
│ │Quit date      │ │Money saved    │  │
│ │68 days        │ │₹54            │  │
│ │Mon 15 Feb 2027│ │Since 7 Dec    │  │
│ │Sleep last night│ │Cravings resisted│ │
│ │7.2 h          │ │1              │  │
│ └───────────────┘ └───────────────┘  │
│ Daily log            Weight, HR, … › │
│ Check-in       First one Sun 20 Dec › │
│ Habits history                     › │
│ Plan browser                       › │
│ Settings                           › │
│ About and licences                 › │
└──────────────────────────────────────┘

Log trigger sheet            Craving (full screen)       Smoking details (pushed)
┌─────────────────────┐      ┌─────────────────────┐     ┌─────────────────────┐
│ What triggered it?  │      │ CRAVINGS PASS IN A  │     │ ← Smoking           │
│ (optional)          │      │ FEW MINUTES         │     │ Most cigarettes this│
│ [After tea][After meal]│   │     ( Breathe in )  │     │ week came after tea │
│ [Stress][Boredom]   │      │        3:42         │     │ (6 of 21).          │
│ [With friends][Other]│     │ [Water][10 squats][Walk 5 min] │ WHAT'S IMPROVING │
│ Skip                │      │ [End now] [It passed]│    │ ✓ 20 minutes …      │
└─────────────────────┘      └─────────────────────┘     │ Quitline  [ Call ]  │
                                                         └─────────────────────┘
```

## Rules

### Smoking card

- `surface`, radius 16, padding 14. Header: habits `CategorySwatch` + "SMOKING · WEEK N LIMIT L" (`labelSmall` caps) and a text button "Details" (→ Smoking details).
- Count: today's number (Manrope 45, tabular) + "of L today" (`muted`).
- Dots: L dots, 22 dp, gap 6; filled `habits` for each logged cigarette up to L, 2 dp `habits` ring for the rest. Over the limit: no extra dots; a `muted` line "Over today's limit. Log anyway; tomorrow is a new day." No red, no alarm.
- Buttons (56 dp, gap 8): primary "+ Log a cigarette", secondary "I have a craving".
- **Smoke-free mode** (limit 0): header "SMOKE-FREE", the big number = current smoke-free days, caption "days smoke-free · best N", no dots; buttons become secondary "Log a slip" and primary "I have a craving". After a slip: "Slips happen. Your quit date still stands." (Phase 2) in `muted`.

### Logging

- "+ Log a cigarette" logs immediately (`cigarette_log` row, timestamp now), then opens the trigger sheet: `SelectChip`s After tea · After meal · Stress · Boredom · With friends · Other, and text button "Skip". Picking a chip saves the trigger and closes. Snackbar "Logged · N today" with Undo (5 s; Undo deletes the row).
- Haptic `mediumImpact` on log. Today's compact Habits row (02) and the widget update immediately.

### Craving timer (Phase 2 07 flow, restyled)

- Full-screen overlay on `bg` (not glass): caption "CRAVINGS PASS IN A FEW MINUTES" (`labelSmall` caps, `muted`); a 180 dp `surface2` circle that scales to 1.25 over 4 s while "Breathe in" and back over 6 s while "Breathe out" (Manrope 18); remaining time (Manrope 45, m:ss from 4:00); quick-option chips Drink water · 10 squats · Walk 5 min (tapping one records it as the "action used"); buttons secondary "End now", primary "It passed".
- "It passed" or the timer reaching 0 → `craving_log` resisted = true (with action used) and snackbar "Craving resisted · logged". "End now" → question sheet "Did you have a cigarette?" Yes → logs one (no judgement text) · No → logs a resisted craving.
- With `disableAnimations`, the circle doesn't scale; the label still alternates in and out on the same timing.
- Keeps running with the screen off (Phase 2 acceptance).

### Info tiles

2 × 2 grid of `surface` tiles (radius 16, padding 12): label (12 `muted`) · value (Manrope 22) + unit · caption (12 `muted`):

| Tile | Value | Caption |
| --- | --- | --- |
| Quit date | days to quit | "Mon 15 Feb 2027"; after the date "Smoke-free N days" |
| Money saved | ₹ total, Indian digit grouping | "Since 7 Dec" |
| Sleep last night | hours from bedtime / wake time | "23:05 – 06:15" |
| Cravings resisted | count this plan week | "This week" |

Tiles are not tappable, except Sleep → sleep history.

### Lists

Two `surface` list cards, rows 56 dp with a title, optional second line (`muted`) and a chevron:

| Group | Row | Second line | Opens |
| --- | --- | --- | --- |
| 1 | Daily log | "Weight, HR, sleep, steps, water" | Phase 1 daily log, restyled |
| 1 | Check-in | "First one Sun 20 Dec · in 11 days" / "Due today" | Check-in flow (Phase 1, restyled) |
| 1 | Habits history | "Smoking, sleep, steps, water" | Charts per habit (06 chart screen pattern) |
| 2 | Plan browser | — | Phase 1, restyled |
| 2 | Settings | "Glass effects, doctor's number, units, reminders" | Settings (adds `glassEffects`, `doctorPhone` from 01) |
| 2 | About and licences | "Wada palette, Free Exercise DB, Manrope" | About: plan version, content credits (Phase 2 09), palette credit ("Colours from Sanzo Wada, *A Dictionary of Color Combinations*, 1933"), licences screen (incl. Manrope OFL) |

### Smoking details (pushed)

- Trigger insight card ("Most cigarettes this week came after tea (6 of 21).") — Phase 2 rule.
- "WHAT'S IMPROVING": list rows with done tick (milestone time passed since the last cigarette) or upcoming ring; title + one line from `quit_milestones.json` (with its cited source shown at the bottom in `muted`). Wording "starts to / begins to" (Phase 2).
- Quitline card: "Quitline 1800-11-2356" + secondary "Call" (`tel:` via `url_launcher`).
- No medical advice beyond these general milestones and the quitline.

## Out of scope

- Nicotine-replacement advice or dosing (doctor's domain).
- Social sharing of streaks.
- Changing the taper target (`plan.json` decides it).

## Acceptance criteria

- [x] Week 1 shows "LIMIT 9" and 9 dots; week 10 (from 8 Feb 2027) switches to smoke-free mode (unit + widget tests with a fixed clock).
- [x] Logging adds a row, opens the trigger sheet, and Undo within 5 s removes the row (widget test).
- [x] Over the limit, no extra dots and no red; the neutral line shows (widget test).
- [x] Money saved for Mon 9, Tue 8 at ₹18 = ₹54, today excluded until midnight, never negative per day (unit test).
- [x] Days to quit on 9 Dec 2026 = 68 (unit test).
- [x] The craving timer runs 4:00 with 4 s in / 6 s out, logs a resisted craving on "It passed" or at 0, and "End now" asks the question (widget test with fake async).
- [x] Settings contains "Glass effects" and "Doctor's phone number"; About shows the palette credit and the Manrope licence.
- [x] Light and dark goldens for More, craving and smoking details; no overflow at 130% text scale.
