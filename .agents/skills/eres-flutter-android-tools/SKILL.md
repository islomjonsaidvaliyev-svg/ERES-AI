---
name: eres-flutter-android-tools
description: Add or maintain safe Android device actions in ERES using Flutter plugins and Android intents/platform channels.
---

# ERES Flutter Android Tools Skill

## Mission
Implement useful, user-initiated Android actions in ERES. Prefer Android system UI and maintained Flutter plugins over hidden APIs or privileged access.

## Workflow
1. Check whether an action can be handled by an Android intent before adding a native bridge.
2. Keep platform-channel method names, argument types, return values, and error codes documented and consistent between Dart and Kotlin.
3. Validate every incoming argument on the Android side; reject empty or malformed values.
4. Request permissions just in time, only when the user invokes the feature. Handle denied and permanently denied states.
5. For calls, open the dialer; for SMS, prepare an editable draft; for calendar/alarm, open the system confirmation UI. Never silently send or place calls.
6. Ensure all async UI paths check context.mounted before using BuildContext.
7. Add unit/widget tests for command parsing and tests for platform-channel success/error paths.
8. Document Android version and OEM limitations.

## Candidate tools
- flutter_local_notifications for local reminders and notification display.
- permission_handler for runtime permissions.
- speech_to_text and flutter_tts for foreground voice interaction.
- Android intents for dialer, SMS composer, alarm clock, calendar, browser, and app launch.

## Upstream references
- Flutter Local Notifications: https://github.com/MaikuB/flutter_local_notifications
- permission_handler: https://github.com/Baseflow/flutter-permission-handler
- speech_to_text: https://github.com/csdcorp/speech_to_text
- flutter_tts: https://github.com/dlutton/flutter_tts
