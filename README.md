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
