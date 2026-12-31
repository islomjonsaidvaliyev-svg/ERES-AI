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

The Gemini text-chat path is implemented but still needs a successful build and real-device verification. Voice input/output, wake-word detection, persistent cross-session assistant memory, web search, agent tools, and Android device actions are not implemented yet. The current Agents screen is a UI preview, not an active autonomous agent system.

## Project principles

- Android-first, responsive layouts.
- Clear loading, empty, and error states.
- Respect system accessibility settings and reduced motion.
- Ask for user confirmation before external actions such as sending, publishing, deleting, or changing device settings.
- Never store provider secrets in source code.

## Security

Do not commit API keys, signing keys, passwords, or personal tokens. Use secure device storage for user-supplied provider keys and GitHub Actions Secrets for CI/CD credentials.
