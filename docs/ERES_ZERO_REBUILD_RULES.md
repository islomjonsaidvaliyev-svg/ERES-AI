# ERES — clean rebuild contract

## What “0 dan” means

ERES v2 is a clean implementation, not a cosmetic redesign of the previous app. The old app is retained only in Git history and on `main` as a reference. New production code must be authored from the product specification and approved design system.

## What will be rebuilt

- Flutter application bootstrap, dependency graph and navigation.
- Design tokens, typography, component library, themes and responsive layout.
- ERES Core/orb state machine and complete motion language.
- Home dashboard, Chat, Local/Cloud brain selector, Agent Runtime and approvals.
- Local memory and persistence.
- Voice interaction and Android integration.
- Vision, Image Studio, Video Studio and Media Library.
- Settings, privacy, diagnostics, accessibility and onboarding.
- Unit, widget, integration, security and performance tests.
- CI pipeline and reproducible APK release process.

## What will not be copied blindly

- The old large `main.dart` and legacy feature widgets.
- Existing Gemini API-key setup or any provider-specific assumptions.
- Existing Android manifest permissions or native service templates.
- Existing dependency versions without current compatibility and license review.
- UI mockups or animations that imply unavailable functionality.

## Stage gates

1. **Stage 0 — Discovery and audit:** inspect legacy source, dependencies, licenses, Android generation, CI and device constraints.
2. **Stage 1 — Creative design system:** establish color roles, typography, spacing, elevation, components, screen blueprints, orb states, motion tokens and accessibility rules. No feature implementation before this gate.
3. **Stage 2 — New app foundation:** replace the legacy app source with a minimal, testable Flutter shell and clean architecture.
4. **Stage 3 — Navigation and core UI:** implement real navigation, Home and Chat shell using the approved design system.
5. **Stage 4 — Motion:** implement state-driven motion and reduced-motion behavior.
6. **Stage 5 — Functional systems:** add local/cloud inference contracts, memory, approvals, voice and device tools in independently tested slices.
7. **Stage 6 — Media and integration:** add only age-eligible, terms-compliant providers and verified local capabilities.
8. **Stage 7 — QA:** analyze, test, scan, profile, inspect accessibility and test on the actual Android device.
9. **Stage 8 — APK release:** produce and verify a reproducible release artifact. APK creation is not the same as successful installation or device QA.

## Acceptance rule

A module is “complete” only when its implementation, error/empty/loading states, permissions/privacy behavior, tests and applicable device verification are recorded. A preview is labelled Preview. An unavailable capability stays disabled with a clear reason.
