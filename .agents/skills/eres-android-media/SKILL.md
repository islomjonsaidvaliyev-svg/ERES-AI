---
name: eres-android-media
description: Integrate Android media picker, camera, background processing, storage, notifications and export safely.
---
# ERES Android Media
- Prefer Android Photo Picker / system document picker and scoped storage over broad gallery permissions.
- Explain camera and microphone use before requesting permissions.
- Keep camera/microphone access user-initiated and visibly active.
- Store generated outputs in app-private storage first; export to user-selected destinations with SAF.
- For long exports, show progress, cancellation and a notification only when a compliant foreground worker is justified.
- Respect Android background execution limits and battery restrictions.
- Keep source, intermediate and final media separate; clean up intermediates after successful export or user cancellation.
- Test permission denied, revoked permission, low storage, process death, rotation, interrupted export and destination unavailable.
