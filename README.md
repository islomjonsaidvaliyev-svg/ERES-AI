# ERES-AI

**ERES** is an Android-first personal AI assistant built with Flutter and Dart.

## Current foundation

- Native Flutter / Material 3 application structure.
- Animated ERES orb using Flutter animation controllers and a custom painter.
- Light, airy visual system with responsive mobile layouts.
- Home, Chat, Agents, and Settings navigation.
- Local chat composer preview (no AI provider is connected yet).
- GitHub Actions workflow for Flutter analysis and tests.

## Run locally

Install the Flutter stable SDK, then:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

To build an Android APK:

```bash
flutter build apk --release
```

## Project status

This repository contains the initial runnable UI foundation. AI inference, persistent memory, speech recognition, text-to-speech, wake-word detection, web search, and Android automation still require implementation and device testing. The interface does not claim these integrations are active until they are connected.

## Security

Do not commit API keys, signing keys, passwords, or personal tokens. Use local environment configuration for development and GitHub Actions Secrets for CI/CD credentials.
