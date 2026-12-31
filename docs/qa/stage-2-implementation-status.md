# ERES Stage 2 implementation status

Status: implementation in progress; not production-ready and not yet device-accepted.

## Implemented in the root Flutter app
- Android-first Flutter application entry point and Material 3 responsive shell.
- Home, AI capability center, tasks placeholder, settings and diagnostics pages.
- Honest Local/Cloud routing labels; no AI provider is claimed connected.
- Persistent preferences through SharedPreferences: theme, preferred brain route, Live Island preference, response preview and voice animation.
- Native Android MethodChannel for microphone and notification permission requests, live permission snapshot, app settings and overlay settings intent.
- User-started Android foreground companion service with an ongoing notification and a stop action.
- Optional draggable, dismissible floating ERES pill when the user grants overlay special access; notification-only fallback when overlay access is denied.
- Native permission snapshot checks microphone, Android 13+ notification permission, overlay special access and whether an Accessibility service belonging to this app is enabled.
- Permission values are read from Android at runtime; they are not hardcoded as granted.
- Orb animation respects Android/Flutter reduced-motion accessibility setting.
- Widget tests for home, capability list and preference persistence.

## Native limitations that remain
- The current floating pill is only a compact status surface; expanded conversation, task progress, voice controls and rich orb states are not implemented yet.
- The foreground service uses Android's special-use type and requires policy review before any public Play distribution; actual background operation remains subject to OS and manufacturer limits.
- No MediaProjection screen capture session or stop indicator is implemented.
- No ERES AccessibilityService is declared or implemented; the app only detects whether one of its own services is enabled.
- No speech capture/playback pipeline, GigaAM, CAM++, GTCRN, OCR engine, speaker separation or wake-word engine is bundled.
- No local model runtime or cloud provider is connected.
- No contact/SMS/call-log/location/calendar integrations are declared or requested.
- No action executor can send, post, delete, purchase or deploy. These remain blocked until an approval-aware implementation exists.

## Build workflow
GitHub Actions generates the Android platform scaffold with Flutter, copies the maintained Kotlin MainActivity into the generated package, formats Dart, runs analysis and widget tests, builds a debug APK and uploads it as the `eres-debug-apk` artifact.

Local Android build commands:
```bash
flutter create --project-name eres --platforms=android --org ai.eres .
python tool/prepare_android.py
flutter pub get
dart format lib test
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
```

## Exit criteria still required
- CI is green for formatting, analyzer, widget tests and Android debug APK build.
- Install and verify on a physical Android device, including permission denial/revocation and app restart.
- Add native foreground service, notification lifecycle and actual Live Island overlay only after their Android lifecycle and consent tests exist.
- Add MediaProjection, accessibility UI assistance and audio/model engines as separate reviewed work packages.
- Verify data persistence, secure credential storage, cloud disclosure and exact-target approvals before enabling any external action.
