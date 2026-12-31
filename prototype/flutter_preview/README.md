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


## AI Capability Center preview

The Home screen now opens an AI Capability Center preview containing the ten requested voice/AI capabilities and Live Island display preferences. It includes illustrative initial counts (3 ready, 5 setup required, 2 off) based on the supplied example only.

Important: these are preview states, not detected device states. Microphone, Accessibility, MediaProjection, notification, overlay, model files, GigaAM, CAM++, GTCRN, OCR, and cloud provider integrations are not connected by this UI-only prototype. Do not treat a displayed status as a real permission grant or successful model health check.

The expanded Live Island settings preview includes enable/disable, expanded panel, response preview, voice animation, ongoing notification, and position controls. This prototype's overlay/foreground-service behavior is still a separate design preview; the root Stage 2 Flutter app now contains a native Android companion service and basic floating status pill.
