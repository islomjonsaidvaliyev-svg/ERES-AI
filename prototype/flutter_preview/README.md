# ERES Stage 1 — Flutter visual preview

This is an isolated design-review package, not the production app architecture and not a Stage 2 completion claim.

## Verification
The repository workflow runs formatting, static analysis, and widget tests on changes to this preview package.

## Run
```sh
cd prototype/flutter_preview
flutter pub get
flutter run
flutter test
flutter analyze
```

## Included
- Phone-first Home hierarchy and adaptive two-column widget preview.
- Light/dark theme switch.
- Local/Cloud selector with explicit cloud-data warning.
- Eight Orb visual states with state labels.
- Idle breathing / orbit motion and reduced-motion static fallback.
- Demo-only composer and state controls. No microphone, model, network, or device-control implementation is connected.

## Review limitations
The Listening/Speaking states are visual previews only; they are not connected to audio streams. The Thinking state is indeterminate and does not claim real inference. Run tests and inspect on physical Android devices before acceptance.
