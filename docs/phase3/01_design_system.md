# 01 — Design system (Phase 3)

Replaces Phase 2 `08_design_system.md`. Principles 1–5 from Phase 2 08 still apply (one thing per screen, thumb-first, glanceable, calm, dark after 20:00 by system setting).

## Goal

One theme and one component set that every screen is built from, with a recognisable look (Wada palette, Manrope numbers, soft cards) that stays readable at the gym at 06:30 and in a dark room at 23:00.

## User stories

- As the user, I can read every number on screen at arm's length with sweaty hands, in light or dark mode.
- As the user, I can tell training, food and habit items apart at a glance, without relying on colour alone.
- As the developer, I build any new screen from `lib/ui/` components and `lib/ui/theme/` tokens, with no hard-coded colours or sizes.

## Data

### Tokens — `AppColors` (`ThemeExtension<AppColors>`)

Source palette: Sanzo Wada, *A Dictionary of Color Combinations* (1933, public domain), combination No. 179. Hex values from github.com/mattdesl/dictionary-of-colour-combinations. "Mix" = sRGB channel mix with white `#ffffff` or black `#000000`.

| Token | Light | Light source | Dark | Dark source |
| --- | --- | --- | --- | --- |
| `bg` | `#fdf1e6` | Golden Yellow + 85% white | `#081428` | Deep Lyons Blue + 70% black |
| `surface` | `#ffffff` | White | `#0c1c38` | Deep Lyons Blue + 57% black |
| `surface2` | `#fcebda` | Golden Yellow + 78% white | `#10264e` | Deep Lyons Blue + 42% black |
| `ink` | `#111314` | Black | `#fadabc` | Golden Yellow + 60% white |
| `muted` | `#547076` | Dark Medici Blue | `#97acc8` | Salvia Blue |
| `brand` | `#1c4286` | Deep Lyons Blue | `#f3a257` | Golden Yellow |
| `onBrand` | `#ffffff` | White | `#111314` | Black |
| `training` | `#dd4027` | Red Orange | `#dd4027` | Red Orange |
| `food` | `#bb7125` | Raw Sienna | `#eea78c` | Vinaceous Cinnamon |
| `foodTint` | `#f3a257` | Golden Yellow | `#eea78c` | Vinaceous Cinnamon |
| `foodText` | `#7c4226` | Brown | `#eea78c` | Vinaceous Cinnamon |
| `habits` | `#4f4086` | Violet | `#b5b1d8` | Grayish Lavender A |
| `success` | `#1a7444` | Diamine Green | `#96d1aa` | Cobalt Green |
| `onSuccess` | `#ffffff` | White | `#111314` | Black |
| `warning` | `#bc892b` | Khaki | `#fdbf68` | Cream Yellow |
| `danger` | `#802626` | Pale Burnt Lake | `#f58e84` | Coral Red |
| `onDanger` | `#ffffff` | White | `#111314` | Black |
| `track` | `#f0e6dc` | (bar tracks) | `#1b2c4a` | (bar tracks) |
| `hairline` | `#e3d3c3` | (dividers, chip borders) | `#fadabc` @ 15% | ink @ 0.15 |
| `glassTint` | `#ffffff` @ 85% | surface @ 0.85 | `#0c1c38` @ 85% | surface @ 0.85 |
| `glassEdge` | `#ffffff` @ 70% | | `#fadabc` @ 15% | |

Usage of category colours:

| Category | Swatch / fill | Ring, bar, icon | Text on `surface` |
| --- | --- | --- | --- |
| Training | `training` | `training` | `ink` (never Red Orange text) |
| Food | `foodTint` | `food` | `foodText` |
| Habits | `habits` | `habits` | `habits` |

Badge colours (solid fills; text ≥ 4.5:1 measured):

| Badge | Light fill / text | Dark fill / text |
| --- | --- | --- |
| Week N · phase name | `#1c4286` / `#ffffff` (9.7:1) | `#f3a257` / `#111314` (9.0:1) |
| Deload | `#bc892b` / `#111314` (6.0:1) | `#fdbf68` / `#111314` (11.4:1) |
| Light day | `#a84222` Brick Red / `#ffffff` (6.1:1) | `#f48067` Grenadine Pink / `#111314` (7.2:1) |
| Maintenance week | `#bb7125` / `#111314` (4.9:1) | `#eea78c` / `#111314` (9.4:1) |
| Personal best | `#1a7444` / `#ffffff` (5.8:1) | `#96d1aa` / `#111314` (10.6:1) |

