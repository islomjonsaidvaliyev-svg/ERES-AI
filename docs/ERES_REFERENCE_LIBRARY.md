# ERES Reference Library

Research date: 2026-12-31. Re-check package versions and Android platform rules before implementation; links are references, not permission to copy code/assets.

## Official engineering sources

| Source | What ERES uses it for | Decision |
|---|---|---|
| [Flutter app architecture](https://docs.flutter.dev/app-architecture) | Separation of UI/data, MVVM, repositories, services, dependency injection | Primary architecture baseline |
| [Flutter architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations) | Strong recommendations, immutable models, unidirectional data flow, go_router, testing | Primary checklist; adapt to current app |
| [Flutter accessibility](https://docs.flutter.dev/ui/accessibility) | Semantics, TalkBack, contrast, touch targets, text scaling | Release gate |
| [Flutter implicit animations](https://docs.flutter.dev/ui/animations/implicit-animations) | Native animation primitives without unnecessary controllers | Preferred for simple transitions |
| [Flutter performance best practices](https://docs.flutter.dev/perf/best-practices) | Avoid expensive rebuilds and layout/paint work | Performance gate |
| [Flutter rendering performance](https://docs.flutter.dev/perf/rendering-performance) | Profile builds and rendering measurements | Measure in profile/release mode |
| [Android intents](https://developer.android.com/guide/components/intents-filters) | Dialer, SMS draft, calendar, alarm, app launch | Prefer system-owned UI |
| [Android foreground service types](https://developer.android.com/develop/background-work/services/fgs/service-types) | Visible microphone service behavior | Required before background voice changes |
| [Android exact alarms](https://developer.android.com/develop/background-work/services/alarms) | Reminder scheduling limits | Re-check current target SDK behavior |

## Flutter code examples

| Repository | License/status | Useful patterns | ERES decision |
|---|---|---|---|
| [bizz84/flutter_animations_gallery](https://github.com/bizz84/flutter_animations_gallery) | MIT per repository README | Implicit/explicit animations, animated ring, adaptive navigation, Riverpod example | Study patterns; do not import entire demo app |
| [Flutter Compass sample](https://github.com/flutter/samples/tree/main/compass_app) | Flutter samples repository | Production-style feature structure and architecture | Reference for feature boundaries |
| [Very Good CLI](https://github.com/VeryGoodOpenSource/very_good_cli) | Open source; check version/license before use | Consistent Flutter project conventions and test setup | Optional scaffolding reference |

## Design and agent-skill references

| Source | License | Useful idea | ERES adaptation |
|---|---|---|---|
| [Surajmaurya1/anti-slop-ui](https://github.com/Surajmaurya1/anti-slop-ui) | MIT | Product-specific visual decisions, reference analysis, design tokens, visual diff discipline | Adapted into `eres-anti-slop-design`; preserve ERES identity and functionality |
| [thakur698/universal-ui-skills](https://github.com/thakur698/universal-ui-skills) | MIT | Tool discovery, reference-first pipeline, visual critic, preflight, design memory | Adapted into ERES-specific research and preflight skills; ignore web-only rules that conflict with native Android UX |
| [RubenGlez/mobile-design](https://github.com/RubenGlez/mobile-design) | MIT | Mobile constraints, states, design dials, accessibility, localization, Android conventions | Adapted into `eres-mobile-product-design` |
| [thienqo/flutter-skills](https://github.com/thienqo/flutter-skills) | Check upstream license and skill-by-skill terms | Flutter workflow, architecture, persistence, AI, platform integration, tests | Research reference only until license/version audit |
| [ajianaz/skills-collection](https://github.com/ajianaz/skills-collection) | Check exact upstream license | Flutter UI/UX workflows | Research reference only |

## Voice and local data references already documented

See:
- `.design/ERES_ENGINEERING_RESEARCH.md` for Hark, SiriDroid, Vosk, openWakeWord, and foreground-service research.
- `.design/ERES_FREE_OPEN_SOURCE_TOOLKIT.md` for speech-to-text, TTS, permissions, secure storage, reminders, and Android intent boundaries.

Important: source-code licenses and model/voice asset licenses are separate. A permissively licensed Android wrapper does not automatically permit bundling every model it can load.

## Adoption checklist

Before adding any reference dependency:
- [ ] Repository is maintained and the target branch/tag is known.
- [ ] License and transitive dependency licenses are reviewed.
- [ ] Android min/target SDK and Flutter/Dart compatibility are checked.
- [ ] Privacy, permissions, network behavior, and binary/model size are understood.
- [ ] A minimal proof of concept compiles.
- [ ] Tests cover the intended behavior and failure paths.
- [ ] ERES-specific attribution and license notices are preserved.

## What not to copy

- Do not copy screenshots, proprietary icons, logos, fonts, or model assets without permission.
- Do not import a complete demo app to get one animation.
- Do not apply universal UI rules blindly: pill controls, cards, glass, and media are context-dependent.
- Do not claim a third-party benchmark proves ERES quality.
