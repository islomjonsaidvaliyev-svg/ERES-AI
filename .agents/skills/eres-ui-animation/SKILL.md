---
name: eres-ui-animation
description: Implement ERES motion systems, transitions, micro-interactions, and the animated ERES Core with Flutter.
---
# ERES UI Animation
- Motion must communicate state, focus, hierarchy, or continuity; never add movement only for decoration.
- Own animation controllers in the widget or service lifecycle that creates them and dispose them correctly.
- Prefer implicit Flutter animations for simple state changes; use AnimationController for sequenced or continuous Core states.
- Define Core states explicitly: idle, listening, wake detected, processing, speaking, offline, permission blocked, and stopped.
- Keep transitions interruptible and avoid delaying taps or navigation.
- Respect reduced-motion preferences and provide a low-motion equivalent.
- Avoid perpetual large-area blur, particle, or glow effects; profile continuous animation on low-power Android hardware.
- Test start, stop, reverse, interruption, app backgrounding, and controller disposal.
- Never use animation to imply that microphone or AI processing is active unless the underlying service confirms it.
