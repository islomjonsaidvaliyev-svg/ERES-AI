---
name: eres-voice-interaction
description: Design ERES speech input, wake-word interaction, spoken feedback, confirmations, and privacy states.
---
# ERES Voice Interaction
- Distinguish push-to-talk, wake-word listening, command capture, AI processing, and speech output as separate states.
- Request microphone permission only after clear user intent and explain why it is needed.
- Display a persistent Android notification while a microphone foreground service is active, with an explicit Stop action.
- Keep wake-word processing local when using the offline model; never claim all speech is offline if the command recognizer or AI provider may use a network.
- Do not retain raw audio unless the user explicitly requests a supported recording feature.
- Show a transcript preview when command ambiguity or external action risk is material.
- Require confirmation before sending messages, publishing, deleting, purchasing, or changing sensitive settings.
- Handle no-match, timeout, permission denial, service stop, network loss, and unavailable TTS voices.