Red Orange is never a badge fill or a text colour: it measures 4.34:1 with white and 4.29:1 with black.

Example (`lib/ui/theme/app_colors.dart`, shape only):

```dart
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color bg, surface, surface2, ink, muted, brand, onBrand,
      training, food, foodTint, foodText, habits,
      success, onSuccess, warning, danger, onDanger,
      track, hairline, glassTint, glassEdge;
  // badge colours: badgeWeek, onBadgeWeek, badgeDeload, ... (one pair per badge)
  static const light = AppColors(bg: Color(0xFFFDF1E6), surface: Color(0xFFFFFFFF), /* … */);
  static const dark  = AppColors(bg: Color(0xFF081428), surface: Color(0xFF0C1C38), /* … */);
  static AppColors of(BuildContext c) => Theme.of(c).extension<AppColors>()!;
  // copyWith + lerp as usual
}
```

`ColorScheme` is built by hand from these tokens (not `fromSeed`): `primary = brand`, `onPrimary = onBrand`, `surface = surface`, `surfaceContainer = surface2`, `onSurface = ink`, `onSurfaceVariant = muted`, `error = danger`, `onError = onDanger`, `outline = hairline`. `scaffoldBackgroundColor = bg`.

### Typography

| Style | Font | Size / weight / height | Use |
| --- | --- | --- | --- |
| `displayMedium` | Manrope | 45 / 700 / 1.0 | Set weight and reps, hold timer |
| `headlineSmall` | Manrope | 28 / 700 / 1.15 | Screen titles, Today date |
| `titleLarge` | Manrope | 22 / 700 / 1.2 | Next Up title, exercise name |
| `titleMedium` | Manrope | 16 / 700 / 1.3 | Card titles |
| `bodyLarge` | Roboto | 16 / 400 / 1.5 | Recipe steps, cues |
| `bodyMedium` | Roboto | 15 / 400 / 1.4 | Timeline rows, list rows |
| `labelLarge` | Roboto | 14 / 500 | Buttons, chips |
| `labelSmall` | Roboto | 11 / 500, letter-spacing 0.5 | Badges, captions; "NEXT UP" style labels use letter-spacing 1.2 and capitals |

Extra styles in `AppText`: `statValue` Manrope 18/700; `restTime` Manrope 24/700; `stepperValue` = `displayMedium`.

Every style that shows a changing number adds `fontFeatures: [FontFeature.tabularFigures()]`.

### Shape and spacing

| Token | Value |
| --- | --- |
| `radiusHero` | 20 (Next Up card, active set card, stop card) |
| `radiusCard` | 16 |
| `radiusButton` | 12 |
| `radiusChip` | 8 (chips, badges) |
| `radiusSheet` | 24 (top corners) |
| `radiusPill` | 24 (nav bar) |
| Spacing scale `AppSpace` | 4, 6, 8, 10, 12, 16, 24, 32 |
| Screen padding | 16 horizontal |
| Gap between cards | 10–12 |
| Shadows | None. Depth comes from `bg` → `surface` → `surface2`. |

### Settings added

| Key | Type | Default | Where |
| --- | --- | --- | --- |
| `glassEffects` | bool | true | Settings → Display |
| `doctorPhone` | String? | null | Settings → Health |

## Screens (components)

```
StatTile                 NextUpCard + DayProgressBar
┌──────────┐             ┌─────────────────────────────────────┐
│Protein   │             │■ NEXT UP           13:30 · in 20 min│
│84 g      │             │Lunch (tiffin)                       │
│▬▬▬▬▬░░░░ │             │2 roti · chicken curry · sabzi       │
│41 g to go│             │[ View recipe ]   [ ✓ Mark eaten ]   │
└──────────┘             └─────────────────────────────────────┘
                          ▬▬▬▬▬▬▬▬░░░░░░░░░░░░       4 of 10 done

TimelineRow (current)                    DoneGroup (collapsed)
┌─────────────────────────────────────┐  ┌─────────────────────────────────┐
│ ◉  13:30  ■ Lunch (tiffin)      now │  │ ✓ 4 done · Weigh-in, Session… ⌄ │
└─────────────────────────────────────┘  └─────────────────────────────────┘

ActiveSetCard                            RestTimerBar (glass)
┌─────────────────────────────────────┐  ▬▬▬▬▬▬▬▬▬▬░░░░░░░░░░  (3 dp, training)
│Set 2 of 3               Last: 14×10 │  ⏱ 0:56  Rest · next Set 3  [−15][+15] Skip
│ ┌─────────────────────────────────┐ │
│ │ [ − ]        16.0        [ + ]  │ │  StopCard
│ │               kg                │ │  ┌─────────────────────────────────┐
│ └─────────────────────────────────┘ │  │⛔ Stop and call your doctor      │
│ ┌─────────────────────────────────┐ │  │You logged chest pain today…     │
│ │ [ − ]         10         [ + ]  │ │  │[ Call doctor ] [I've spoken…]   │
│ │              reps               │ │  └─────────────────────────────────┘
│ └─────────────────────────────────┘ │
│ RPE  [6] [7] [✓8] [9] [10]          │  PillNavBar (glass, floating)
│ [ ✓ Log set                       ] │  ╭─────────────────────────────────╮
└─────────────────────────────────────┘  │ [▣Today]  Train  Food  Prog  More│
                                         ╰─────────────────────────────────╯
```

