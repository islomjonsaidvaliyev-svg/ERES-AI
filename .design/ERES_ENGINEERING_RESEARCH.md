# ERES engineering references and background voice architecture

Research date: 2026-12-31

This document records public GitHub references reviewed for ERES. References are implementation guidance, not code copied wholesale. Before adopting code or model assets, check the exact file license and attribution requirements.

## Skills and engineering playbooks

- [thienqo/flutter-skills](https://github.com/thienqo/flutter-skills): 41 focused skills covering app workflow, architecture, state management, persistence, AI integration, UI, animation, accessibility, testing, performance, platform integration, background execution, notifications, and release builds. Use the workflow and verification skills before calling a feature complete.
- [ajianaz/skills-collection — flutter-ui-ux](https://github.com/ajianaz/skills-collection/tree/main/skills/flutter-ui-ux): mobile-first Flutter composition, responsive layouts, purposeful animations, theme consistency, accessibility and performance.
- [ArnavPuri/designskills — mobile-ui-design](https://github.com/ArnavPuri/designskills/tree/main/skills/mobile-ui-design): Android touch target sizing, safe areas, bottom navigation, thumb reach, gesture alternatives, and native-feeling mobile patterns.
- [WellDunDun/skills — accessibility reference](https://github.com/WellDunDun/skills/blob/main/skills/flutter-design-taste/references/ACCESSIBILITY.md): semantic labels, scalable text, target sizes, contrast, and focus order.

## Voice and Android background research

- [OpenAppCapabilityProtocol/hark](https://github.com/OpenAppCapabilityProtocol/hark): reference architecture for an Android-first Flutter voice assistant. Its README describes an on-device wake-word detector, a persistent foreground notification with a Stop action, Android VoiceInteractionService integration, and pausing wake-word detection while speech recognition is active. This is the closest architectural reference, but it targets Flutter 3.11+ and includes a broader native Android assistant/overlay system.
- [Dev-hwang/flutter_foreground_task](https://github.com/Dev-hwang/flutter_foreground_task): Android foreground-service plugin reference. A foreground service is the appropriate visible lifecycle mechanism for an explicitly enabled background voice feature.
- [m-ice/voice_keep_alive](https://github.com/m-ice/voice_keep_alive): microphone keep-alive plugin reference. Its GitHub README and package page should be checked for platform behavior and lifecycle limitations before adoption.
- [wake_word_flutter](https://pub.dev/packages/wake_word_flutter): on-device streaming wake-word package for Flutter. It requires a compatible trained TFLite keyword classifier; it does not magically provide a trained “Hey ERES” model.
- [Daeon97/always_listening](https://github.com/Daeon97/always_listening): proof-of-concept background microphone repository. Its own README says it is unfinished; do not use as a production foundation.
- [mohamedatef90/callout](https://github.com/mohamedatef90/callout): demonstrates foreground-service recording and highlights the need for physical-device tests, privacy controls, and lifecycle handling.

## Local data and storage

- [isar/isar](https://github.com/isar/isar): local object database option. Its repository warns that Isar v4 is not production-ready; do not adopt v4 for ERES without a separate stability review.
- [Flutter database selection guide](https://docs.flutter.dev/data-and-backend/persistence/choose-a-database): use SharedPreferences for small preferences, and consider SQLite/Drift or a stable object database for structured conversation history and searchable memory.

## ERES background voice requirements

1. Background listening is OFF by default and starts only after a clear opt-in action inside ERES.
2. Android must show an ongoing foreground-service notification while the microphone is active. The notification must identify ERES as listening and provide a Stop action.
3. A visible in-app status and an easy Stop control must be available. Do not hide microphone use.
4. Wake-word inference should be on-device. Raw ambient audio must not be uploaded or stored by the wake-word detector.
5. Wake-word detection and speech-to-text must not compete for the microphone: pause wake-word detection during command capture and resume only after the command session ends.
6. Do not automatically execute sensitive actions from speech. Ask for confirmation before sending messages, publishing, deleting data, changing security settings, or making purchases.
7. Explicitly explain that swiping ERES away from Recents is different from Force Stop. Android may stop or restrict services due to Force Stop, battery management, permissions, or manufacturer-specific policies. ERES must never promise that listening survives Force Stop or every reboot.
8. Provide controls to pause listening, stop the service, revoke microphone permission, and clear any locally retained voice-command history.
9. Measure battery and thermal impact on real devices. Do not claim all-day listening until tested.
10. Test with screen locked, app backgrounded, notification Stop, permission denied/revoked, low battery, reboot, Force Stop, and speech service unavailable.

## Planned implementation sequence

- A. Android platform foundation: generate and check in a stable Android project scaffold; review target SDK and foreground-service type requirements.
- B. Explicit foreground service: notification channel, persistent notification, Start/Stop actions, microphone permission and lifecycle.
- C. Wake-word engine: select a maintained on-device runtime and obtain/train a “Hey ERES” model with clear model licensing; verify CPU/RAM/battery performance.
- D. Speech session orchestration: suspend wake-word engine during speech recognition, route transcription to the existing ERES chat, and resume only on a valid state transition.
- E. User controls: background listening toggle, active indicator, privacy explanation, notification controls, and startup recovery behavior.
- F. Tests: Dart unit/widget tests, Android native tests where practical, GitHub Actions build, then physical-device tests.

## Important scope boundary

“App closed” means ERES moved to the background or swiped from Recents while its user-started foreground service remains allowed to run. It does not mean hidden microphone capture, bypassing Android's Force Stop, or silently restarting after the operating system has stopped the app.

## Additional Siri-style assistant references reviewed (2026-12-31)

- [Wasilewsk/siri-droid](https://github.com/Wasilewsk/siri-droid): Android-native Siri-style assistant. Its public README documents an on-device Vosk wake-phrase grammar, offline speech capture, Android TextToSpeech, and a user-started foreground service. Its implementation separates the microphone audio loop, Vosk recognizer, model downloader, and service lifecycle. This is useful as a second architecture reference, not code to copy without reviewing the full license and dependency tree.
- [SiriDroid VoskEngine.kt](https://github.com/Wasilewsk/siri-droid/blob/master/app/src/main/java/com/siridroid/speech/VoskEngine.kt): shows why wake-phrase detection and full command recognition should use separate recognizer modes and why native recognizer operations need serialized access.
- [SiriDroid AssistantService.kt](https://github.com/Wasilewsk/siri-droid/blob/master/app/src/main/java/com/siridroid/service/AssistantService.kt): reference for an explicit microphone foreground service, ongoing notification, start/stop actions, and command session lifecycle.
- [msnilsen/openwakeword-android](https://github.com/msnilsen/openwakeword-android): Kotlin Android port of openWakeWord using ONNX Runtime. It includes some built-in phrases (for example “Hey Jarvis”), but those are not “Hey ERES”; a separate compatible trained model is required.
- [Hark WakeWordService.kt](https://github.com/OpenAppCapabilityProtocol/hark/blob/main/android/app/src/main/kotlin/com/oacp/hark/WakeWordService.kt), [WakeWordDetector.kt](https://github.com/OpenAppCapabilityProtocol/hark/blob/main/packages/hark_platform/android/src/main/kotlin/com/oacp/hark_platform/WakeWordDetector.kt), and [Android manifest](https://github.com/OpenAppCapabilityProtocol/hark/blob/main/android/app/src/main/AndroidManifest.xml): concrete examples of notification Stop, microphone foreground-service type, ONNX detector lifecycle, and mic release before speech-to-text.

## ERES implementation decision

ERES will keep its existing Flutter UI and Gemini chat, and use a small Android-native bridge for the long-running microphone/wake-word layer. The first candidate detector is on-device openWakeWord/ONNX because it avoids a continuous cloud speech request and can use a compact custom wake-word classifier. Vosk remains a fallback to evaluate if custom wake-word training or model compatibility becomes a blocker. Do not substitute a “Hey Jarvis” or “Hey Hark” model and label it “Hey ERES”.

The native service must have explicit Start/Stop commands from the visible app, a persistent notification with Stop, microphone foreground-service declarations, and an Android method/event channel to Flutter. The wake-word model must be paused/released before speech recognition captures a command, then resumed only after command capture/TTS has completed. The existing VoiceService remains the short-session STT/TTS layer until this orchestration is verified.

## Delivery gates (no feature is marked complete before all applicable gates pass)

- [ ] Android manifest and Gradle configuration generated consistently in local setup and CI.
- [ ] User opt-in and microphone/notification permissions handled with clear denial states.
- [ ] Foreground service starts only from an allowed, visible user action; notification Stop reliably releases the microphone.
- [ ] Real on-device wake-word model for “Hey ERES” included with a documented license and checksum.
- [ ] Wake-word detection works with the screen locked and app swiped from Recents, while the service is allowed by Android.
- [ ] Force Stop stops the feature; no attempt is made to bypass this system behavior.
- [ ] STT, wake-word detection, and TTS do not fight for the microphone; repeated sessions do not leak AudioRecord/native resources.
- [ ] Sensitive phone actions require explicit confirmation and use Android-supported intents/APIs.
- [ ] Physical-device battery, thermal, false-trigger, and Uzbek command recognition tests recorded.
- [ ] GitHub Actions analysis, unit tests, and release APK build all pass; a generated artifact alone is not proof that runtime behavior works.
