# ERES v2 Rebuild — Phase 0 Status

Date: 2026-12-31
Branch: `rebuild/eres-v2-foundation`

## Completed in this branch
- Audited the default branch tree: 60 tracked files before this branch's additions.
- Confirmed the existing app is not an empty scaffold: it already has feature screens, services, Android templates, CI, security workflows, tests, and research notes.
- Reviewed the existing Flutter dependency manifest and documented current limitations from the project README.
- Reviewed official Flutter architecture, accessibility, animation, and performance guidance.
- Reviewed MIT-licensed design skill references: Anti-Slop UI, Mobile Design, and Universal UI Skills.
- Added seven focused ERES skills: rebuild orchestrator, mobile product design, anti-slop design, reference-first research, tool discovery, Flutter architecture, and UI preflight.
- Added rebuild blueprint, reference library, toolchain setup, local doctor script, and local verification script.
- Added a skills index.

## Current inventory
- 32 project-local Agent Skills.
- Existing Flutter app and feature modules retained pending a safe migration plan.
- Existing Android Kotlin templates and Python preparation script retained.
- Existing GitHub Actions workflows retained.

## Not completed / not verified
- No old application source files have been deleted yet.
- No Flutter package dependencies were changed in this phase.
- No local Flutter SDK, Android SDK, emulator, or physical device was available through this GitHub repository operation.
- `flutter pub get`, `dart format`, `flutter analyze`, `flutter test`, and APK build have not been executed here.
- No visual screenshot review or physical-device permission/background-voice test has been performed.
- Existing motion PR #1 remains separate and has not been merged into this branch.

## Next implementation gate
Before deleting or replacing any existing Dart/Kotlin/Python file:
1. Map imports, routes, platform-channel methods, tests, and CI references.
2. Add regression tests for behavior to preserve.
3. Move one feature at a time into the target architecture.
4. Remove obsolete files only after the replacement compiles and tests pass.
