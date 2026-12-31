---
name: eres-zero-rebuild
description: Mandatory research-first, clean architecture and evidence-based implementation workflow for rebuilding ERES from its root.
---

# ERES Zero-based Rebuild

## Before each phase
1. Read `.design/ERES_DESIGN.md` and `docs/REBUILD_ZERO_FOUNDATION.md`.
2. Inspect the exact current implementation and identify what is reusable, obsolete, or unverified.
3. Read only the relevant ERES project skills under `.agents/skills/`.
4. Research current official Flutter and Android documentation for APIs that will be used.
5. Review external repositories' maintenance, platform support, license, assets and model terms before adopting anything.
6. Write scope, architecture, acceptance criteria, failure states and tests before implementation.

## Architecture
- Keep presentation, domain rules and data access separate.
- Use repositories as sources of truth and services as stateless adapters to APIs/platform/storage.
- Keep UI widgets free of business logic.
- Prefer immutable state and unidirectional data flow.
- Add a domain/use-case layer only when complexity or reuse warrants it.
- Use dependency injection; do not add a global mutable service locator.
- Avoid adding dependencies when Flutter SDK primitives are sufficient.

## Android and privacy
- Request permissions only at the point of use and explain why.
- Respect Android background execution, foreground-service types, microphone while-in-use restrictions, notification policy and OEM power controls.
- Never promise unrestricted device control.
- Store credentials only in platform-backed secure storage.
- Clearly distinguish local processing from cloud processing.
- Require confirmation before consequential external actions.

## UI and motion
- Use semantic paired light/dark tokens.
- Build from constraints, not specific device model dimensions.
- Support system text scaling, TalkBack semantics, safe areas and keyboard insets.
- Centralize motion duration, curve, and offset tokens; do not scatter arbitrary timings.
- Motion must have a real state trigger, an owner, interruption behavior and reduced-motion equivalent.
- Use implicit Flutter animation for simple state changes and explicit controllers for sequenced/continuous motion.
- Test animation lifecycle, repeated taps, navigation interruption, and controller disposal.
- Maintain a motion inventory that lists element, trigger, true app state, semantics, and reduced-motion behavior.
- Avoid expensive blur/particles until measured on target Android hardware.
- Never imply a microphone, AI request or task is active unless its service confirms it.

## Verification
- Run `dart format`, `flutter analyze`, and `flutter test`.
- Build the Android artifact in CI and verify that the artifact exists.
- Add regression tests for every repaired defect.
- Inspect rendered screenshots when tooling is available.
- Separate automated CI, emulator, and physical-device results.
- Run secret, dependency and Android source security checks.
- Do not claim success for any check that did not actually complete.
