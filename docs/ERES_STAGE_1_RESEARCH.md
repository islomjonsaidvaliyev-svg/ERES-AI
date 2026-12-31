# ERES Stage 1 — Research Log

This is a short record of sources actually consulted while establishing the first design baseline. Third-party skills were read as references; their contents were not copied wholesale. ERES-specific rules are written for this repository.

## Flutter official documentation
- [Architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations): separate UI and data layers; View/ViewModel and repository/service responsibilities; dependency injection; immutable models; test architecture components separately.
- [Architecture guide](https://docs.flutter.dev/app-architecture/guide): MVVM structure and the role of views, view models, repositories and services.
- [Adaptive layout approach](https://docs.flutter.dev/ui/adaptive-responsive/general): abstract shared data, measure available constraints, then branch layouts.
- [Adaptive best practices](https://docs.flutter.dev/ui/adaptive-responsive/best-practices): break complex widgets down, use window constraints, avoid orientation-locked assumptions.
- [Accessibility design and styling](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling): large text, sufficient contrast and minimum touch-target guidance.
- [Flutter UI overview](https://docs.flutter.dev/ui): use base widgets for custom design systems; use Material UI where platform conventions and prebuilt controls help.
- [Flutter architectural overview](https://docs.flutter.dev/resources/architectural-overview): Flutter rendering and Impeller context.

## Community Agent Skills consulted
Source: [Quegenx/agent-skills](https://github.com/Quegenx/agent-skills)
- skills/mobile/flutter/SKILL.md — Flutter architecture, routing, testing, performance and secret-handling guidance.
- skills/mobile/flutter-ui/SKILL.md — responsive UI, theme tokens, typography and animation routes.
- skills/mobile/flutter-ux/SKILL.md — input, focus, haptics, scroll behavior and interaction polish.
- skills/web-ui/ui-animation/SKILL.md — motion principles, timing, interruptibility, reduced motion and verification.

These community skills are secondary references. Where their advice differs from Flutter's official documentation, official Flutter guidance takes precedence. Web animation recipes are principles only; implementations must use Flutter APIs and be tested on Android.

## ERES-specific application
- A shared semantic palette feeds dark and light themes.
- Real blur is reserved for stationary chrome; scrolling cards use lightweight surfaces.
- Layouts respond to window constraints rather than device labels.
- Orb animation reflects real runtime state and never invents microphone or audio activity.
- Motion is interruptible, reduced-motion aware and measured on physical Android hardware.
- Stage 1 is documentation/research; it does not claim a working UI or production performance.

## Contrast spot-check
Relative luminance and contrast ratio were calculated for selected semantic foregrounds against the theme canvas. The light brand, tertiary text and success tokens were darkened slightly to meet 4.5:1 in the checked pairs. This is not a substitute for checking every component, state and translucent surface.

## Next research before implementation
- Confirm current stable Flutter and Dart versions at Stage 2 start.
- Review the current official Flutter animation APIs and Android rendering behavior.
- Check font, icon and any Rive/Lottie asset licenses before bundling.
- Compare animation package maintenance, binary size and Android compatibility before adding a dependency.
