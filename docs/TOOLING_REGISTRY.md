# ERES Skills & Tooling Registry

This file distinguishes installed project resources from tools that still require user setup.

## Installed in this repository

| Resource | Location | Purpose |
|---|---|---|
| Anti-Slop UI | `.agents/skills/anti-slop-ui/SKILL.md` | Avoid generic UI; visual-only change discipline |
| Mobile Design | `.agents/skills/mobile-design/SKILL.md` | Mobile UX, adaptive screens, motion and accessibility |
| Flutter UI | `.agents/skills/ui-flutter/SKILL.md` | Flutter component and architecture practices |
| Motion | `.agents/skills/ui-motion/SKILL.md` | Purposeful micro/standard/hero motion |
| Cinematic Motion | `.agents/skills/ui-cinematic-motion/SKILL.md` | Choreographed hero and screen transitions |
| Design Direction | `.agents/skills/ui-design-direction/SKILL.md` | Visual concept selection |
| Component Design System | `.agents/skills/ui-components-design-system/SKILL.md` | Reusable visual components |
| Visual Critic | `.agents/skills/ui-visual-critic/SKILL.md` | Design critique |
| Visual QA | `.agents/skills/ui-visual-qa/SKILL.md` | Screenshot/state verification |
| Accessibility | `.agents/skills/ui-accessibility/SKILL.md` | Semantics, contrast, motion alternatives |
| Responsive Layout | `.agents/skills/ui-layout-responsive/SKILL.md` | Phone/tablet/window adaptation |
| Tool Discovery | `.agents/skills/ui-tool-discovery/SKILL.md` | Verify dependencies/assets/tools before claiming use |
| ERES project skills | `.agents/skills/eres-*/SKILL.md` | Brand, Flutter, motion and orb rules |

Upstream MIT license texts are retained in `THIRD_PARTY_LICENSES/`.

## Flutter dependencies added

- `flutter_animate: ^4.5.2` — declarative fade/scale/slide and other widget effects.
- `animations: ^2.0.11` — Material motion transitions and container transformations.

These are declared in `pubspec.yaml`; installation is considered complete only after `flutter pub get` and CI resolution succeeds.

## Available / requires setup

| Tool or capability | Status | Notes |
|---|---|---|
| Flutter built-in animation APIs | Available | Preferred for simple custom motion |
| flutter_animate | Declared | Run `flutter pub get`; respect reduced motion explicitly |
| animations | Declared | Run `flutter pub get`; use selectively |
| Flutter DevTools | Requires local Flutter environment | Use performance view on physical device |
| GitHub Actions | Available in repository | CI workflow runs builds/tests |
| Rive runtime | Not installed | Add only after a real `.riv` asset and compatibility review |
| Lottie runtime | Not installed | Add when approved animation JSON assets are selected |
| Figma integration | Requires user setup | No Figma connector/token available in this repo workflow |
| Android device profiling | Requires device session | No physical-device FPS claim until measured |
| Wake-word engine | Not installed | Always-on wake phrase is not implemented |

## Selection rules

1. Prefer native Flutter animation APIs for small interactions.
2. Use `flutter_animate` for concise entrance/exit and state transitions.
3. Use `animations` for Material container/shared-axis transitions when they fit the flow.
4. Use Rive only for stateful authored animation with a verified `.riv` asset.
5. Use Lottie only when an approved JSON animation asset is available.
6. Profile blur, shaders and particle effects on the target Android device; do not assume 60 FPS.
7. Never fake mic, speech, agent, network, or task activity for visual effect.
