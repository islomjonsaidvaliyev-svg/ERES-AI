---
name: eres-motion
description: Designs and reviews ERES motion and micro-interactions in Flutter, including the orb, navigation, sheets, dashboard rearrangement and status transitions.
---

# ERES Motion Skill

## Required reading
- .agents/skills/eres-design-system/SKILL.md
- docs/ERES_DESIGN_SYSTEM.md
- https://docs.flutter.dev/ui/animations
- https://github.com/Quegenx/agent-skills/tree/main/skills/web-ui/ui-animation

## Principle
Every animation explains a state change or spatial relationship. Motion is not decoration by default.

## Starting timing ranges
- Micro feedback: 100–160ms.
- Toggle/selection: 140–200ms.
- Component: 180–260ms.
- Sheet/dialog: 240–360ms.
- Route: 280–420ms.
- Stagger: 30–60ms.
These are hypotheses to tune on real Android hardware, not guarantees.

## Rules
1. Prefer Flutter built-in implicit/explicit animation APIs before adding dependencies.
2. Prefer transform/opacity over repeated layout work.
3. Keep transitions interruptible and retarget from current state.
4. Never block input while motion runs.
5. Do not animate every list item on scroll.
6. Avoid expensive blur/shadow recomputation in animation frames.
7. Use physics only where interaction has physical meaning (drag/snap/release).
8. Every animated state also has a static cue.
9. Reduced motion removes large movement, parallax and continuous ambient loops; instant feedback remains.
10. Orb never implies microphone or voice activity that is not actually happening.

## Orb states
Idle is stable; listening is tied to real microphone state; thinking only runs during a real request; speaking reacts to real audio data only; paused/unavailable/error are static and labeled.

## Verification
Test interrupted transitions and rapid taps, reduced motion, physical Android profile builds, CPU/GPU cost and frame pacing. Do not claim 60fps without a measured trace.
