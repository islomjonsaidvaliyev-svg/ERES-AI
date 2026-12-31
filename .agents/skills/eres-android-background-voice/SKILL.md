---
name: eres-android-background-voice
description: Implement and verify Android microphone foreground service and offline ERES wake-word lifecycle.
---
# ERES Android Background Voice
- Treat background microphone use as an Android platform contract, not a Dart timer.
- Verify target SDK, foreground-service type, microphone permission, notification permission, service declaration, and start restrictions against current Android requirements.
- Start only from an explicit user action while platform policy permits it; do not bypass Force Stop or OS privacy controls.
- Show an ongoing notification that clearly identifies microphone use and provides a working Stop action.
- Ensure Stop releases AudioRecord/Vosk resources, wake locks, callbacks, and foreground notification.
- Keep model files in app-private storage and verify model license and integrity before use.
- Handle service recreation, permission revocation, process death, battery restrictions, and OEM-specific behavior honestly.
- Test on a physical Android device before claiming reliable background wake-word operation.
- Never claim wake-word recognition works continuously unless device-level lifecycle tests prove it.