The HTML prototypes (`prototypes/today.html`, `prototypes/player.html`) show every component live in both themes.

## Rules

### Glass — `GlassLayer`

| Layer | Glass |
| --- | --- |
| `PillNavBar` | Yes |
| Top app bar once content is scrolled under it (scroll offset > 4 dp); transparent at offset 0 | Yes |
| `RestTimerBar` | Yes |
| Cards, Next Up, timeline, stat tiles, set cards | No |
| Bottom sheets, dialogs, snackbars | No (solid) |
| `StopCard` | Never |

- Implementation: `RepaintBoundary` → `ClipRRect`/`ClipRect` → `BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20))` → `ColoredBox(glassTint)` → child. One `BackdropFilter` per layer; never nested.
- Edge: 1 dp `glassEdge` line on the side that meets content (top for bottom bars, bottom for the app bar, all round for the pill).
- Solid fallback (`surface` at 100%, no blur) when any of: `glassEffects == false`, `MediaQuery.highContrastOf(context)`, `MediaQuery.disableAnimationsOf(context)`.
- Text and icons on glass must pass 4.5:1 / 3:1 against `glassTint` alone (they do with `ink`, `muted`, `brand`).

### Category swatch — `CategorySwatch`

8 × 8 dp square, radius 2, filled with the category colour (table above). Sits left of the item title. Replaces the Phase 2 4 dp accent stripe on `AppCard` (removed).

### Buttons — `AppButton`

| Variant | Light | Dark | Height |
| --- | --- | --- | --- |
| `primary` | `brand` fill, `onBrand` label | same tokens | 48 dp; 56 dp in the player and on full-width CTAs at the bottom of a screen |
| `secondary` | transparent, 1.5 dp `brand` border, `brand` label | same | same |
| `text` | `brand` label, no fill, min touch 48 × 48 | same | 48 dp |
| `onBrandPrimary` / `onBrandSecondary` | used only inside a `brand`-filled card: fill `onBrand` + `brand` label / 1.5 dp `onBrand` border + `onBrand` label | same | 48 dp |

Radius 12, `labelLarge`, optional leading icon 18–20 dp, gap 6. One primary per screen area. Avoid disabled buttons; if needed, 38% opacity plus a caption saying why.

### Chips

- `SelectChip` (RPE, filters, energy, quick-add amounts): height 40 dp, min width 40, touch target 48, radius 8, `labelLarge`. Unselected: `surface` fill, 1 dp `hairline` border, `ink` label. Selected: `brand` fill and border, `onBrand` label, leading "✓". Single-select groups allow tapping the selected chip again to clear it.
- `InfoChip` (inside rows: "creatine", "Skipped"): `surface2` fill (`surface` when the row itself is `surface2`), `ink` text, radius 8, `labelSmall`, padding 4 × 8. Not tappable unless a spec says so (the supplement chip is: tick → `success` fill, `onSuccess` text, "✓ creatine").

### Badges — `StatusBadge`

Labels only, never tappable. Radius 8, padding 5 × 9, `labelSmall`, solid fill per the badge table. Text label always present (never colour only).

### Stat tile — `StatTile` (replaces `RingStat`)

