---
name: eres-mobile-product-design
description: Design and review ERES Android screens, flows, navigation, adaptive layouts, touch interactions, localization, and edge states.
---
# ERES Mobile Product Design

## Product read
ERES is a personal Android assistant, not a generic SaaS dashboard. Keep the existing abstract ERES Core identity and the established Arctic Blue + Lavender direction unless the owner explicitly approves a change. Do not reintroduce a human mascot or add generic purple-gradient decoration by default.

## Design workflow
1. Read `.design/ERES_DESIGN.md` and relevant screen code.
2. State the screen's single primary job and its audience/context.
3. Inspect at least two relevant references; extract layout, hierarchy, type, density, interaction, and motion. Do not copy screenshots or source code wholesale.
4. Define screen structure and component states before implementation.
5. Build with the existing Flutter stack and design tokens.
6. Review at narrow Android widths, large text, keyboard open, dark/light theme, offline, and permission-denied states.
7. Record decisions in `.design/` so later screens remain consistent.

## Mobile floor
- Design first for 320–440dp portrait widths; adapt to landscape, split-screen, and larger screens.
- Keep interactive targets at least 48dp and respect safe areas, status/navigation bars, system back, and keyboard insets.
- Put frequent actions within comfortable thumb reach. Destructive actions must be separated from routine actions.
- Every gesture action must have a discoverable accessible alternative.
- Support system text scaling, TalkBack semantics, sufficient contrast, and reduced motion.
- Every data region needs loading, populated, empty, offline, and error states where applicable.
- Preserve entered text and user work across errors and interruptions.

## Design dials
Set these per feature, not globally by habit:
- Design variance: 1–10.
- Motion intensity: 1–10.
- Visual density: 1–10.
Keep permissions, privacy, and destructive flows calm and low-motion.

## Avoid
- Repeated cards for every item without hierarchy.
- Decorative icon tiles, gratuitous glass blur, endless glow, or continuous particle loops.
- Hover-only interaction on touch devices.
- Fake metrics, fake provider status, and controls with no action.
- Hard-coded screen positioning that breaks on small devices.
