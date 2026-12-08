# 04 — Today screen redesign

## Goal

Opening the app at any time of day shows the one thing to do next, with the rest of the day a scroll away. Phase 1's Today screen is a static list; Phase 2 makes it change with the time of day.

## Layout (top to bottom)

```
┌──────────────────────────────────────┐
│ Mon 14 Dec      Week 2 · Settle in   │  header + BadgeChips (deload, light day)
│ ◔ Protein 46/125  ◑ Steps 3.2k/7k  ◕ Water 1.2/3 L │  RingStats
│──────────────────────────────────────│
│ NEXT UP                    13:30     │  NextUpCard (largest element)
│ Lunch (tiffin)                       │
│ 2 roti · chicken curry · sabzi · salad│
│ [ View recipe ]      [ Mark eaten ✓ ]│
│──────────────────────────────────────│
│ TODAY                                │  timeline
│ ✓ 06:10  Water + weigh-in   66.2 kg  │
│ ✓ 06:30  Light full body    52 min   │
│ ✓ 07:55  Breakfast + creatine        │
│ ✓ 10:30  Fruit + tea                 │
│ ● 13:30  Lunch                   ←now│
│ ○ 14:00  10-min walk                 │
│ ○ 16:30  Sprouts chaat + tea         │
│ ○ 20:00  Dinner                      │
│ ○ 22:45  Hung curd                   │
│──────────────────────────────────────│
│ HABITS   🚭 7 today (target 8)  +    │  compact row (07)
│ SHOPPING  Fresh top-up due · 23 items│  only when due (03)
└──────────────────────────────────────┘
```

## Timeline

Built from today's resolved plan (SPEC §5): meal slots, the training session, supplements, the post-meal walks, the weigh-in, mobility, and the bedtime wind-down.

| Item kind | Time | Done when |
| --- | --- | --- |
| Weigh-in + waking HR | 06:00 (or wake time) | Daily log has both values |
| Session | 06:30, or the user's time | Workout session finished |
| Meal | `mealSlots` times | Meal marked eaten |
| Supplement | Attached to the meal it is taken with | Ticked (one tap on a chip inside the meal row) |
| Walk | 14:00, 20:30 | Ticked, or steps rose by ≥ 800 in that hour |
| Mobility | Evening (Settings) | Checklist completed |
| Wind-down | 22:15 / 23:00 (class nights) | Ticked |

- Rows are grouped by state: done (✓, dimmed), current (●, highlighted), upcoming (○).
- Tapping a row opens its detail: meal (02), player (05), checklist or log.
- Swiping right marks it done; swiping left offers Skip (with an optional reason) or Snooze 30 min.
- Empty meal slots (e.g. Sunday on waking) show as a slim "300 ml water" row.

## Next Up rules

The **first** item that matches, top to bottom:

1. A stop card is active (supplement `stopIf`, chest-pain flag) → show it. It can't be hidden by other cards.
2. Before 09:30 with the weigh-in not logged → weigh-in card (weight + waking HR + sleep: 3 fields, one Save).
3. A session is scheduled and not done, and the time is within its window (before 09:00, or later on rest-day swaps) → session card with **Start**, estimated duration, and a light-day or deload badge.
4. The current or next meal slot within 90 minutes → meal card.
5. Check-in day and the check-in not done → check-in card.
6. The fresh top-up is due today (monthly or 2-week shopping mode) → shopping card.
7. Otherwise → the next upcoming timeline item.

The card changes automatically. Re-evaluate on app resume and every minute while the screen is visible (a `Stream.periodic` provider).

## Rings

| Ring | Value | Target |
| --- | --- | --- |
| Protein | Sum of eaten meals' protein (swaps included) | `nutritionTargets` minimum for the week |
| Steps | Daily log steps (manual or from Health Connect in Phase 3) | Steps target for the week |
| Water | Water log | `dailyTargets.waterL` + 0.5 L on training days |

A ring turns the success colour when it reaches target. Tapping a ring opens a quick-add sheet: +250 ml water, steps entry, or protein detail.

## Header badges

Week N · phase name · **Deload** (warning colour) · **Light day** (warning colour, with the reason in a tooltip) · **Maintenance week** (food accent, weeks 14 and 26).

## Edge cases

- **Before the plan start, or after week 52:** the header shows the state; the timeline still shows meals if the menu exists.
- **No session today (Sunday):** the session row becomes "Rest + 30-min yoga" with the yoga checklist.
- **Midnight rollover while the app is open:** the providers rebuild for the new date; unfinished items from yesterday don't carry over.
- **The user trains in the evening once:** a "Move session to now" action on the session row (rest of the day unchanged).

## Acceptance criteria

- [ ] Next Up follows the rule order (unit tests with a fixed clock: 06:05 → weigh-in; 06:40 with weigh-in done → session; 13:00 → lunch; Sunday 08:00 on a check-in day → check-in).
- [ ] Swipe-to-done and swipe-to-skip update the timeline and persist (widget test).
- [ ] Rings update immediately when a meal is marked eaten (widget test).
- [ ] Ticking the supplement chip in the breakfast row logs creatine (integration test).
- [ ] The screen renders in < 500 ms from a cold start with 90 days of logs (profile build).
