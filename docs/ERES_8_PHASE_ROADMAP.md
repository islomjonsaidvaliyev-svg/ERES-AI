# ERES — Eight-stage delivery roadmap

This plan replaces the previous mixed feature/release roadmap for the clean rebuild branch. Stages 1–6 are product design and implementation. Stage 7 is the dedicated testing/QA gate. Stage 8 is the dedicated APK build and release-artifact gate.

## 1. Creative Design & Design System
**Goal:** establish a distinctive ERES identity before adding more screens.
- Confirm product direction, screen hierarchy, palette, typography, spacing, shapes, icon language and reusable components.
- Define dark/light semantic tokens and accessible status colors.
- Define the Core visual language and truthful status presentation.
- Specify screen states, responsive rules and motion principles.
**Acceptance:** design spec is current; components and screens share tokens; compact and wide layout rules are documented.

## 2. App Architecture & Foundation
**Goal:** build a maintainable Flutter foundation.
- Feature-first structure with presentation, state/view-model, repository and service boundaries.
- App bootstrap, dependency composition, navigation/back behavior and theme preferences.
- Local data and secure credential boundaries.
- Explicit AI provider interface; no silent cloud/local fallback.
**Acceptance:** features can be developed independently; no secrets in source; startup and navigation are deterministic.

## 3. Main UI & Navigation
**Goal:** build the complete screen system.
- Home, Chat, Core, Workspace and Settings.
- Reusable headers, surfaces, buttons, fields, empty/loading/error states.
- Compact phone, landscape and wide layouts.
- Home workspace customization and persistent layout.
**Acceptance:** every visible control has a real route/action or is clearly labelled as not yet available.

## 4. Motion & Interaction System
**Goal:** make the UI feel responsive without harming accessibility or battery.
- Core state-driven animation: idle, listening, processing, speaking, offline, permission blocked and stopped.
- Page transitions, staggered entrances, touch feedback, loading and success/error feedback.
- Reduced-motion support, lifecycle pause/resume and interruption handling.
**Acceptance:** motion follows real app state, is interruptible, and has reduced-motion behavior.

## 5. Functional Systems
**Goal:** connect the actual assistant capabilities.
- AI Brain/provider setup and secure key handling.
- Chat and conversation persistence.
- Push-to-talk, speech input/output, voice state handling.
- Local-first memory and file handling.
- Android integrations, permissions, notifications and approval gates.
**Acceptance:** each capability has a real service, honest UI state, failure path and data/privacy explanation.

## 6. Integration & Product Polish
**Goal:** make all implemented modules work together.
- Shared state and data flows, cross-feature navigation and recovery.
- Error/loading/empty/offline states and retry behavior.
- Accessibility, performance, responsive layout, privacy and security hardening.
- Remove dead controls, demo metrics, placeholder claims and redundant UI.
**Acceptance:** integrated feature flows are coherent and no known placeholder is presented as a working feature.

## 7. Full Testing & QA
**Goal:** verify behavior before packaging.
- Dart format, Flutter analyze, unit and widget tests.
- Integration tests for storage, provider setup, voice and Android permissions where feasible.
- Regression tests for every repaired defect.
- Small/large screen, light/dark, text scaling, reduced motion and accessibility review.
- CI security/dependency checks and emulator/physical-device checks reported separately.
**Acceptance:** all required automated checks pass; remaining device-specific limitations are documented. No APK release claim is made here.

## 8. APK Build & Release Artifact
**Goal:** create and verify the installable Android package.
- Confirm application ID, version/build number, manifest permissions, SDK settings and release configuration.
- Build release APK in CI.
- Verify APK artifact exists, size is plausible, package metadata is correct and it installs/launches.
- Provide the verified artifact link and release notes.
**Acceptance:** successful release build and artifact verification. A CI build is not a substitute for physical-device testing.

## Working rules
- Work on `rebuild/eres-zero-foundation`; keep `main` and PRs #20–#22 untouched.
- Read the relevant ERES skill files and current official documentation before each technical phase.
- Review third-party templates for license, maintenance, compatibility and asset terms; use inspiration only unless adoption is justified.
- No dependency or Android permission is added without a documented reason.
- Report changed files, references/skills actually read, test results, and unverified items.
- Never report a phase as complete based only on code being written.
