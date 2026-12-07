# Release build (Android)

1. Create a keystore once, outside the repo, and back it up. Losing it means you can never update an installed release build:
   `keytool -genkeypair -v -keystore <safe-folder>/recomp-release.jks -alias recomp -keyalg RSA -keysize 2048 -validity 10000`
2. Create `android/key.properties` (git-ignored):
   ```
   storeFile=<absolute path to recomp-release.jks>
   storePassword=...
   keyAlias=recomp
   keyPassword=...
   ```
3. `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`.

Without `key.properties` the release build falls back to the debug key (Gradle prints a warning). Never share such a build.

**Installing over an existing build:** Android refuses an update signed with a different key. The first release-signed APK needs the debug build uninstalled first, which deletes its data. Use Settings → Export data before that. Later release builds update in place.

## Size baseline (Phase 2 budget: growth ≤ 10 MB)

Phase 1 release APK (`Recomp Phase 1.apk`, 2026-12-07): 65,319,975 bytes. Compare the Phase 2 `app-release.apk` against this.
