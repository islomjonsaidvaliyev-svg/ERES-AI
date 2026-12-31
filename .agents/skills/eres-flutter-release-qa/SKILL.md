---
name: eres-flutter-release-qa
description: Validate ERES Flutter changes with static analysis, tests, Android build, artifact checks, and honest release reporting.
---

# ERES Flutter Release QA Skill

## Workflow
1. Run flutter pub get and flutter analyze.
2. Run flutter test; add a regression test for every bug fix.
3. Build the intended Android artifact in CI. Do not claim an APK is ready until the workflow succeeds and the artifact exists.
4. Check app version, application ID, manifest permissions, min/target SDK, signing configuration, and artifact size.
5. Verify that release builds do not contain development keys, debug logging of user content, or test-only endpoints.
6. Confirm that all user-facing controls have real callbacks; flag decorative or inert controls.
7. Test on an emulator and a physical Android device where available, especially voice permissions, background restrictions, notifications, and intents.
8. Report pass/fail per stage. Clearly separate automated checks from physical-device tests.

## Upstream references
- Flutter: https://github.com/flutter/flutter
- Flutter Local Notifications: https://github.com/MaikuB/flutter_local_notifications
- Anthropic Agent Skills format reference: https://github.com/anthropics/skills
