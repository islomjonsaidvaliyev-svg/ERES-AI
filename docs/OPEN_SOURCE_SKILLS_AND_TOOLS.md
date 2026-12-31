# ERES Open-source Skills and Tools

ERES keeps project-specific Agent Skills in .agents/skills/. The files in that directory are original ERES workflows written in the Agent Skills folder format. They are informed by public upstream documentation; they are not copied source code or bundled binaries.

## Added project skills

| Skill | Purpose |
|---|---|
| eres-android-security | Authorized Android security review and remediation workflow |
| eres-flutter-android-tools | Safe Flutter-to-Android device action integration |
| eres-local-reminders | On-device reminders and notification implementation |
| eres-ui-motion | Accessible mobile UI motion and background voice state |
| eres-productivity-tools | Daily Planner, Focus Timer, and Quick Tools implementation and QA |
| eres-flutter-release-qa | Flutter analysis, tests, APK build, and release verification |

## Upstream open-source projects reviewed

| Project | Intended use in ERES | License note |
|---|---|---|
| MobSF | Private APK static/dynamic security analysis | GPL-3.0-only; use as a separate tool, do not copy its code into ERES |
| OSV-Scanner | Dependency vulnerability scanning | Verify upstream license for the exact version used |
| Gitleaks | Detect secrets in source and Git history | Verify upstream license and action provenance |
| Flutter Local Notifications | Integrated for local ERES reminders and notification management | BSD-style license; retain upstream notices |
| flutter_timezone | Device-local timezone detection | Apache-2.0 |\n| timezone | IANA timezone database and conversion | BSD-3-Clause |\n| permission_handler | Runtime permission requests | Check package license and compatibility |
| speech_to_text | Foreground speech recognition | Check package license and platform limitations |
| flutter_tts | Text-to-speech | Check package license and platform limitations |
| Anthropic Skills | Agent Skills format and examples | Use as a format reference; respect individual skill licenses |

## Integration policy
- Prefer maintained, versioned packages and official documentation.
- Review license, transitive dependencies, maintenance status, Android SDK requirements, and privacy behavior before adding a package.
- Pin or constrain dependency versions and run OSV-Scanner after changes.
- Do not add binaries, model weights, or third-party skill bundles without reviewing their licenses.
- A skill file is instructions for an AI coding agent; it does not itself add a runtime capability to the Android app.

## Dedicated ERES skills

The following focused skills are installed under `.agents/skills/<skill-name>/SKILL.md`:

| Skill | Responsibility |
|---|---|
| eres-ui-design | Product visual direction and screen design |
| eres-ui-animation | Core animation, transitions, and motion states |
| eres-ui-icons | Icon family, sizing, semantics, and consistency |
| eres-ui-color-system | Light/dark palettes and semantic color tokens |
| eres-ui-typography | Type scale, Uzbek text rendering, and hierarchy |
| eres-ui-layout | Responsive Android layout and safe areas |
| eres-ui-navigation | Routes, back behavior, and navigation state |
| eres-ui-accessibility | TalkBack, semantics, contrast, and reduced motion |
| eres-voice-interaction | Voice UX, privacy, confirmations, and speech states |
| eres-android-background-voice | Microphone foreground service and wake-word lifecycle |
| eres-ai-integration | AI providers, tool routing, memory, and approvals |
| eres-ui-visual-qa | Screenshot-based visual and interaction review |
| eres-ui-performance | Rendering, startup, animation, and battery performance |
| eres-ui-content-voice | Uzbek interface language and truthful status copy |


| eres-ui-micro-interactions | Motion and state feedback for every interactive element |
| eres-ui-buttons | Button and icon-button behavior, including async send actions |
| eres-ui-inputs-composer | Chat composer, text fields, attachments, and voice input |
| eres-ui-feedback-states | Loading, success, error, offline, and empty-state motion |

These are original ERES-specific instructions informed by the public Flutter and UI skill projects reviewed during this work. They do not bundle upstream code or assets. A skill guides the coding agent; it does not itself implement a runtime feature.
