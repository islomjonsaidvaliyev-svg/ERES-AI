---
name: eres-project-workflow
description: Mandatory research, skill selection, staged implementation, licensing, and evidence-based QA workflow for every ERES development phase.
---

# ERES Project Workflow

## Before every phase
1. Read the current product spec and relevant existing implementation.
2. Identify the phase, affected user flows, data, Android permissions and failure states.
3. Read the relevant project `.agents/skills/*/SKILL.md` files.
4. Select external skills or upstream projects only when they materially help; inspect their README, exact skill/reference files, license, maintenance, platform support and asset/model terms.
5. Read current official Flutter/Android documentation for APIs and SDK-sensitive behavior.
6. Write a short plan with scope, design/architecture decisions, tests and acceptance criteria before changing code.

## Implementation
- Preserve existing working behavior unless the phase explicitly replaces it.
- Prefer Flutter/Android built-ins before adding dependencies.
- Do not copy code or assets without reviewing the exact license and required attribution.
- Keep third-party skill guidance distinct from third-party runtime code and binary assets.
- Use semantic design tokens; do not add isolated literal colors or a competing theme.
- Motion must have a purpose, a real state trigger, a lifecycle owner, an interruption path and a reduced-motion alternative.
- Do not add Rive/Lottie/physics libraries unless the interaction requires them and the package/assets have been reviewed.
- Every visible control must work, be disabled with a reason, or be labeled unavailable.
- Never claim device, performance, accessibility, network or security validation without evidence.

## Verification
1. Run focused unit/widget tests.
2. Run `flutter pub get`, `flutter analyze`, and `flutter test`.
3. Build the release APK in CI.
4. Review screenshots/goldens where available; code tests do not replace visual QA.
5. Run security/dependency checks relevant to the changes.
6. Separate automated results, emulator results and physical-device results in the report.

## Completion report
Record:
- skills and documentation actually read;
- external projects and exact licenses reviewed;
- files changed and reason;
- dependencies added/removed and why;
- tests/build/security/visual checks with pass/fail/not-run status;
- known limitations and next phase.
