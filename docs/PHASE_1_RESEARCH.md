# ERES Phase 1 — Skills and engineering research

Research date: 2026-12-31
Scope: product foundation, mobile design system, Flutter architecture, accessibility, animation policy, and quality gates.

## Existing ERES skills read

The following project skills were inspected from `.agents/skills/` before Phase 1 work:

- `eres-ui-design` — visual direction, screen composition, semantic tokens and product identity.
- `eres-ui-color-system` — paired light/dark semantic palettes and contrast.
- `eres-ui-typography` — type hierarchy, Uzbek Latin copy and scalable text.
- `eres-ui-layout` — responsive constraints, safe areas, spacing and touch targets.
- `eres-ui-navigation` — Android navigation and back behavior.
- `eres-ui-animation` and `eres-ui-motion` — purposeful motion, lifecycle ownership and reduced motion.
- `eres-ui-micro-interactions`, `eres-ui-buttons`, `eres-ui-inputs-composer`, `eres-ui-feedback-states` — stateful interaction feedback.
- `eres-ui-accessibility` and `eres-ui-visual-qa` — semantics, contrast, screenshot review and honest validation.
- `eres-ui-performance` — profile-mode measurement, rebuild scope, battery and memory.
- `eres-ai-integration`, `eres-android-permissions`, `eres-android-security`, and `eres-flutter-release-qa` — provider boundaries, permissions, security and evidence-based release checks.

## External Agent Skills reviewed

### RubenGlez/mobile-design — MIT
Repository: https://github.com/RubenGlez/mobile-design
Files reviewed: `SKILL.md`, `references/design-process.md`, `references/motion-haptics.md`, `references/platform-android.md`, `references/accessibility-touch.md`, and `references/craft-floor.md`.

Use in ERES:
- Mobile-first design read, task thesis, design dials and a plan before implementation.
- Compact 320–440dp phone constraints, thumb reach and 48dp Android targets.
- Motion frequency gate, interruptible transitions, reduced-motion equivalent.
- Accessibility floor: contrast, scalable text, semantic reading order and visible alternatives to gestures.

### Surajmaurya1/anti-slop-ui — MIT
Repository: https://github.com/Surajmaurya1/anti-slop-ui
Files reviewed: `skills/anti-slop-ui/SKILL.md`, workflow and token references.

Use in ERES:
- Avoid generic templates, default gradients, repetitive cards and arbitrary decoration.
- Preserve real app behavior while changing visual presentation.
- Make design choices specific to ERES and its Android use context.
- Use contrast and design-token checks rather than subjective color claims alone.

### thakur698/universal-ui-skills — MIT
Repository: https://github.com/thakur698/universal-ui-skills
Files reviewed: `ui-master`, `ui-flutter`, `ui-mobile`, `ui-cinematic-motion`, `ui-motion`, and `ui-visual-qa`.

Use in ERES:
- Plan the composition and motion before writing UI code.
- Use Flutter-native animation primitives first; use Rive/Lottie only when the interaction genuinely needs them.
- Run a render → critique → fix loop when visual rendering tools are available.
- Apply the web-oriented rules selectively: website-only scroll storytelling and browser craft rules do not automatically apply to a native Android app.

### thienqo/flutter-skills — BSD-3-Clause
Repository: https://github.com/thienqo/flutter-skills
Files reviewed: `flutter-architecture`, `flutter-ui-design`, `flutter-animation`, `flutter-responsive-layout`, `flutter-accessibility`, `flutter-performance`, `flutter-security`, and `flutter-testing`.

Use in ERES:
- Preserve a coherent existing architecture and migrate incrementally.
- Keep UI, presentation state, repositories and external services separated where useful.
- Choose implicit vs explicit animation based on the state/sequence requirements.
- Verify with unit/widget/integration tests and profile-mode measurements.

These are external guidance sources. ERES does not claim endorsement by their authors. No third-party source code or binary assets are copied into the app in Phase 1.

## Official Flutter and Android references

- Flutter app architecture: https://docs.flutter.dev/app-architecture/recommendations
  - UI/data separation, repositories/services, unidirectional flow, dependency injection and testable components.
- Flutter animation introduction: https://docs.flutter.dev/ui/animations
  - Choose the simplest animation mechanism that fits the interaction.
- Flutter adaptive UI: https://docs.flutter.dev/ui/adaptive-responsive/general
  - Abstract shared content, measure constraints and branch layout based on available space.
- Flutter adaptive best practices: https://docs.flutter.dev/ui/adaptive-responsive/best-practices
  - Prefer small widgets, touch-first behavior, flexible layouts and state restoration.
- Flutter accessibility: https://docs.flutter.dev/ui/accessibility
  - Semantics, 48dp targets, contrast and large text.
- Flutter performance: https://docs.flutter.dev/perf/best-practices
  - Profile real performance; avoid unnecessary rebuilds and unbounded work.
- Flutter rendering performance: https://docs.flutter.dev/perf/rendering-performance
  - Use profile mode to assess jank; debug mode is not performance evidence.

## Animation technology decision

- Phase 1 uses Flutter/Material 3 theme and motion tokens only; it does not add an animation dependency.
- For common UI feedback, prefer `AnimatedSwitcher`, `AnimatedContainer`, `TweenAnimationBuilder`, and route transitions.
- Use `AnimationController` only for owned sequences, continuous state visuals, or interruptible multi-value motion; dispose it correctly.
- Consider Rive only if the ERES Core needs a true interactive state machine and a licensed asset/runtime is justified. Rive Flutter repository: https://github.com/rive-app/rive-flutter (MIT).
- Consider Lottie only for finite authored animations when an asset adds value and its asset license is documented.
- Do not use GSAP/Framer Motion for native Flutter UI; those are web-oriented tools.
- Do not promise 60 FPS without profile-mode measurements on representative Android hardware.

## Phase 1 selection and exclusions

| Area | Decision | Reason |
|---|---|---|
| Visual identity | Arctic Blue + Matte Premium + selective Frosted Glass | Existing approved ERES direction; distinct without overwhelming content. |
| Layout | Android touch-first, constraint-driven | Matches target platform and variable screen sizes. |
| Theme | Semantic paired light/dark tokens | Avoid scattered literal colors and incomplete dark mode. |
| Motion | Purposeful motion tiers and reduced-motion path | Motion communicates state; no decorative constant animation. |
| Runtime packages | No new package in Phase 1 | Existing Flutter primitives cover theme foundation; avoid dependency weight. |
| Rive/Lottie | Evaluate in Phase 3 | Need actual Core motion requirements and asset/license review first. |
| Architecture | Incremental feature-first foundation | Preserve valid existing services and reduce migration risk. |

## Known baseline risks

- The current main branch has many screen-level hardcoded colors; Phase 1 introduces the semantic foundation, and later screens must migrate to it incrementally.
- The previous PR #20 used Solar Amber, which conflicts with the currently selected Arctic Blue direction.
- The previous PR #21 contains later-stage work and was stacked on PR #20; neither is merged. This rebuild starts from `main` and leaves both PRs untouched.
- CI must be run on the new branch/PR before calling the theme foundation verified.
