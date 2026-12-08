# 08 — Design system

## Goal

One consistent look and feel, so every Phase 2 screen is built from the same pieces. It has to be usable with sweaty hands at the gym at 6:30 am and in a dim room at 11 pm.

## Principles

1. **One thing per screen matters most.** The next action is the largest element on screen.
2. **Thumb-first.** Primary actions sit in the bottom third of the screen. Touch targets are 48 dp minimum; workout set controls are 56 dp.
3. **Glanceable.** Numbers the user acts on (weight, reps, kcal left, time) use large tabular figures.
4. **Calm, not gamified.** Celebrate real wins (a personal best, a milestone, smoke-free days) briefly. No confetti on routine taps.
5. **Dark by default after 8 pm**, following the system setting unless the user picks one.

## Theme

Material 3 (`useMaterial3: true`), built from a seed colour with `ColorScheme.fromSeed`.

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| Seed | `#2E7D6B` (deep teal) | same | Brand, primary buttons |
| Training accent | `#3D5AFE` | `#8C9EFF` | Workout cards, lift charts |
| Food accent | `#F57C00` | `#FFB74D` | Meals, recipes, shopping |
| Habits accent | `#7B1FA2` | `#CE93D8` | Smoking, sleep, water |
| Success | `#2E7D32` | `#81C784` | Targets met, personal bests |
| Warning | `#ED6C02` | `#FFB74D` | Deload, low readiness |
| Danger | `#C62828` | `#EF9A9A` | Stop-and-call-doctor cards only |

Store the accents in a `ThemeExtension` (`AppAccents`) so widgets read `Theme.of(context).extension<AppAccents>()`.

## Typography

- Font: system default (Roboto on Android). No custom font download in Phase 2.
- Numbers: enable tabular figures (`FontFeature.tabularFigures()`) everywhere a number can change.

| Style | Size / weight | Use |
| --- | --- | --- |
| `displayMedium` | 45 / w600 | Set weight and reps in the player, rest timer |
| `headlineSmall` | 24 / w600 | Screen titles, "Next up" card title |
| `titleMedium` | 16 / w600 | Card titles |
| `bodyLarge` | 16 / w400 | Body text, recipe steps |
| `labelLarge` | 14 / w500 | Buttons, chips |
| `labelSmall` | 11 / w500 | Badges (week, phase, deload) |

Recipe steps and exercise cues use `bodyLarge` with a line height of 1.5.

## Spacing, shape, elevation

- Spacing scale: 4, 8, 12, 16, 24, 32 (`AppSpace` constants). Screen padding 16; spacing between cards 12.
- Corner radius: cards 16, buttons 12, chips 8, bottom sheets 24 (top corners).
- Elevation: cards use tonal surfaces (`surfaceContainer`), not shadows.

## Components to build (`lib/ui/`)

| Component | Purpose | Notes |
| --- | --- | --- |
| `AppCard` | Base card | Optional accent stripe on the left, 4 dp |
| `NextUpCard` | Today's main action | Title, subtitle, time, primary button |
| `RingStat` | Progress ring with value and label | Protein, steps, water; animates 400 ms on change |
| `Stepper` | − value + control | Long-press repeats; weight steps from Settings |
| `SetRow` | One set in the player | Target, last time, weight stepper, reps stepper, RPE chips, done tick |
| `RestTimerBar` | Sticky countdown | Shows next exercise; +15 s / skip |
| `BadgeChip` | Week / phase / deload / light-day label | Uses `labelSmall` |
| `ImageFlip` | Start/end exercise photos | See 01 |
| `StepList` | Numbered steps with tick-off | Recipes, warm-up |
| `EmptyState` | Friendly empty or missing-content state | Icon, one line, optional action |
| `StopCard` | Medical stop card | Danger colour; always reads "Stop and call your doctor" |

## Motion

- Durations: 150 ms for small changes (ticks, chips), 250 ms for cards, 400 ms for rings and charts. Curve: `Curves.easeOutCubic`.
- Honour the system "remove animations" setting: check `MediaQuery.disableAnimations` and skip non-essential motion.
- No animation blocks input.

## Haptics

| Event | Haptic |
| --- | --- |
| Set marked done | `HapticFeedback.mediumImpact` |
| Rest timer ends | 3 × `heavyImpact`, 150 ms apart, plus the sound if the phone isn't silent |
| Stepper change | `selectionClick` |
| Personal best | `heavyImpact` once |

## Navigation

A bottom navigation bar with 5 tabs: **Today · Train · Food · Progress · More**.

- **Train:** this week's sessions, the exercise library, run log.
- **Food:** today's meals, recipes, shopping list.
- **More:** daily log, habits, check-in, plan browser, settings, about.
- The workout player and cooking view open full screen with no bottom bar.

## Accessibility

- Contrast: at least 4.5:1 for text; check both themes.
- Text scale: layouts must work at 130%. Test with `textScaler` set to 1.3.
- Every icon-only button has a `Semantics` label / tooltip.
- Never use colour alone for meaning: done = tick icon plus colour; deload = badge text plus colour.

## Acceptance criteria

- [ ] All screens use `AppCard` and the theme tokens; no hard-coded colours outside `lib/ui/theme/`.
- [ ] Light and dark themes pass a manual contrast check on Today, Player, Recipe and Shopping.
- [ ] At 130% text scale, no overflow on Today, Player, Recipe or Shopping (a widget test per screen).
- [ ] Animations are skipped when `disableAnimations` is true (widget test).
- [ ] A golden test exists for each component in `lib/ui/` in both themes.
