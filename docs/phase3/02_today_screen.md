# 02 — Today screen (Phase 3)

Replaces the layout, timeline interaction and rings of Phase 2 `04_today_screen.md`. The Phase 2 **Next Up rules**, **timeline item kinds** and **edge cases** stay and are repeated here so this file stands alone. Visual reference: `prototypes/today.html` (Wednesday menu from `plan.json`, week 1; logs are sample data).

## Goal

Opening the app at any time shows the one thing to do next, today's three key numbers, and only what is left of the day. Logging an item is one swipe or one tap, and every mistake can be undone.

## User stories

- As the user, at 13:10 I open the app and see "Lunch (tiffin) · 13:30 · in 20 min" as the biggest thing on screen, with "Mark eaten" one tap away.
- As the user, I swipe the walk right when I'm back and it's done; if I swiped the wrong row I tap Undo.
- As the user, I swipe the snack left to snooze it 30 minutes, skip it with a reason, or swap the meal.
- As the user, I see "97 g to go" for protein instead of a ring I have to interpret.
- As the user, finished items fold away so the list shows what's left; I can expand them to check.
- As the user, if a stop card is active it is the first thing I see and can't be hidden.

## Data

### Timeline item ids

Stable string ids so today's states can be stored: `weighin`, `session`, `meal:<slotId>` (from `mealSlots`), `walk:1400`, `walk:2030`, `mobility`, `winddown`. Supplements are not separate items; they are chips on their meal row (Phase 2 04).

### Table `day_item_state` (Drift)

If an equivalent table was built in Phase 2, keep it and add the missing columns.

| Column | Type | Notes |
| --- | --- | --- |
| `date` | TEXT (YYYY-MM-DD, Asia/Kolkata) | PK part 1 |
| `item_id` | TEXT | PK part 2 |
| `status` | TEXT | `done` \| `skipped` (no row = not done) |
| `snooze_min` | INTEGER | Minutes added to the display time today; default 0; multiples of 30 |
| `skip_reason` | TEXT? | ≤ 80 chars |
| `updated_at` | INTEGER | epoch ms |

"Done" for meals, the session and the weigh-in still comes from their own logs (meal marked eaten, session finished, daily log values) as in Phase 2 04; `day_item_state.status = done` is written as well so the timeline reads one place. Undoing a done meal also un-marks it in the meal log.

Example:

```json
{ "date": "2026-12-09", "item_id": "meal:snack_pm", "status": "skipped", "snooze_min": 0, "skip_reason": "Late meeting", "updated_at": 1796737800000 }
```

### Table `stop_card_dismissal`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | INTEGER PK | |
| `date` | TEXT | Local date the card was hidden for |
| `trigger` | TEXT | e.g. `chest_pain`, `supplement_stopIf:<supplementId>` |
| `at` | INTEGER | epoch ms |

## Screens

```
┌──────────────────────────────────────┐
│ WEDNESDAY                [Week 1][Settle in] │  top app bar (glass once scrolled)
│ 9 Dec                                │
│ ┌────────┐ ┌────────┐ ┌────────┐     │
│ │Protein │ │Steps   │ │Water ✓ │     │  StatTiles
│ │28 g    │ │3.2k    │ │3 L     │     │
│ │▬▬▬▬░░  │ │▬▬▬░░░  │ │▬▬▬▬▬▬  │     │
│ │97 g to go│3.8k to go│Target met│   │
│ └────────┘ └────────┘ └────────┘     │
│ ┌──────────────────────────────────┐ │
│ │■ NEXT UP        13:30 · in 20 min│ │  NextUpCard (or StopCard)
│ │Lunch (tiffin)                    │ │
│ │Rice · dal · tandoori chicken · … │ │
│ │[ View recipe ] [ ✓ Mark eaten ]  │ │
│ └──────────────────────────────────┘ │
│ ▬▬▬▬▬▬▬░░░░░░░░░░░░       4 of 10 done│  DayProgressBar
│ TODAY        Swipe a row → done · ← more │
│ ┌──────────────────────────────────┐ │
│ │✓ 4 done · Weigh-in, Session, …  ⌄│ │  DoneGroup
│ └──────────────────────────────────┘ │
│ ┌──────────────────────────────────┐ │
│ │◉ 13:30 ■ Lunch (tiffin)      now │ │  TimelineCard (remaining)
│ │○ 14:00 ■ 10-min walk             │ │
│ │○ 16:30 ■ Whey + tea              │ │
│ │◌ 20:00 ■ Dinner        [Skipped] │ │
│ │○ 22:15 ■ Wind-down               │ │
│ └──────────────────────────────────┘ │
│ ┌──────────────────────────────────┐ │
│ │■ HABITS  Cigarettes 4 today · limit 9 [+]│ compact rows (Phase 2 07, 03)
│ │■ SHOPPING  Fresh top-up due · 23 items  │
│ └──────────────────────────────────┘ │
│  ╭────────────────────────────────╮  │
│  │[▣Today] Train  Food  Prog  More│  │  PillNavBar (glass)
│  ╰────────────────────────────────╯  │
└──────────────────────────────────────┘

Action sheet (swipe left)          Skip step
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ Sprouts chaat + tea   16:30  │   │ Skip Sprouts chaat + tea?    │
│ [⏱ Snooze 30 min           ] │   │ Reason is optional           │
│ [⏭ Skip                    ] │   │ [ Running late, not hungry… ]│
│ [⇄ Swap meal               ] │   │ [Skip without reason] [Save] │
└──────────────────────────────┘   └──────────────────────────────┘
```

