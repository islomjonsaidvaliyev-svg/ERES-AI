# ERES — Product specification

Status: Phase 1 rebuild baseline, 2026-12-31
Platform: Android-first Flutter application
Primary language: Uzbek (Latin); Russian and English where a feature supports them
Product type: one universal personal assistant, local-first and modular

This document is the product source of truth for the rebuild. A visible screen or control does not count as a working feature until it is connected to a real capability and passes its applicable checks.

## Product direction

ERES is one universal personal assistant, not a collection of disconnected demo agents. It brings together AI chat, voice, local memory, Android-supported actions, productivity, web research, vision, files, and privacy controls. The product should feel premium and futuristic while remaining readable, responsive, accessible, and practical on Android phones.

## Design direction

- Brand palette: Arctic Blue, with restrained graphite and ice-blue accents.
- Visual character: Matte Premium + Frosted Glass, used selectively rather than on every surface.
- Signature: ERES Core, an abstract light-form visualization, never a human mascot.
- Motion: meaningful and state-driven; cinematic motion is rare, micro-interactions are fast, and reduced-motion mode remains fully usable.
- Themes: complete light and dark themes, following Android system preference by default.
- Layout: touch-first, responsive from compact phones to larger Android windows.
- Home: customizable workspace. Users can add/remove, reorder, resize, hide/show widgets, save layouts, and use multiple pages.
- Avoid generic equal-card grids, decorative icon tiles, arbitrary gradients, fake metrics, and controls without real actions.

## Navigation and modules

Main destinations: Home, Chat, Core/Voice, Workspace, and Settings. Secondary destinations include Agents, Models, Memory, Tasks, Automation, Files, Security, Activity, Skills, and Diagnostics. Navigation must be adapted to Android screen size and thumb reach; do not copy a desktop sidebar onto a phone unchanged.

## AI and agents

- One universal ERES agent with shared conversation context and user-controlled local memory.
- Capability areas: coding assistance, research, writing, analysis, and available tools.
- Provider/model selection is explicit. Do not silently switch providers or models.
- AI Studio: provider configuration, model selection, local/cloud distinction, secure API-key management, connection tests, and truthful status.
- Local AI: support a configurable Ollama or OpenAI-compatible endpoint. Do not assume a model/server is installed on the phone.
- Cloud providers: only show as connected after a real successful connection test.
- Separate model output from tool execution and Android actions. Consequential actions require user confirmation.

## Chat and files

- Chat supports text, images, supported files, voice input, code, Markdown, tables, and conversation history.
- Composer: text input, supported attachment picker, microphone, and send. Keep drafts on failure and prevent duplicate sends.
- Message actions: copy, retry/regenerate, speak where supported.
- Files workspace: preview and analysis only for formats with real parsers. Unsupported formats must be labeled clearly.
- Code help: explain errors, suggest fixes, and show a diff/preview before applying. No claim of a full IDE unless implemented.

## Voice

- Push-to-talk is the baseline. Wake-word/background listening is a separate opt-in feature.
- Voice states are distinct: idle, permission-needed, listening, command-captured, processing, speaking, offline, error, and stopped.
- Background microphone use requires Android's visible foreground-service notification and a Stop action.
- Wake-word detection must be local if advertised as offline, use a legitimately trained/licensed ERES phrase model, and be physically tested before being described as reliable.
- Do not bypass Android Force Stop, privacy indicators, permissions, battery restrictions, or OEM limits.
- Uzbek/Russian/English speech support depends on the installed speech services and model assets; do not promise unavailable languages.

## Memory and privacy

- Local conversation history and user-created notes with review, search, export, and delete controls.
- Do not silently retain sensitive information.
- Provider credentials belong in platform-backed secure storage, never ordinary preferences or source code.
- Explain when content leaves the device for a cloud provider.
- Cloud sync is opt-in; initial storage is local-first.
- Provide clear data export and deletion controls.

## Productivity and automation

- Tasks, reminders, daily planner, and focus tools.
- Basic automation: simple triggers, schedules, actions, enable/disable, and run history.
- Start background work only when needed and permitted by Android; account for battery and notification policies.
- Ask before sending, publishing, deleting, purchasing, or changing sensitive settings.

## Android control and security

- Use Android-supported APIs, intents, and permissions.
- Request permissions only when the user invokes the relevant feature, with an explanation first.
- Prefer system pickers and intents over broad permissions.
- Show permission states based on Android's actual response, not on UI toggles.
- Never claim unrestricted control over Android or bypass protected system boundaries.
- Calls and SMS should open the system dialer/composer for user review rather than sending silently.

## Reliability and quality

- Provide loading, empty, offline, permission-denied, error, and success states.
- Success feedback appears only after the real operation succeeds.
- Support system text scaling, TalkBack semantics, contrast, safe areas, keyboard insets, and Android back navigation.
- Reduce or disable nonessential motion when requested or when performance requires it.
- Keep implemented, experimental, and planned capabilities clearly distinguished.
- No API keys, signing keys, private tokens, or personal data in source control.

## Eight delivery phases

1. Product foundation: product spec, research, semantic design tokens, theme architecture, app shell.
2. Home and navigation: adaptive dashboard, user-customizable modules, navigation and state restoration.
3. ERES Core and motion: core states, motion tokens, meaningful transitions, reduced-motion and performance paths.
4. AI Brain: provider abstraction, Local/Cloud configuration, model selection, connection tests and privacy controls.
5. Voice: push-to-talk, TTS, voice studio, opt-in background lifecycle and wake-word evaluation.
6. Memory and files: local data, search, export/delete, file preview and supported document analysis.
7. Android control and security: permissions, safe intents, approval gates, diagnostics and automation.
8. Integration and release: complete tests, security scans, visual QA, physical-device checks and APK packaging.

## Phase 1 definition of done

- Product direction and feature boundaries are documented.
- Light/dark semantic tokens and shared Flutter themes exist.
- Palette pairs are contrast-checked and semantic states are distinguishable without color alone.
- Motion principles, layout breakpoints, spacing, shape and typography rules are documented.
- No unnecessary runtime package is added in the foundation phase.
- Theme tests and Flutter analysis pass.
- Visual screenshots are reviewed where the build/render environment permits; unverified device checks are explicitly listed.
