# ERES zero-based rebuild — baseline audit

Date: 2026-12-31  
Repository: `islomjonsaidvaliyev-svg/ERES-AI`  
New branch: `rebuild/eres-v2-zero`  
Base: `main`

## Safety of the restart

This branch was created from `main` as a fresh implementation line. Existing main history and PRs #20, #21, #22 and #23 are not deleted, rewritten or merged by this restart.

## Main branch baseline observed

- Flutter / Material 3 app, package name `eres_ai`, version `0.7.0+7`.
- Dependencies include `google_generative_ai`, image picker, secure storage, shared preferences, speech-to-text, TTS and local notifications.
- README describes Gemini chat and a locally stored provider key.
- README also describes partial local Android commands, push-to-talk and an experimental Vosk foreground voice service.
- README explicitly states that full autonomous agent tools, durable cross-session memory and web-connected retrieval are not implemented; Agents screen is a preview.
- Current baseline mixes legacy features and cloud-provider assumptions; the new branch must not assume these are production-ready.

## Migration decisions

- Do not carry Gemini API-key onboarding into the teen-facing app. Review current provider age/terms and data policy before any remote provider is enabled.
- Preserve useful Android-only actions after security/permission review; do not carry over background voice as a guaranteed feature.
- Reuse code only after inspecting its implementation, dependencies, license, permissions, tests and behavior.
- Keep the old main branch as a recoverable reference. Rebuild modules incrementally on this branch.
- No destructive force-push or automatic merge.

## Stage 0 exit criteria

- [x] New branch from main created.
- [x] Main README and pubspec baseline inspected.
- [x] Legacy features and documented limitations recorded.
- [x] Master product specification created.
- [ ] Audit Android manifest, Gradle, generated platform scripts and all existing Dart feature files.
- [ ] Inventory existing tests, CI, permissions, packages and licenses.
- [ ] Confirm target device constraints and local inference options before choosing model sizes.
- [ ] Complete design research and record source links/licenses.
- [ ] Approve Stage 1 design tokens and screen specifications before UI implementation.

## Current status

This is a clean branch and planning baseline, not a completed app. No claim is made that the agent, image/video generation, 4K pipeline or release APK is implemented.
