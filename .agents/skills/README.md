# ERES Agent Skill Library

All ERES implementation work must read the relevant skill before changing a feature. Skills are concise project-specific operating instructions; they supplement official documentation and do not replace it.

## Mandatory entry points
- `eres-zero-rebuild` — research-first workflow, architecture, Android privacy and phase gates.
- `eres-ui-design` — overall visual language and screen composition.
- `eres-quality-engineering` — acceptance criteria, tests and verification evidence.

## Design, motion and accessibility
- `eres-ui-color-system`
- `eres-ui-layout`
- `eres-ui-navigation`
- `eres-ui-animation`
- `eres-ui-motion`
- `eres-smooth-motion`
- `eres-ui-accessibility`
- `eres-ui-performance`
- `eres-ui-visual-qa`

## Agent, AI and media
- `eres-ai-integration`
- `eres-agent-orchestration`
- `eres-local-ai-runtime`
- `eres-free-first-stack`
- `eres-image-generation`
- `eres-video-generation`
- `eres-4k-media-pipeline`
- `eres-media-security`
- `eres-android-media`

## Android, security and release
- `eres-android-security`
- `eres-flutter-release-qa`

## Required reading by task
| Task | Required skills |
|---|---|
| New screen or redesign | ui-design, color-system, layout, navigation, accessibility, visual-qa |
| Orb or motion | ui-animation, ui-motion, smooth-motion, accessibility, performance |
| Agent tools or memory | ai-integration, agent-orchestration, local-ai-runtime, android-security |
| Image generation | image-generation, free-first-stack, media-security, android-media |
| Video generation/export | video-generation, 4k-media-pipeline, media-security, android-media, performance |
| Provider credentials | ai-integration, media-security, free-first-stack |
| Release candidate | quality-engineering, flutter-release-qa, android-security, visual-qa |

## Research and license policy
- Prefer official Flutter, Android, Ollama, FFmpeg and ComfyUI documentation for API behavior.
- Review repository license, model license, model card, attribution and commercial-use restrictions before adopting external assets.
- Do not copy external source code, fonts, model weights or binary assets without checking their license.
- Record the exact docs and skills read in each phase report.
- Never claim a downloaded skill or dependency was used unless its contents were actually inspected.