## Rules

### Layout (top to bottom)

1. Top app bar: day name (`labelSmall` caps, `muted`) over the date (`headlineSmall`), badges on the right (01 §Badges: Week N, phase name, Deload, Light day with reason tooltip, Maintenance week). Transparent at scroll offset 0; glass after.
2. Stat tiles row (Protein · Steps · Water).
   - On Mondays, until dismissed: the weekly summary card (06 §Weekly summary card) sits here, between the tiles and the Next Up card.
3. `StopCard` if one is active, otherwise `NextUpCard`.
4. `DayProgressBar`.
5. Section label "TODAY" + hint "Swipe a row → done · ← more" (hint hidden after the user has completed 5 swipes in total; store `swipeHintCount` in settings).
6. `DoneGroup` (if any done), then the `TimelineCard` of remaining items in display-time order.
7. Habits compact row (cigarette count vs limit, + button; Phase 2 07) and the Shopping row (only when due; Phase 2 03), each a `surface` card, radius 16, 56 dp, with a `CategorySwatch`.
8. `PillNavBar` floating over the bottom; content bottom padding 84 dp + inset.

### Next Up rules (unchanged from Phase 2 04)

The first item that matches, top to bottom:

1. A stop card is active (supplement `stopIf`, chest-pain flag) and not dismissed today → show `StopCard` in the Next Up slot.
2. Before 09:30 with the weigh-in not logged → weigh-in item.
3. A session is scheduled and not done, and the time is within its window (before 09:00, or later on rest-day swaps) → session item, with Light day / Deload badge in the subtitle.
4. The current or next meal slot within 90 minutes → meal item.
5. Check-in day and the check-in not done → check-in item.
6. The fresh top-up is due today → shopping item.
7. Otherwise → the next remaining (not done, not skipped) timeline item by display time.
8. Nothing remaining → "All done for today".

Re-evaluate on app resume and every minute while visible (`Stream.periodic`). The **current row** in the timeline is the item shown in Next Up when it is a timeline item; otherwise the first remaining item.

### Next Up content per item kind

| Kind | Title | Subtitle | Secondary button | Primary button |
| --- | --- | --- | --- | --- |
| Weigh-in | "Water + weigh-in" | "Weight, waking HR and sleep · one Save" | "Skip" | "Log" → weigh-in sheet (Phase 2 04) |
| Session | Session name | "N exercises · about M min" (+ badge text) | "Details" → pre-session sheet | "Start" → player (03) |
| Meal | Slot name (e.g. "Lunch (tiffin)") | Dish list, " · " separated | "View recipe" | "Mark eaten" |
| Walk / mobility / wind-down | Item title | Short description | "Snooze" (= snooze 30) | "Done" |
| Check-in | "2-week check-in" | "About 5 min" | "Later" (hides until 18:00) | "Start" |
| Shopping | "Fresh top-up" | "N items" | "Later" | "Open list" |

### Timeline items and done conditions (unchanged from Phase 2 04)

| Item | Time | Done when |
| --- | --- | --- |
| Weigh-in + waking HR | 06:00 or wake time | Daily log has both values |
| Session | 06:30 or the user's time | Session finished |
| Meal | `mealSlots` times | Marked eaten |
| Supplement | Chip on its meal row | Ticked (tap the chip) |
| Walk | 14:00, 20:30 | Ticked, or steps rose ≥ 800 in that hour |
| Mobility | Evening (Settings) | Checklist completed |
| Wind-down | 22:15 / 23:00 class nights | Ticked |

### Row states and actions