- `surface` card, radius 16, padding 10 × 8; whole tile is one `InkWell` (≥ 48 dp tall).
- Top to bottom, gap 4: label (`labelSmall`, `muted`) · value (`statValue`; unit in Roboto 11 `muted`, e.g. "84" + " g") · 4 dp bar (radius 2, track `track`, fill = category colour: protein `food`, steps `training`, water `habits`) · caption "N to go" (`labelSmall`, `muted`).
- Value ≥ target: label row shows a trailing "✓"; value, unit, bar and caption switch to `success`; caption reads "Target met"; bar is full.
- Number formats: protein integer g; steps `3.2k` (one decimal, drop ".0"); water up to 2 decimals, trailing zeros dropped ("1.25 L", "3 L").
- Bar width animates 400 ms `easeOutCubic`.
- Semantics label: "Protein, 84 of 125 grams, 41 to go. Double tap to add."

### Next Up card — `NextUpCard` and `DayProgressBar`

- Card: `brand` fill, `onBrand` content, radius 20, padding 16, column gap 6.
- Top row (`labelSmall`, capitals, letter-spacing 1.2): left = `CategorySwatch` (light: category colour; dark: `onBrand`) + "NEXT UP"; right = "HH:mm · <when>" where when = "now" if the slot has started, "in N min" if ≤ 90 min away, else "next".
- Title `titleLarge`, max 2 lines. Subtitle `bodyMedium`, max 2 lines, ellipsis.
- Two equal buttons (gap 8, each `Expanded`): left `onBrandSecondary`, right `onBrandPrimary` with a tick icon. Labels come from the item (02 §Next Up content).
- When nothing is left: title "All done for today", subtitle "Wind down and sleep on time.", no buttons.
- `DayProgressBar` sits directly below the card (outside it): 6 dp bar, radius 3, track `surface2`, fill `brand`, width = done / total; label "N of M done" (`labelSmall`, `muted`, tabular) at the right. Skipped items count as not done.

### Timeline — `TimelineRow`, `DoneGroup`, `TimelineCard`

- `TimelineCard`: `surface`, radius 16, clips its rows; rows separated by 1 dp `hairline`.
- `TimelineRow` (min height 52): state button (48 × 48 touch, 22 dp icon) · time (`bodyMedium`, `muted`, 42 dp column, tabular) · `CategorySwatch` · title (`bodyMedium`, 1 line, ellipsis) · optional `InfoChip`s · right meta (`labelSmall`/13 px `muted`).
- State icons: done = filled `success` circle with a `surface` tick; current = 2 dp `brand` ring with a 5 dp `brand` dot; upcoming = 1.5 dp `muted` ring; skipped = 1.5 dp dashed `muted` ring.
- Current row: `surface2` background, title weight 500, meta "now" in `brand` weight 500.
- Done rows (inside an expanded `DoneGroup`): contents at 62% opacity (apply to the children, not the row, so the swipe background never shows through); meta shows the logged value ("66.2 kg", "52 min").
- Skipped rows: title `muted`, `InfoChip` "Skipped".
- `DoneGroup`: one row in its own `surface` card (radius 16, min height 52): success tick icon · "**N done** · " + done titles joined by ", " (1 line, ellipsis) · chevron. Tap toggles expansion (250 ms size animation, chevron rotates 180°). Hidden when N = 0. Collapsed on every app start.
- Swipe applies to remaining rows only. Done rows (inside an expanded `DoneGroup`) are not swipeable; undo them with the state button.
  - Drag horizontally; vertical drags scroll. Direction locks after 8 dp of movement.
  - Right drag reveals a `success` background with "✓ Done" (`onSuccess`) at the left. Release past 40% of the row width → the row slides out and the item is marked done; snackbar "‹Title› marked done" + "Undo" for 5 s.
  - Left drag reveals `surface2` with "··· More" at the right. Release past 40% → snaps back and opens the item's action sheet (02).
  - Release below 40% → snaps back (200 ms `easeOutCubic`).
  - Haptics: `selectionClick` when crossing 40%; `mediumImpact` on done.
- State button tap toggles done/undone (no swipe needed; accessibility path).

### Stepper — `AppStepper`

- Row on a `bg`-coloured inset (radius 14, padding 6): − button · value column · + button, buttons pushed to the edges.
- Buttons 56 × 56, radius 12, `surface2` fill, `brand` icon (`Icons.remove_rounded`, `Icons.add_rounded`, 24 dp).
- Value: `stepperValue` (Manrope 45/700, tabular), min width 110 so "112.5" doesn't shift layout; unit label under it (`labelSmall`, `muted`): "kg", "reps", "reps each side".
- Weight step: dumbbell exercises → previous/next size from Settings dumbbell list; barbell → 2.5 kg; machine/cable → 2.5 kg. Reps step 1. Limits: weight 0–300 kg, reps 0–100.
- Long-press: first step on press, repeat every 150 ms after 400 ms; `selectionClick` per change.
- Barbell exercises: tapping the value opens the plate calculator (Phase 2 05 §5).
- Semantics: buttons labelled "Decrease weight" / "Increase reps" etc.; value is a live region.

