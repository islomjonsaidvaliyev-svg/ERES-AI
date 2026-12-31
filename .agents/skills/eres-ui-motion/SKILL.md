---
name: eres-ui-motion
description: Design and maintain ERES mobile UI with accessible motion, clear voice-service state, responsive cards, and truthful feature status.
---

# ERES UI and Motion Skill

## Design goals
- Build a calm, premium Android-first interface with soft Arctic blue/lilac surfaces, clear typography, and generous spacing.
- Use real Flutter widgets and callbacks; never ship decorative controls that appear functional but do nothing.
- Keep all main features reachable from Home: AI chat, Vision, App Control, Memory, Reminders, and Background Voice.
- Use AnimationController, AnimatedSwitcher, AnimatedContainer, and CustomPainter only where motion improves comprehension.
- Respect MediaQuery.disableAnimations and avoid excessive continuous animation on low-power devices.

## Background voice UX
- Show an explicit opt-in switch before starting microphone access.
- Keep a persistent Android foreground-service notification while the microphone service runs.
- The notification must say that ERES Voice and the microphone are active and must include a visible STOP action.
- Surface loading, listening, wake-detected, command-captured, permission-denied, and stopped states in the app.
- Never imply that a command is executed while the Flutter UI is closed unless a native command executor is actually implemented and tested.
- Explain Android Force Stop, notification permission, microphone permission, battery restrictions, and device-specific limits.

## Quality checks
1. Run flutter analyze and flutter test.
2. Build a release APK in CI.
3. Verify every Home shortcut opens its real feature.
4. Check small-screen overflow and text scaling.
5. Confirm voice status remains visible in the ongoing Android notification.
6. Do not claim physical-device validation unless it was performed.