| Action | Result |
| --- | --- |
| Tap state button | Toggle done ↔ not done. Done writes `status = done` (and the item's own log); undo deletes the row's status. |
| Swipe right ≥ 40% | Done + snackbar "‹Title› marked done · Undo" (5 s). |
| Swipe left ≥ 40% | Action sheet: Snooze 30 min · Skip · Swap meal (food rows only). |
| Snooze 30 min | `snooze_min += 30`; display time and sort order update; Next Up re-evaluates; snackbar "‹Title› moved to HH:mm · Undo". Max total snooze 180 min; after that the option is hidden. Never changes `plan.json` or notification schedules beyond today. |
| Skip | Second sheet with an optional reason (≤ 80 chars). "Save" or "Skip without reason" → `status = skipped`; row stays in the remaining list with the "Skipped" chip and dashed state icon; snackbar with Undo. Skipped items don't count as done. |
| Swap meal | Opens the Phase 2 02 swap flow for that slot. |
| Tap row (not the state button) | Opens its detail: meal → recipe (Phase 2 02), session → pre-session sheet (03), mobility → checklist, weigh-in → weigh-in sheet, others → no-op. |
| Tap supplement chip | Toggle the supplement log; chip shows "✓ creatine" in `success`. |
| Tap DoneGroup | Expand/collapse (not persisted). |

Undo restores exactly the previous `day_item_state` row (or its absence) and the item's own log.

### Stat tiles

| Tile | Value | Target | Tap opens |
| --- | --- | --- | --- |
| Protein | Sum of eaten meals' protein (swaps included) | `nutritionTargets` minimum for the week | Sheet listing today's meals with protein each (eaten ones in `ink` with ✓, others `muted`) |
| Steps | Daily log steps | Week's steps target | Sheet with `SelectChip`s +500 · +1,000 · +2,000 and a manual entry field |
| Water | Water log | `dailyTargets.waterL` + Phase 2 07 additions | Sheet with the water quick-add sizes from Settings (default +250 ml · +500 ml · +1 L) |

Every add shows a 2.5 s snackbar ("Water +500 ml") and updates the tile immediately.

### Home-screen widget (update to Phase 2 07)

The medium widget's "rings" become three stat values in the same order and wording ("84 g · 41 to go", "3.2k · 3.8k to go", "1.25 L · 1.75 to go"), using the 01 tokens for the current system theme. The small widget is unchanged apart from colours and Manrope for the time.

### Edge cases (Phase 2 04, still apply)

- Before plan start or after week 52: header shows the state; timeline still shows meals if the menu exists.
- No session today (Sunday): the session item becomes "Rest + 30-min yoga" with the yoga checklist.
- Midnight rollover while open: providers rebuild for the new date; yesterday's unfinished, skipped and snoozed items don't carry over; the stop card dismissal expires.
- Evening training once: "Move session to now" stays available on the session row's action sheet (added as a fourth option for the session item only).
- All items done: DoneGroup shows "10 done", the remaining card is hidden, Next Up shows "All done for today".

## Out of scope

- Reordering items by drag.
- Editing plan times from Today (Settings / plan browser only).
- Multi-day view or calendar strip.
- Glass on any Today card.

## Acceptance criteria

- [ ] Next Up follows the rule order with a fixed clock: 06:05 → weigh-in; 06:40 with weigh-in done → session; 13:00 → lunch; Sunday 08:00 on a check-in day → check-in; active stop card at any time → stop card (unit tests).
- [ ] The "in N min" label: 13:10 for a 13:30 slot → "in 20 min"; 13:35 → "now"; 11:00 → "next" (unit test).
- [ ] Swipe right past 40% marks the item done, writes `day_item_state`, and Undo within 5 s restores the previous state (widget test).
- [ ] Swipe left opens the action sheet; Swap meal appears only for food rows (widget test).
- [ ] Snooze moves the row 30 min later, re-sorts the list and survives an app restart the same day; it is gone the next day (widget + integration test with a fixed clock).
- [ ] Skip with and without a reason stores `status = skipped`, keeps the row visible with the "Skipped" chip, and does not count toward "N of M done" (widget test).
- [ ] Tapping the state button toggles done without any swipe (widget test; also run with TalkBack semantics).
- [ ] DoneGroup is hidden when nothing is done, shows the right count and names, and expands/collapses on tap (widget test).
- [ ] Marking lunch eaten updates the Protein tile and the day progress bar immediately (widget test).
- [ ] Stop card: shows in the Next Up slot, cannot be swiped away, "I've spoken to them" hides it until midnight and writes `stop_card_dismissal` (widget test).
- [ ] Ticking the supplement chip on the breakfast row logs creatine (integration test).
- [ ] The top app bar is transparent at scroll 0 and glass after scrolling; with `glassEffects` off it is solid (widget test).
- [ ] At 130% text scale, no overflow in light or dark (widget test).
- [ ] The screen renders in < 500 ms from a cold start with 90 days of logs, and scrolls at 60 fps with glass on (profile build).
