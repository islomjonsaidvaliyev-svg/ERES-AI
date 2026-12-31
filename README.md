# ERES — Personal AI Agent OS

Android-first Flutter assistant. Uzbek Latin-first, local-first by default.

## Implemented in the current Android build
- Local and OpenAI-compatible Cloud chat routing; Cloud API key stored with Android secure storage.
- Local Ollama server/model discovery and explicit Cloud connection test.
- Local conversation history, clear-history control and copy-response action.
- Local task manager: create, complete, filter and delete tasks.
- Offline Uzbek speech recognition through Whisper after its first model download.
- Android Text-to-Speech reply playback when an Uzbek voice is installed.
- User-started Live Island notification and optional floating overlay.
- Dark/light theme, animated orb, capability diagnostics and Android permission snapshot.

## Setup requirements
- Local AI requires Ollama running in Termux on the same phone and a downloaded model.
- Cloud AI requires a provider endpoint, a compatible model and the user's own API key. Cloud requests leave the device.
- Offline Whisper requires an initial model download and microphone permission.
- Uzbek TTS depends on the voice packages installed on Android.
- Live Island overlay requires the Android “Display over other apps” permission; notification-only mode is available without it.

## Not yet implemented
- Always-on wake phrase “ERES, eshit!”.
- Full device-wide control or unrestricted Accessibility automation.
- OCR, CAM++, GTCRN and source separation pipelines.
- Bundled offline Uzbek TTS model.
- Physical-device verification across Android versions and battery policies.

## Rebuild stages
1. Creative Design & Design System
2. App Architecture & Foundation
3. Main UI & Navigation
4. Motion & Interaction System
5. Functional Systems
6. Integration & Product Polish
7. Full Testing & QA
8. APK Build & Release Artifact

## Current status
Stage 1 — Creative Design & Design System: specification drafted and isolated Flutter visual preview added under `prototype/flutter_preview/`; automated CI and physical-device evidence pending. Not accepted yet.

Key documents:
- Creative direction: `docs/design/creative-direction.md`
- Design system: `docs/design/design-system.md`
- Motion specification: `docs/design/motion-system.md`
- Stage 1 acceptance: `docs/qa/stage-1-acceptance.md`

Stage 1 remains design/research only. The isolated Flutter preview is a disposable design-review artifact, not the production app scaffold or Stage 2 architecture. Do not mark Stage 1 accepted based on documentation or preview code alone.
