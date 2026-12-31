# ERES — Personal AI Agent OS

Android-first Flutter app. Uzbek Latin-first. Local-first by default.

## Product rules
- One Agent Runtime with two selectable inference backends: Local Brain and Cloud Brain.
- Never silently send local prompts or attachments to a cloud provider.
- External side effects (send, publish, delete, spend, device-setting changes) require user approval.
- Be honest about unavailable features, permissions, model capabilities, export dimensions and limits.
- Respect Android privacy, accessibility and reduced-motion settings.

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
