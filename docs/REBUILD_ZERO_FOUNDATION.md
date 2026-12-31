# ERES — Zero-based rebuild foundation

Date: 2026-12-31  
Branch: `rebuild/eres-zero-foundation`  
Base: `main`  
Status: Eight-stage rebuild in progress

## Why a separate rebuild branch

The existing application has accumulated many feature screens and platform integrations. This branch starts a clean app entry point and a new feature-first structure without deleting or rewriting the existing main branch, PR #20, PR #21, or PR #22.

The old implementation remains recoverable from `main` and Git history. No feature is called complete until its real service, UI state, failure handling, and tests are connected.

## Product constraints

- Android-first Flutter app; Uzbek Latin is the primary interface language.
- Arctic Blue identity, matte graphite surfaces, restrained frosted-glass use.
- Light and dark themes follow Android system setting by default.
- Home is a customizable workspace.
- ERES Core is an abstract visual identity, never a human mascot.
- AI provider selection is explicit; no silent Local-to-Cloud fallback.
- Local-first memory and transparent cloud data handling.
- Push-to-talk first; background microphone is opt-in and must follow Android foreground-service policy.
- Sensitive external/device actions require user confirmation.
- No fake connected/online/recording/working statuses.

## Architecture decisions

Follow Flutter's recommended layered architecture:
- **Presentation:** feature screens, reusable widgets and view models/state holders.
- **Domain:** add use cases only when cross-feature or complex business rules justify them.
- **Data:** repositories as sources of truth; services wrap APIs, storage and platform channels.
- **Dependency injection:** explicit composition at app startup; avoid global mutable service locators.
- **Navigation:** one adaptive shell; preserve Android back behavior and window-size adaptation.
- **Testing:** unit tests for repositories/view models, widget tests for screens/navigation, integration tests for platform flows.

Do not introduce state, storage or animation packages without a documented need and compatibility/license review.

## Skills and references

Project skills reviewed for this phase include:
- `eres-ui-design`, `eres-ui-color-system`, `eres-ui-animation`, `eres-ui-motion`
- `eres-ui-accessibility`, `eres-ui-layout`, `eres-ui-navigation`, `eres-ui-performance`
- `eres-ui-micro-interactions`, `eres-ui-feedback-states`, `eres-ui-buttons`, `eres-ui-typography`
- `eres-ui-visual-qa`, `eres-android-security`, `eres-flutter-release-qa`, `eres-ai-integration`
- `eres-zero-rebuild`

Official references:
- https://docs.flutter.dev/app-architecture/recommendations
- https://docs.flutter.dev/app-architecture/guide
- https://docs.flutter.dev/ui/animations
- https://docs.flutter.dev/ui/adaptive-responsive
- https://developer.android.com/topic/architecture
- https://developer.android.com/privacy-and-security/security-best-practices
- https://developer.android.com/develop/background-work/services/fgs/service-types

External references reviewed for broad inspiration only: dashboard_reborn (MIT), TDesign Flutter (MIT), FlareLine and liqkit_ui. No third-party source code, screenshots, fonts or binary assets were copied into the app.

## Current foundation

- Flutter app bootstrap and Material 3 root.
- Paired Arctic Blue / restrained Lavender light and dark themes.
- Shared typography, button, navigation and motion tokens.
- Adaptive bottom navigation / navigation rail.
- Home screen with ERES Core identity, honest idle/microphone status, Chat route and clearly marked future-module previews.
- Reduced-motion-aware orb and entrance motion, page transitions and press feedback.
- Widget tests for themes, Home, navigation, Core semantics and reduced motion.
- No new runtime dependency or Android permission added in the foundation stage.

## Eight-stage delivery plan

The detailed acceptance criteria are maintained in [ERES_8_PHASE_ROADMAP.md](ERES_8_PHASE_ROADMAP.md).

1. Creative Design & Design System.
2. App Architecture & Foundation.
3. Main UI & Navigation.
4. Motion & Interaction System.
5. Functional Systems.
6. Integration & Product Polish.
7. Full Testing & QA.
8. APK Build & Release Artifact.

Stages 7 and 8 are intentionally separate: test/QA must pass before the release APK build is considered complete.

## Current verification status

- Latest known CI format check: passed.
- Latest known Flutter Analyze: passed with informational deprecation/const notices.
- Latest known widget tests: failed; test regressions are being corrected.
- Release APK build: skipped because the test step failed.
- Security audit: passed on the latest checked run.
- Physical Android screenshot/device QA: not yet verified.

## Completion reporting

Every stage must list the actual skills and references read, changed files, dependency changes, automated test/build results, visual/device checks, and remaining limitations. "Implemented" is not the same as "verified".
