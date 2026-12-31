# ERES Agent Skills Index

All skills are project-local instructions stored in `.agents/skills/<name>/SKILL.md`. They guide coding agents; they are not Android runtime modules.

Current count on `rebuild/eres-v2-foundation`: **32 skills**.

## Product and rebuild orchestration
- `eres-rebuild-orchestrator` — phased rebuild workflow, file classification, safety, definition of done.
- `eres-reference-first` — source research, license checks, reference extraction.
- `eres-tool-discovery` — tool availability and setup classification.
- `eres-flutter-architecture` — UI/state/repository/service/platform boundaries.

## Mobile design and UI quality
- `eres-mobile-product-design` — mobile UX, Android constraints, localization and adaptive layouts.
- `eres-anti-slop-design` — intentional product-specific visual direction.
- `eres-ui-design` — ERES visual identity and screen composition.
- `eres-ui-color-system` — semantic palette and theme tokens.
- `eres-ui-typography` — type hierarchy and readability.
- `eres-ui-layout` — spacing, safe areas, responsive composition.
- `eres-ui-icons` — icon consistency and semantics.
- `eres-ui-buttons` — button behavior and states.
- `eres-ui-inputs-composer` — chat composer and text entry.
- `eres-ui-navigation` — navigation, back behavior and transitions.
- `eres-ui-animation` — screen and component animation.
- `eres-ui-motion` — app-wide motion language and reduced motion.
- `eres-ui-micro-interactions` — interaction feedback and component state contract.
- `eres-ui-feedback-states` — loading, success, error, empty and disabled states.
- `eres-ui-accessibility` — semantics, touch targets, contrast and text scaling.
- `eres-ui-performance` — rendering and animation performance.
- `eres-ui-visual-qa` — screenshot and visual inspection workflow.
- `eres-ui-preflight` — binary UI release checks.
- `eres-ui-content-voice` — Uzbek product copy and assistant tone.

## AI, voice and Android
- `eres-ai-integration` — provider integration and safe AI request handling.
- `eres-voice-interaction` — foreground speech input/output behavior.
- `eres-android-background-voice` — explicit opt-in foreground microphone service.
- `eres-android-permissions` — just-in-time Android permission handling.
- `eres-android-security` — defensive security review for this app.
- `eres-flutter-android-tools` — safe system intents and platform channels.

## Productivity and delivery
- `eres-local-reminders` — local reminder persistence and notifications.
- `eres-productivity-tools` — planner, focus timer and quick tools.
- `eres-flutter-android-tools` — Android action integration (shared with Android section).
- `eres-flutter-release-qa` — format, analyze, tests, APK build and release reporting.

## Usage
Read the relevant skill before changing a feature. For a broad task, start with `eres-rebuild-orchestrator`, then load only the skills needed for the selected vertical slice. Do not load every skill for every small task.
