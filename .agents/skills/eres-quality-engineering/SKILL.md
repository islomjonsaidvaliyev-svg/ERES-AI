---
name: eres-quality-engineering
description: Define implementation gates, regression coverage, visual QA, performance budgets and release evidence for ERES.
---
# ERES Quality Engineering
- Every feature has acceptance criteria before implementation.
- Add unit tests for business rules and repositories; widget tests for UI states; integration tests for platform and provider flows.
- Test offline, permission denied, loading, empty, error, retry, cancel, success and app restart states.
- Check semantics, text scale, contrast, touch targets, safe areas, keyboard, orientation and small-screen overflow.
- Measure startup, memory, battery and frame timing on real Android hardware where available.
- Run format, analyze, tests, dependency audit and secret scan in CI.
- Treat APK build, APK installation, and physical-device validation as three separate checks.
- Attach only verified logs/artifacts; never infer success from a queued or running workflow.
