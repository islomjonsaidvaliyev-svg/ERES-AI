---
name: eres-design-system
description: Defines and reviews ERES design tokens, visual hierarchy, adaptive layouts, accessibility and brand consistency. Use before designing or changing any ERES screen, component, theme or visual asset.
---

# ERES Design System Skill

Read docs/ERES_CREATIVE_DIRECTION.md, docs/ERES_DESIGN_SYSTEM.md and docs/ERES_PHASE_1_ACCEPTANCE.md before UI work.

## Rules
1. Arctic Blue + Graphite is the baseline unless the user changes it.
2. Use semantic theme tokens; no hard-coded palette values in feature widgets.
3. Design dark and light themes together.
4. Measure available window constraints; never assume device class or lock orientation.
5. Primary interactive controls need 48×48 logical dp targets.
6. Support large text, TalkBack, keyboard focus and reduced motion.
7. Blur only stationary chrome; avoid blur-heavy scrolling cards.
8. Data components need loading, empty, error, unavailable and success states as applicable.
9. Home customization needs accessible alternatives to drag gestures.
10. Orb state must be conveyed by visuals and text/semantics.

## Review
Identify the primary task; establish hierarchy; choose semantic tokens; measure contrast in both themes; check compact/medium/expanded widths; test large text, touch targets, focus, semantics and gesture alternatives; review empty/loading/error/disabled states; remove decoration that competes with the task.

Never claim a visual check without rendering the screen. A screenshot does not prove controls work.
