# ERES v2 — Rebuild Blueprint

Date: 2026-12-31
Target: Android-first Flutter application
Branch: `rebuild/eres-v2-foundation`

## Product definition

ERES is a personal Android AI assistant with Uzbek Latin as its primary user language. It combines conversational AI, voice interaction, memory, practical Android actions, planning, and media understanding in one trustworthy app.

The app must be useful even when an AI provider is not configured: local navigation, preferences, reminders, and Android system intents should remain usable. AI features must show provider, network, quota, and offline limitations honestly.

## Existing identity to preserve during the audit

- Abstract ERES Core as the product identity; do not add a human mascot.
- Arctic Blue + Lavender is the current documented palette direction.
- Android-first, mobile-first, accessible, and motion-aware.
- Uzbek Latin copy; keep technical terms such as API, SQLite, Android, and provider unchanged.
- Sensitive external actions remain user-confirmed.

## Feature map

| Area | User value | Required states |
|---|---|---|
| Home | Assistant status and fast access to key tools | ready, offline, provider missing, service active, error |
| Chat | Text conversation with selected AI provider | empty, composing, sending, streaming, success, retry, offline, quota/error |
| Voice | Push-to-talk and optional visible background wake-word service | idle, permission needed, listening, detected, transcribing, speaking, paused, stopped, error |
| Memory | User-controlled saved context | empty, searching, saving, saved, editing, deleting, error |
| Device Control | Supported Android intents and integrations | available, permission needed, opening system UI, completed, cancelled, denied, unsupported |
| Vision | User-selected image understanding | no media, selected, processing, result, retry, unsupported |
| Planner | Daily tasks and reminders | empty, scheduled, due, completed, missed, permission denied |
| Focus | Focus session timer | idle, running, paused, completed, interrupted |
| Quick Tools | Small local utilities | idle, validating, result, error |
| Settings | Providers, theme, privacy, permissions | configured, missing key, validating, invalid, saved, denied |

## Architecture target

Use Flutter's separation of concerns:
- `app/`: app bootstrap, router, dependency composition, theme.
- `core/`: shared primitives, error types, logging, platform abstractions.
- `features/<feature>/presentation/`: screens, widgets, view models.
- `features/<feature>/domain/`: entities and use cases only where domain complexity warrants them.
- `features/<feature>/data/`: repositories and data models.
- `features/<feature>/services/`: feature-specific external adapters when needed.
- `platform/android/`: typed Android method/event-channel contract and Kotlin implementation.
- `test/`: unit, widget, and integration tests.

The existing app currently has a large `lib/main.dart` and feature-specific files. Migrate incrementally; do not move all files in one untestable operation.

## Engineering rules

1. Views render state; business logic belongs in view models/controllers and repositories.
2. Repositories are the source of truth for app data.
3. Services wrap Gemini/other AI providers, local storage, notifications, and Android APIs.
4. Provider-neutral AI interface: UI must not depend directly on Gemini SDK types.
5. Keep provider keys in Android secure storage; never in source, assets, logs, or GitHub artifacts.
6. Structured chat and memory data must not be treated as simple preferences forever. Select a stable local database only after schema and migration design.
7. Android device actions should prefer system intents over broad permissions or hidden APIs.
8. Background voice is off by default, visibly active, stoppable from notification, and subject to Android restrictions.
9. No automatic execution of sensitive commands from voice or AI output.
10. Every external action must have explicit user review and confirmation.

## Cleanup policy

### Keep and strengthen
- Project-specific skills in `.agents/skills/`.
- Design decisions and research under `.design/`.
- CI and security workflows under `.github/workflows/`.
- Android source templates and their generator under `tool/android/` and `tool/prepare_android.py`.
- Existing tests and feature implementations until a tested replacement exists.
- Current docs that accurately describe behavior and limitations.

### Refactor
- `lib/main.dart`: reduce to bootstrap and app composition.
- Shared state and navigation: centralize after selecting the smallest compatible solution.
- AI service: isolate provider contract, request/response models, errors, and streaming.
- Chat persistence: migrate from preferences to a structured store only with migration tests.
- Android platform bridge: typed commands/results, lifecycle, permission states, and native tests.
- Repeated visual components: consolidate after inventory, not by blind global replacement.

### Remove only after proof
- Dead files with no imports, generated references, tests, workflows, or documented purpose.
- Duplicate widgets/services after call sites have migrated and regression tests pass.
- Abandoned dependencies after checking the lockfile and import graph.

### Never delete as cleanup
- Git history, user data, API keys without rotation, Android signing assets, or source templates needed by CI.
- Skills/docs just because they are not runtime Dart files.

## Delivery phases

### Phase 0 — Audit and tool/skill foundation
Inventory repository, review references/licenses, install project skills, document tool availability and cleanup rules. No destructive deletion.

### Phase 1 — Stable app foundation
Refactor bootstrap, theme/tokens, navigation, dependency composition, error handling, and test harness.

### Phase 2 — Core assistant
Provider-neutral AI interface, secure key management, chat streaming, history, cancellation, retry, and provider errors.

### Phase 3 — Voice
Push-to-talk reliability first; then explicit opt-in Android foreground service, notification Stop, wake-word model licensing, Uzbek command capture, and lifecycle tests.

### Phase 4 — Memory and productivity
Structured memory, planner, reminders, focus timer, and quick tools with persistence and notification behavior.

### Phase 5 — Android integrations and Vision
System intents, just-in-time permissions, media picker, image analysis, and honest unsupported states.

### Phase 6 — Complete design and motion
Every screen, component, interaction, and async state uses shared tokens and accessible motion. No decorative loops by default.

### Phase 7 — Security and release
Dependency scan, secret scan, manifest review, tests, CI build, artifact verification, and physical-device test report.

## Definition of done

A feature is not complete until its behavior works, persisted data survives expected lifecycle events, all applicable states are implemented, permission denials are handled, tests pass, accessibility is checked, and device limitations are stated.
