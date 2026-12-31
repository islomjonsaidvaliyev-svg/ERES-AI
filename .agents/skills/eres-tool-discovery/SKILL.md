---
name: eres-tool-discovery
description: Discover and classify tools, packages, plugins, build environments, and skills before attempting ERES development tasks.
---
# ERES Tool Discovery

## Required classification
For every requested capability, classify each candidate:
- AVAILABLE + EXECUTABLE: present in the current environment and can be run now.
- AVAILABLE + MANUAL: available but needs user action, local device access, or approval.
- REQUIRES USER SETUP: needs an SDK, API key, connected account, model, or permissions.
- NOT AVAILABLE: no supported tool is present.

## Workflow
1. Inspect repository dependencies, scripts, workflows, and installed skills.
2. Discover the current environment's tools; do not assume Android Studio, Flutter SDK, emulator, or Figma exists.
3. Prefer official tools and existing project dependencies.
4. Compare candidates by maintenance, license, platform support, binary/model size, privacy, performance, and Android compatibility.
5. Install only the minimum justified dependencies. Avoid redundant packages.
6. Verify installation by checking the manifest/lockfile and running the documented command.
7. Report anything that requires the user's Termux/device/API key separately.

## ERES-specific rules
- Agent Skills are development instructions; they do not add runtime app capabilities.
- Flutter packages add app dependencies; Android native services require manifest/build configuration and physical-device tests.
- Do not claim a tool was installed because a setup command was merely written.
- Do not claim Figma, Rive, Lottie, emulator, or physical-device execution unless the required app/assets/device were actually available.
- Never paste API keys into source or commit history.
