# ERES — Zero-based rebuild foundation

Date: 2026-12-31  
Branch: `rebuild/eres-zero-foundation`  
Base: `main`  
Status: Phase 1 implementation in progress

## Why a separate rebuild branch

The existing application has accumulated many feature screens and platform integrations. PR #22 adds a theme layer but does not replace the legacy screen architecture. This branch starts a clean app entry point and a new feature-first structure without deleting or rewriting the existing main branch, PR #20, PR #21, or PR #22.

The old implementation remains recoverable from `main` and Git history. The rebuild is intentionally staged: no feature is called complete until its real service, UI state, failure handling, and tests are connected.

## Product constraints

- Android-first Flutter app; Uzbek Latin is the primary interface language.
- Arctic Blue identity, matte graphite surfaces, restrained frosted-glass use.
- Light and dark themes follow Android system setting by default.
- Home is a customizable workspace in a later phase.
- ERES Core is an abstract visual identity, never a human mascot.
- AI provider selection is explicit; no silent Local-to-Cloud fallback.
- Local-first memory and transparent cloud data handling.
- Push-to-talk first; background microphone is opt-in and must follow Android foreground-service policy.
- Sensitive external/device actions require user confirmation.
- No fake connected/online/recording/working statuses.

## Architecture decisions

Follow Flutter's current recommended layered architecture:

- **Presentation:** feature screens, small reusable widgets, and view models/state holders.
- **Domain:** only add use cases when cross-feature or complex business rules justify them.
- **Data:** repositories as the source of truth; services wrap APIs, storage, and platform channels.
- **Dependency injection:** explicit composition at app startup; avoid global mutable service access.
- **Navigation:** one adaptive shell; preserve Android back behavior and window-size adaptation.
- **Testing:** unit tests for repositories/view models, widget tests for screens and navigation, integration tests for real platform flows.

Do not introduce Riverpod, Bloc, GetX, Isar, Drift, or animation packages without a documented need and compatibility/license review. The first foundation uses Flutter SDK primitives only.

## Skills actually reviewed

Project skills read from `.agents/skills/*/SKILL.md` on main:

- `eres-ui-design`
- `eres-ui-color-system`
- `eres-ui-animation`
- `eres-ui-motion`
- `eres-ui-accessibility`
- `eres-ui-layout`
- `eres-ui-navigation`
- `eres-ui-performance`
- `eres-ui-micro-interactions`
- `eres-ui-feedback-states`
- `eres-ui-buttons`
- `eres-ui-typography`
- `eres-ui-visual-qa`
- `eres-android-security`
- `eres-flutter-release-qa`
- `eres-ai-integration`
- `eres-zero-rebuild`

The design, micro-interaction, accessibility, navigation, typography, and visual-QA skills were read directly before the Home/motion implementation.

The project skills are guidance authored for ERES. No source code or binary assets were copied from the external projects below.

## External and official research

- Flutter architecture recommendations: https://docs.flutter.dev/app-architecture/recommendations
- Flutter architecture guide: https://docs.flutter.dev/app-architecture/guide
- Flutter animations: https://docs.flutter.dev/ui/animations
- Flutter adaptive/responsive design: https://docs.flutter.dev/ui/adaptive-responsive
- Android architecture guide: https://developer.android.com/topic/architecture
- Android security best practices: https://developer.android.com/privacy-and-security/security-best-practices
- Android microphone foreground-service type and restrictions: https://developer.android.com/develop/background-work/services/fgs/service-types
- Flutter Agent Skills architecture guide: https://github.com/flutter/agent-plugins/blob/main/skills/flutter-apply-architecture-best-practices/SKILL.md

The architecture sources converge on clear UI/data separation, repositories as the data source of truth, unidirectional state flow, adaptive layouts, testable boundaries, and explicit lifecycle/permission constraints. The Flutter team recommends MVVM-style views/view models with repositories and services; the domain layer remains optional and should only be added when complexity warrants it. The Flutter Authors' `flutter-apply-architecture-best-practices` Agent Skill was read from `flutter/agent-plugins`; its repository license is BSD-3-Clause. Its layer boundaries and feature workflow informed this rebuild, but no third-party source code was copied.

## Current foundation implementation

- Replaced the root entry point with a small app bootstrap.
- Added a dedicated Material 3 app root with paired light/dark themes.
- Added paired semantic Arctic Blue / restrained Lavender light and dark tokens, typography, button, and navigation themes.
- Added shared motion tokens, a reduced-motion-aware staggered entrance, and a low-amplitude idle Core pulse.
- Added a responsive Home composition with a real Chat navigation action and visibly future-stage module previews.
- Added animated page transitions and an accessible settings entry point.
- Added widget tests for Home, Chat navigation, Settings navigation, Core semantics, and reduced-motion rendering.
- No new runtime dependency or Android permission added.

## Phase 1 acceptance

- [ ] Flutter format passes.
- [ ] Flutter analyze passes.
- [ ] Flutter tests pass.
- [ ] Android release APK builds.
- [ ] CI artifacts are available and downloadable.
- [ ] Small-screen and large-screen screenshots reviewed.
- [ ] Light/dark and text scaling reviewed.
- [ ] Physical-device testing reported separately from CI.

### Phase 1 motion inventory

| Element | Motion | Trigger | Reduced-motion behavior |
|---|---|---|---|
| Home sections | Fade + short upward slide, staggered | First Home mount | Immediate visible state |
| ERES Core | Low-amplitude scale and halo breath | Idle state only | Static orb |
| Navigation pages | Fade + slight horizontal shift | Destination selection | Instant page change |
| System theme | Material theme interpolation | Android theme changes | Flutter/platform behavior |
| Buttons/cards | Material ink/ripple feedback | User press | No custom movement |

The Core pulse is explicitly an idle visual identity; it does not indicate microphone, network, or AI activity.

## Roadmap

1. Foundation and app shell.
2. Home workspace, adaptive navigation, module layout persistence.
3. ERES Core state machine and motion system.
4. AI Brain provider abstraction and connection/security controls.
5. Voice lifecycle, speech input/output and opt-in background operation.
6. Memory and files with local-first storage and export/delete.
7. Android actions, permissions, approval gates and diagnostics.
8. End-to-end integration, security review, visual QA and release packaging.

## Completion reporting

Every phase must list the actual skills and references read, changed files, dependency changes, automated test/build results, visual/device checks, and remaining limitations. "Implemented" is not the same as "verified".
