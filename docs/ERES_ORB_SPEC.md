# ERES Orb — Visual & State Specification

**Version:** 0.1.0  
**Stage:** 1 design specification  
**Implementation status:** Not implemented

## 1. Role
The orb is ERES' signature status surface and entry point to the agent. It is not a decorative animation. It must tell the user whether the agent is idle, listening, processing, speaking, paused or unavailable.

## 2. Visual construction
Use a restrained layered composition:
1. **Core:** compact luminous Arctic Blue centre with a stable silhouette.
2. **Inner contour:** one thin ring that changes tone or geometry by state.
3. **Outer field:** soft, low-opacity halo; avoid large blurred layers.
4. **State marker:** small microphone / activity / pause / warning glyph when needed.
5. **Text label:** adjacent or immediately below; always present in the accessibility tree.

The orb should remain recognizable when rendered at small sizes and when all animation is disabled. Do not use an overly complex particle field or full-screen bloom.

## 3. State contract
| State | Trigger from runtime | Visual cue | Motion policy |
|---|---|---|---|
| Idle | No active task or mic session | Stable cool core | Static by default |
| Listening | Microphone permission granted and capture actually active | Active ring + mic marker | Subtle response to real input only |
| Thinking | Runtime has an active request | Slightly layered core + progress cue | Slow, controlled phase movement while request is active |
| Speaking | TTS playback actually active | Speech ring / waveform | React only to real playback level if available |
| Paused | User paused an operation | Muted core + pause marker | Static |
| Unavailable | Backend or capability unavailable | Neutral muted core + reason | Static |
| Error | Operation failed | Error marker + concise explanation | One brief acknowledgement; no looping shake |

State must come from the Agent Runtime, not from a timer or UI guess. The UI must not display Listening when no audio capture session exists, or Speaking when TTS is not playing.

## 4. Interaction
- Tap/click opens the agent workspace or begins the explicitly labeled primary action.
- Long press is not the only way to reach controls.
- Mic activation is a separate explicit control with permission explanation.
- A visible Stop/Cancel control is available during active listening or processing.
- The orb itself never sends a message or triggers an external side effect without a clear user action and any required approval.

## 5. Motion behavior
- Idle: no mandatory looping animation.
- Listening: low-amplitude pulse only while the microphone is genuinely active.
- Thinking: continuous motion is permitted only while a real request is pending; stop immediately on completion/cancel/error.
- Speaking: waveform is driven by audio level only if exposed by the audio engine. Otherwise use a simple playback indicator.
- Paused/unavailable/error: static.
- All transitions are interruptible and respect reduced motion.

## 6. Performance
- Prefer CustomPainter or a small number of composited widgets after profiling.
- Cache static paths and gradients; avoid rebuilding complex paths every frame.
- Avoid large BackdropFilter regions, high particle counts and repeated blur recomputation.
- Provide a static fallback when reduced motion is active or rendering performance is constrained.
- Test at 60Hz and high-refresh displays; do not claim 60fps until profile traces on physical devices support it.

## 7. Accessibility
Expose a concise semantic label and value, e.g. “ERES, tinglamayapti”, “ERES, tinglayapti”, “ERES, javob tayyorlayapti”, “ERES, gapiryapti” and “ERES, mavjud emas”.
The state must remain understandable with TalkBack and with animation disabled.

## 8. Acceptance
- Each state is driven by a real runtime state.
- No false microphone or playback indicators.
- All states have deterministic widget tests.
- Rapid state changes do not leave stale animation running.
- Reduced-motion mode is respected.
- The orb is recognizable at compact size.
- Profile-mode frame pacing is measured on a physical Android device.
