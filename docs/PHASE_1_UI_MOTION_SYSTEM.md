# ERES Phase 1 — UI foundation and motion system

Date: 2026-12-31  
Branch: `rebuild/eres-zero-foundation`

## Design brief

Build an Android-first assistant interface, not a generic admin dashboard. The visual identity is Arctic Blue with cool graphite surfaces and restrained lavender as a secondary note. The ERES Core is an abstract light-form identity; it is not a character or an indicator of microphone/network/AI activity.

## Template and component research

The following public projects were reviewed as visual/component references:

| Reference | What was useful | Decision |
|---|---|---|
| [dashboard_reborn](https://github.com/urmilshroff/dashboard_reborn) — MIT | Flutter screen composition, motion examples, gradients and card treatment | Adapted only as broad inspiration; admin/dashboard layout not copied |
| [TDesign Flutter](https://github.com/Tencent/tdesign-flutter) — MIT | Component consistency, theming approach, cross-platform Flutter widgets | Not added as dependency; ERES uses its own Material 3 token system |
| [FlareLine](https://github.com/FlutterFlareLine/FlareLine) | Dashboard structure and component inventory | Web/admin-oriented; not used as a mobile foundation |
| [liqkit_ui](https://github.com/ahmedomar365/liqkit_ui) | Liquid-glass component ideas and catalogue structure | Not adopted; no dependency or assets copied |
| [Flutter official animation docs](https://docs.flutter.dev/ui/animations) | Explicit/implicit animations, transitions, staggered motion | Primary implementation guidance |

No third-party code, screenshots, fonts, or binary assets were copied into the ERES app. The current implementation uses Flutter SDK widgets only, so no new package license or dependency risk is introduced.

## ERES adaptation decisions

- Keep the existing Arctic Blue identity; add a restrained lavender secondary accent for depth.
- Use graphite/blue-grey dark surfaces rather than pure black.
- Use a single Core visual with a quiet idle pulse; avoid multiple animated decorative elements.
- Use one prominent Chat action, not a grid of fake/placeholder buttons.
- Display upcoming modules as explicitly non-interactive previews marked "Keyingi bosqich".
- Keep Settings reachable and connected to the actual navigation destination.
- Preserve Android-native navigation patterns and adapt to wide layouts.
- Use real Uzbek Latin copy and a clear statement that microphone and AI requests are inactive in the idle state.

## Implemented design system

- Semantic paired light/dark palette.
- Shared Material 3 typography scale.
- Shared button dimensions, corner radii, navigation colors, and status roles.
- Shared motion durations and curves in `EresMotion`.
- Responsive content width with a maximum reading width on wide screens.
- Minimum 48dp interactive controls, semantic labels and tooltips.
- System theme mode by default.

## Motion inventory

| Element | Animation | Trigger | State meaning | Reduced motion |
|---|---|---|---|---|
| Home content | Fade + small vertical slide, staggered | First screen mount | Content entrance only | Immediate render |
| Core orb | 3.6s gentle scale/halo breathing | Idle visual | Identity only; not listening | Static orb |
| Main navigation | Fade + small horizontal slide | Destination change | Page continuity | Instant switch |
| Theme | Material theme interpolation | System light/dark change | Appearance change | Flutter platform behavior |
| Chat launch card | Ink response + 0.985 scale press feedback | Touch down/up | Press acknowledgement | Static scale + ink response |

### Motion constraints

- No animation delays a user action.
- The Core pulse must never imply that a microphone or model is active.
- Controllers are owned by their widgets and disposed with widget lifecycle.
- Continuous animation is limited to one small Core region.
- The Home entrance uses one controller for staggered children.
- Android's reduced-animation preference is read for custom animation paths.

## Phase 1 test coverage

- Paired Material 3 themes.
- Home screen content and idle Core semantics.
- Home-to-Chat destination navigation.
- Home-to-Settings destination navigation.
- Reduced-motion rendering for the Core visual.
- Five primary navigation destinations.

## Still required before Phase 1 is declared complete

- Flutter format/analyze/test results from GitHub Actions.
- Successful Android release APK build and artifact check.
- Screenshots from compact and wide layouts.
- Light/dark, larger text, and accessibility visual review.
- Physical Android device inspection for animation smoothness and battery behavior.

A source change or successful compile alone is not visual QA. Do not claim these final gates until the CI results and screenshots have been checked.
