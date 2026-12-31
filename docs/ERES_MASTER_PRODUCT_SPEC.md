# ERES — Master Product Specification (Zero-based rebuild)

Version: 2.0  
Date: 2026-12-31  
Target: Android-first Flutter application  
Primary language: Uzbek (Latin)  
Build strategy: clean feature-first rebuild on a new branch

## Product definition

ERES is a personal AI Agent OS, not merely a chat screen. It combines an assistant, a transparent tool-using agent, local-first memory, voice interaction, Android actions, and creative image/video workflows in one coherent mobile workspace.

## Non-negotiable principles

1. Local-first by default. No cloud request without explicit provider selection and a visible Local/Cloud indicator.
2. No false capability claims. A UI preview is not a working integration; a resized file is not native 4K.
3. Free-first, not "unlimited free". Distinguish open-source software, local compute, free quotas, credits, and paid services.
4. User control. Stop/cancel, data export/delete, approval before external side effects, clear permissions.
5. Privacy. Never hardcode API keys in the APK or commit them to Git.
6. Android-first. Respect platform permissions, background limits, battery policy and scoped storage.
7. Accessibility. Support text scaling, semantics, contrast, keyboard/focus where relevant, and reduced motion.
8. Performance. Profile on the actual target phone; do not promise universal 60/120 FPS.
9. Skill-driven implementation. Read relevant project `SKILL.md` files and official docs before implementing each subsystem.
10. Verify before declaring complete. Tests, APK artifact, installation and physical-device QA are separate gates.

## AI brain architecture

ERES must provide two brain modes: **Local Brain** and **Cloud Brain**, connected to one shared Agent Runtime. Local is the default privacy-first mode; it must never silently fall back to Cloud. Cloud is user-selected, provider-specific, and requires clear disclosure before prompts or attachments leave the device. Auto routing is optional, off by default, and may use only explicitly enabled providers. See `docs/ERES_DUAL_BRAIN_ARCHITECTURE.md` for the full contracts, privacy rules, capability routing and acceptance tests.

## Product modules

### 1. ERES Home
- User-configurable cards/widgets with add, remove, reorder and resize.
- Core orb with real state mapping: idle, listening, thinking, tool-running, approval-needed, speaking, offline, error.
- Quick actions and recent work.
- Honest module status and no fake online indicators.

### 2. AI Chat
- Local model first, provider abstraction.
- Streaming response, stop generation, regenerate, copy, conversation history.
- Attach image/file only when selected capability supports it.
- Visible source/model/processing mode.

### 3. Agent Runtime
- Planner, typed tool registry, policy/approval gate, executor, memory retrieval, audit timeline.
- Typed allowlisted tools only; never run arbitrary model-generated shell/SQL/intent code.
- Timeouts, retry budgets, cancellation, idempotency and loop detection.
- Explicit confirmation before sending, posting, deleting, sharing, purchasing or changing sensitive settings.

### 4. Local Memory
- Local database and user-controlled memories.
- Search, inspect source, edit, export and delete.
- Separate ephemeral chat context from durable memory.
- Never store credentials, access tokens or authentication codes.

### 5. Voice
- Push-to-talk first.
- Explicit mic/listening status and stop control.
- Speech recognition and TTS capability checks; Uzbek availability depends on installed engines/models.
- Background wake phrase is a separate opt-in milestone with Android foreground-service policy and physical-device validation.

### 6. Vision
- User-selected image input.
- Local/cloud processing mode shown before upload.
- Capability-gated image understanding; no silent upload.

### 7. Image Studio
- Provider-neutral image generation interface.
- Prompt editor, supported sizes/aspect ratios, variations, progress, cancel, history and export.
- Local generation only when hardware/runtime can support it; remote providers only after eligibility/terms/quota review.
- Record actual output dimensions and model provenance.

### 8. Video Studio
- Text/image-to-video only when selected provider supports it.
- Persistent asynchronous jobs, polling/backoff, resume, cancel, retry and history.
- Timeline editor for trim, split, reorder, titles/captions and audio.
- Original media is immutable; edits are non-destructive.

### 9. Media Library and 4K Export
- Source/original, generated, edited and exported assets remain separate.
- Show actual dimensions, fps, duration, codec and provenance.
- Distinguish native 4K generation, AI upscaling, ordinary resizing and 4K encoding.
- Verify exported file metadata and playback/decode.
- Preserve aspect ratio; never stretch by default.

### 10. Android integration
- Use system pickers and scoped storage.
- Request permissions only at the point of use and explain why.
- User approval for sensitive actions.
- Background work only under compliant Android policies.

### 11. Settings and privacy
- Provider and model selection.
- Local/cloud privacy mode.
- Permission and storage controls.
- Theme, accent, motion and accessibility preferences.
- Data export/delete and diagnostic controls without prompt/secret logging.

## Design direction

Working name: **Arctic Signal**.
- Arctic Blue identity with deep graphite surfaces and a restrained lavender accent.
- Premium, calm, precise, high-contrast; no generic admin-template appearance.
- Glass only for selected layers; maintain legibility and low blur cost.
- Spatial hierarchy, clear typography, consistent spacing and meaningful empty/loading/error states.
- Motion is state-driven and restrained; every animation has a purpose and reduced-motion alternative.
- 4K preview is not a substitute for source metadata or pixel inspection.

## Technology decision principles

- Flutter stable + Dart; Material 3 foundations with custom ERES components.
- Built-in Flutter animation primitives first; add packages only after need/license/performance review.
- Feature-first layered architecture: presentation, application/use cases, domain where justified, data/repositories.
- SQLite/local database decision must compare supported packages, migrations, encryption needs and Android compatibility before adoption.
- Local AI adapter: optional Ollama on loopback/Termux for the first prototype. Keep a provider interface so a future on-device runtime can replace it.
- Media processing: FFmpeg only after Android packaging/license/ABI/performance review; use native Android media APIs where they better fit.
- Secrets: Android-backed secure storage for user-owned keys; no shared provider master key in the APK.
- CI: format, analyze, unit/widget/integration tests, dependency/license audit, secret scan and release build.

## Eight delivery stages

1. Creative Design & Design System — brand, screen map, component library, design tokens, image/video studio UX and prototypes.
2. App Architecture & Foundation — app bootstrap, navigation, data layer, settings, storage, provider contracts and CI.
3. Main UI & Navigation — production Home, Chat, Core, Workspace, Image Studio, Video Studio, Library and Settings.
4. Motion & Interaction — Core state machine, transitions, gestures, progress feedback, reduced motion and performance.
5. Functional Systems — local AI, agent tools, memory, voice, image/video provider adapters and export pipeline.
6. Integration & Polish — privacy, Android actions, error/retry/offline, job recovery, accessibility and visual polish.
7. Full Testing & QA — unit, widget, integration, security, performance, accessibility, visual and device tests.
8. APK Build & Release — signed release configuration, APK generation, artifact inspection, install and device smoke test.

## Completion definition

A feature is complete only when:
- acceptance criteria exist;
- relevant skills and official docs were read and recorded;
- implementation is connected to real functionality;
- loading/empty/error/offline/permission/cancel/success states exist as applicable;
- automated tests pass;
- security and dependency checks pass;
- real-device verification is recorded where required;
- limitations are documented honestly.