### Active set card and set rows — `ActiveSetCard`, `SetRowSlim`

- `ActiveSetCard`: `surface`, 2 dp `brand` border, radius 20, padding 12, column gap 12.
  - Header: "Set 2 of 3" (+ " · each side" when `perSide`) in `labelLarge` 500 left; "Last: 14 × 10" (`muted`) right.
  - Steppers **stacked**: weight row (omitted for bodyweight exercises), then reps row.
  - RPE: `SelectChip` row 6 7 8 9 10 with leading label "RPE" (`labelSmall`, `muted`), centred. Optional. Hidden when the exercise's `rpe` is null.
  - Full-width `primary` 56 dp "✓ Log set".
  - Time-based exercises (`unit: "sec"`): the steppers and RPE are replaced by the hold timer: status line ("Target 20 s each side" → "Get ready" → "Hold · left side"), value in `displayMedium` (3-2-1 then m:ss counting down), buttons "Start hold" (primary) → "Stop" (secondary) + "✓ Done" (primary).
- `SetRowSlim` (done / pending): `surface`, radius 16, min height 48, padding 0 × 14: "Set N" (44 dp column) · value ("16 kg × 10 · RPE 7", "8 each side", "20 s each side") · trailing done tick. Done rows at 62% opacity on children; PB rows full opacity with a Personal best `StatusBadge` instead of the tick. Pending rows `muted`, showing the planned weight and "× —".

### Rest timer bar — `RestTimerBar`

- Glass layer pinned to the bottom of the exercise screen, above the system inset; the set list gets matching bottom padding so it never covers the active card.
- 3 dp progress line on the top edge: track `surface2`, fill `training`, width = remaining / total, updated each second (linear).
- Row (padding 8, 8, 14, 14): timer icon (`training`, 20 dp) · remaining time (`restTime`, m:ss, tabular) · "Rest · next Set 3" or "Next: ‹exercise›" (`labelSmall` 12, `muted`, flex, ellipsis) · "−15" and "+15" (secondary outline style, compact visual, 48 × 48 touch) · "Skip" (text).
- Slides in/out 250 ms. Timing behaviour as Phase 2 05 §4.

### Stop card — `StopCard`

- `danger` fill, `onDanger` content, radius 20, padding 14, gap 8. Never glass, never swipe-dismissible, never hidden behind or below other cards.
- Title row: `Icons.report_rounded` (24 dp) + "Stop and call your doctor" (Manrope 18/700). The title text is fixed and never changes.
- One reason line from the trigger (`bodyMedium`), e.g. "You logged chest pain during today's session. Stop training for today." The card gives no other advice.
- Buttons (equal, 48 dp, radius 12): primary-on-danger "Call doctor" (fill `onDanger`, label `danger`) → `launchUrl(Uri(scheme: 'tel', path: doctorPhone))`; if `doctorPhone` is null the label is "Add doctor's number" and it opens Settings → Health. Secondary "I've spoken to them" (1.5 dp `onDanger` border) → hides the card until local midnight and writes a `stop_card_dismissal` row (02 §Data).

### Bottom navigation — `PillNavBar`

- Floating glass pill: left/right inset 14, bottom = 12 + system bottom inset, height 60, radius 24, 1 dp `glassEdge` border all round.
- Five equal tabs: Today `Icons.calendar_today_rounded`, Train `Icons.fitness_center_rounded`, Food `Icons.restaurant_rounded`, Progress `Icons.show_chart_rounded`, More `Icons.more_horiz_rounded`.
- Active tab: solid `brand` tile 52 × 44, radius 16, `onBrand` icon (20 dp) + label 10/500. Inactive: `muted` icon + label 11/400.
- Scrollable content under it gets 84 dp + system inset of bottom padding.
- Stays visible on pushed sub-screens (00_INDEX §Navigation model). Hidden only on full-screen flows: workout player, cooking view, craving timer. Tapping a tab closes pushed screens and shows that tab's root.
- Semantics: each tab is a button with its label; the active one is marked selected.

### Snackbar and sheets

- Snackbar: floating, 16 dp side insets, 84 dp above the bottom (above the pill), radius 12, min height 48; light: `ink` fill with `#fadabc` text and Golden Yellow action; dark: `ink` (`#fadabc`) fill with `#111314` text and Deep Lyons Blue action. Duration 5 s when it has Undo, else 2.5 s.
- Bottom sheet: solid `surface`, top radius 24, drag handle 36 × 4 `hairline`, padding 16; options are 52 dp rows on `surface2`, radius 12, leading 20 dp icon.

