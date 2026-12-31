# ERES-AI

ERES is an Android-first personal AI assistant built with Flutter and Dart.

## Implemented foundation

- Flutter / Material 3 application shell.
- Animated ERES orb drawn with a Flutter custom painter.
- Home, Chat, Agents, and Settings navigation.
- Google Gemini chat integration using the `google_generative_ai` package.
- Secure on-device API-key storage using `flutter_secure_storage`.
- Local chat history persistence using `shared_preferences`.
- Recent conversation turns are sent to Gemini for contextual replies.
- Push-to-talk speech input using the Android speech recognition service.
- Text-to-speech playback for individual ERES replies.
- GitHub Actions workflow for analysis, tests, and Android APK artifact generation.

## Configure Gemini

1. Create a Gemini API key from Google's AI developer tooling.
2. Run the app and open **Settings**.
3. Paste the API key into the Gemini provider panel and save it.
4. Open **Chat** and send a message.

The key is stored on the device using Android secure storage. Do not commit API keys to Git, README files, source code, or build logs. API availability, quotas, and any charges depend on the provider account and its current terms.

## Run locally

Install the Flutter stable SDK, then run:

```bash
flutter create --platforms=android .
python3 tool/prepare_android.py
flutter pub get
flutter analyze
flutter test
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

## Current limitations

The Gemini text-chat and basic voice input/output paths are implemented in source but still need a successful build and real-device verification. Speech recognition uses the device's available speech service; supported languages and offline availability depend on Android and installed speech services. Voice capture starts only after the user taps the microphone. Always-on wake-word detection, persistent cross-session assistant memory, web search, agent tools, and Android device actions are not implemented. The current Agents screen is a UI preview, not an active autonomous agent system.

## Voice setup and privacy

The first voice version is push-to-talk: tap the microphone, speak, tap again or wait for recognition to finish, review the transcribed text, then send it yourself. The app requests microphone permission through Android when needed. Speech recognition may use an online service depending on the device's configured speech provider; avoid dictating passwords or other sensitive information. The speaker icon on an assistant reply reads that reply using the Android text-to-speech engine. Available voices and Uzbek pronunciation depend on installed system voices.

The `tool/prepare_android.py` script adds microphone permission and speech-recognition intent visibility to the generated Android manifest during local setup and CI builds.

## Project principles

- Android-first, responsive layouts.
- Clear loading, empty, and error states.
- Respect system accessibility settings and reduced motion.
- Ask for user confirmation before external actions such as sending, publishing, deleting, or changing device settings.
- Never store provider secrets in source code.

## Security

Do not commit API keys, signing keys, passwords, or personal tokens. Use secure device storage for user-supplied provider keys and GitHub Actions Secrets for CI/CD credentials.

## Background voice assistant (Android)

The Android build now prepares a native Vosk-based voice foreground service through `tool/prepare_android.py`.

- Wake phrase candidate: **“Hey ERES”** (Uzbek acoustic model; recognition still requires physical-device validation).
- First-use model download: approximately **51 MB**, downloaded once to the app's private files directory.
- Recognition: Vosk Uzbek small model, processed locally on the phone.
- Background mode: user must enable it from Settings while ERES is visible and grant microphone + notification permissions.
- Android shows an ongoing notification with a **STOP** action. The app also provides a Stop switch in Settings.
- Raw microphone audio is not saved or uploaded. Only the final recognized command is temporarily stored locally so the app can retrieve it after reopening.
- Android Force Stop, revoked permissions, battery restrictions, and some manufacturer power managers can stop the service. ERES does not bypass these controls.
- A partial wake lock is used while the user has explicitly enabled background listening; this can increase battery use.

### Current milestone boundary

This milestone implements the Android foreground service, offline Uzbek model download, wake-phrase/command recognition pipeline, and Flutter controls. It does **not yet** execute recognized commands or provide a full Gemini voice conversation while the Flutter UI is closed. Those require the next integration phase and device testing. The phrase “Hey ERES” must be validated on real devices; if the Uzbek acoustic model does not reliably recognize it, we will train or integrate a dedicated wake-word model rather than silently substituting a different phrase.

### Android generation

The CI workflow creates the Android platform directory and then runs:

```bash
python3 tool/prepare_android.py
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The Android service and activity templates live under `tool/android/`.
