# 08 — Splash

Visual reference: `prototypes/phase3_prototype_splash.html`. When the prototype and this file disagree, this file wins.

## Goal

Start-up screen that hands over from Android's native splash without a jump, waits only as long as start-up takes, and owns the first-launch disclaimer and start-up failures.

## Frames

1. **Native** (Android draws it): theme `bg` with the 96 dp mark centred on the window. Light / dark from the system setting. Resources: `res/drawable/splash_mark.xml`, `res/values*/splash_colors.xml` (mirror `AppColors` bg / training / food / habits), `res/values-v31/styles.xml` for Android 12+.
2. **Flutter** (`/splash`, `SplashScreen`): the mark stays exactly where frame 1 drew it; the wordmark "Recomp" (Manrope 36) fades in below it over 150 ms.

## Rules

1. The mark is three rounded bars, Training / Food / Habits colours, 72 / 56 / 40 dp wide, 16 dp tall, 12 dp apart, in a 96 dp box.
2. Start-up = read the settings from the database, then load the plan.
3. No minimum display time: when start-up is done and the disclaimer was accepted before, `go(/today)` at once; the dashboard cross-fades in over 150 ms. Back never returns to the splash.
4. After 2 s still loading: "Loading your plan…" in `labelSmall`, `muted`, 16 dp under the wordmark.
5. First launch (disclaimer not accepted): card "BEFORE YOU START" + the disclaimer + "I understand" (primary, large). Accepting stores `disclaimer_seen` and goes to Today. Replaces the old dialog on the dashboard.
6. Plan fails to load: card "Plan couldn't load", the error (2 lines max), "Try again" (primary) and "Import plan file" (secondary; same picker as Settings, any version accepted).
7. Database fails: "Your data couldn't be opened". Not done after 10 s: "Starting took too long". Both: "Close the app and try again. If it keeps happening, restore your last export." and "Try again" only.
8. Cards: `surface`, radius 20, padding 16, 16 dp from the sides and 24 dp + bottom inset from the bottom; they slide up (250 ms) and are live regions. The warning title has an icon, so colour never carries it alone.
9. With a card shown the mark re-centres in the space above it (moves up by half of card height + 24 dp + bottom inset).
10. Disabled animations: no fade, no slide.

## Acceptance

- [x] Normal launch with the disclaimer seen goes straight to Today; the splash is not in the back stack.
- [x] First launch shows the disclaimer card; "I understand" stores it and opens Today.
- [ ] Phone: frame 1 → frame 2 shows no jump of the mark, light and dark, Android 12+ and below.
- [ ] Phone: plan / database / timeout cards in light and dark at 130% text.