### Component map (Phase 2 → Phase 3)

| Phase 2 | Phase 3 |
| --- | --- |
| `AppCard` with 4 dp accent stripe | `AppCard` (no stripe) + `CategorySwatch` |
| `NextUpCard` | `NextUpCard` (restyled) + new `DayProgressBar` |
| `RingStat` | `StatTile` (delete `RingStat`) |
| `Stepper` | `AppStepper` (56 dp buttons, stacked use) |
| `SetRow` | `ActiveSetCard` + `SetRowSlim` |
| `RestTimerBar` | `RestTimerBar` (glass, slim) |
| `BadgeChip` | `StatusBadge` (solid) |
| — | `SelectChip`, `InfoChip`, `AppButton`, `TimelineRow`, `DoneGroup`, `TimelineCard`, `GlassLayer`, `PillNavBar` |
| `StopCard` | `StopCard` (restyled, call button) |
| `ImageFlip`, `StepList`, `EmptyState` | Keep; restyle with tokens (radius 16, `surface`, Manrope titles) |

### Motion

Unchanged from Phase 2 08: 150 ms small changes, 250 ms cards/sheets/expansion, 400 ms bars and charts, `Curves.easeOutCubic`. Skip non-essential motion when `disableAnimations` is true (bars jump, expansion is instant, swipe still follows the finger). No animation blocks input.

### Haptics

Phase 2 08 table, plus: timeline swipe crosses 40% → `selectionClick`; swipe-done → `mediumImpact`; stepper change (including long-press repeats) → `selectionClick`.

### Accessibility

- Contrast as measured above; any new colour pair must be checked (≥ 4.5:1 text, ≥ 3:1 graphics) in both themes.
- Text scale 130%: no overflow on Today, player, recipe, shopping (widget test with `textScaler: TextScaler.linear(1.3)`). At 130% the stat tiles may wrap the caption to 2 lines; tiles keep equal heights.
- Touch targets ≥ 48 dp everywhere; 56 dp for steppers and the Log set button.
- Never colour alone (tick icons, "Skipped" chip, "Target met" text, fixed stop title).
- Every icon-only button has a tooltip / `Semantics` label.

## Out of scope

- Custom illustrations, animated mascots, confetti.
- Per-user theming or palette switching (one palette, light + dark).
- Glass on any surface not listed in §Glass.
- Tablet / landscape layouts.

## Acceptance criteria

- [ ] `AppColors.light` and `AppColors.dark` contain exactly the hex values in §Tokens; a unit test compares every token to this table.
- [ ] A unit test computes WCAG contrast for every text/background pair used by the components (including all badges) and fails below 4.5:1; graphics pairs (bars, swatches, icons) fail below 3:1.
- [ ] No `Color(0x…)` or `Colors.*` literal exists outside `lib/ui/theme/` (lint rule or grep test in CI).
- [ ] Manrope Bold renders for `headlineSmall`, `titleLarge`, `displayMedium`; its OFL licence appears on the licences screen.
- [ ] Changing numbers use tabular figures (golden test: "11:11" and "08:88" have equal widths in `restTime`).
- [ ] `GlassLayer` shows blur with `glassEffects` on, and renders solid `surface` when `glassEffects` is off, high contrast is on, or animations are disabled (widget tests for all three).
- [ ] `StatTile` switches to the met state at exactly the target value (widget test at target − 1 and target).
- [ ] `TimelineRow` swipe: 39% release snaps back; 41% right marks done and shows Undo for 5 s; Undo restores the previous state (widget test).
- [ ] `AppStepper` steps through the dumbbell list from Settings and clamps at both ends; long-press repeats every 150 ms after 400 ms (widget test with fake async).
- [ ] `ActiveSetCard` hides the RPE row when the exercise's `rpe` is null.
- [ ] `StopCard` with `doctorPhone == null` shows "Add doctor's number"; with a number it launches `tel:` (mock `url_launcher`); "I've spoken to them" writes a dismissal row and hides the card until midnight.
- [ ] `PillNavBar` content padding: the last item of a long list can be scrolled fully above the pill (widget test).
- [ ] A golden test exists for every component in `lib/ui/` in light and dark.
- [ ] At 130% text scale, Today and the exercise screen have no overflow (widget tests).
