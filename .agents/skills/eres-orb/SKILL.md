---
name: eres-orb
description: Designs, implements and tests the ERES Orb, its runtime-linked states, accessible labels, motion and rendering performance. Use whenever the orb is changed.
---

# ERES Orb Skill

## Required reading
- docs/ERES_ORB_SPEC.md
- docs/ERES_DESIGN_SYSTEM.md
- .agents/skills/eres-design-system/SKILL.md
- .agents/skills/eres-motion/SKILL.md

## Hard rules
1. Orb state is derived from the Agent Runtime; never guess it from elapsed time.
2. Listening requires a genuinely active microphone session and granted permission.
3. Speaking requires active TTS playback; audio-reactive effects require actual level data.
4. Thinking motion exists only while a real request is pending.
5. Idle, paused and unavailable states are stable by default.
6. Always provide a readable status label and Semantics value.
7. Reduced motion removes continuous movement but retains a static state cue.
8. A Stop/Cancel path remains visible during active operations.
9. Do not animate large blur or rebuild complex geometry every frame.
10. Never claim frame rate without a physical-device profile trace.

## Verification
Test every runtime state, transitions between every adjacent state, cancellation, rapid state changes, permission denial, unavailable backends, reduced motion, TalkBack and physical-device performance.
