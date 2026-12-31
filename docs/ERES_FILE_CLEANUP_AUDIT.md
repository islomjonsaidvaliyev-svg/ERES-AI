# ERES Repository File Audit

Baseline: `main` at `89c6767d84285f148848e759bbb7899879f3cbf7`
Audit date: 2026-12-31
Scope: 60 tracked files present on the default branch before the rebuild branch additions.

## Decision key
- **KEEP** — useful project source, research, CI, tests, or skill documentation.
- **REFACTOR** — keep behavior but move toward the target architecture.
- **REVIEW** — inspect imports, usage, license, and generated references before deciding.
- **REMOVE LATER** — only after proof of dead code and replacement tests.

## Keep
| Path/group | Decision | Reason |
|---|---|---|
| `.agents/skills/**` | KEEP | Existing ERES project skills are useful; add focused orchestration and QA skills rather than deleting them. |
| `.design/**` | KEEP | Existing ERES design, engineering research, and open-source toolkit decisions. |
| `.github/workflows/**` | KEEP + REVIEW | CI and security workflows are required; review their actual job steps before changing. |
| `docs/**` | KEEP + UPDATE | Existing behavior and limitation documentation must remain accurate. |
| `tool/android/*.kt.tpl` | KEEP + REVIEW | Android service/activity templates are consumed by the generator. |
| `tool/prepare_android.py` | KEEP + REVIEW | Generates Android project configuration; test before changing. |
| `analysis_options.yaml` | KEEP | Static analysis baseline. |
| `.gitignore`, `.gitleaks.toml` | KEEP | Build artifact and secret-scanning controls. |
| `pubspec.yaml` | KEEP + REVIEW | Current dependencies are in use; do not replace without import and compatibility checks. |
| `pubspec.lock` (if present) | KEEP | Reproducible dependency resolution. |

## Refactor in vertical slices
| Current path | Target responsibility | Migration note |
|---|---|---|
| `lib/main.dart` | App bootstrap, router, theme, dependency composition | Largest UI entrypoint; split only after routes/widgets are inventoried. |
| `lib/core/services/ai_service.dart` | Provider-neutral AI service/repository adapters | Preserve Gemini behavior; isolate SDK-specific types. |
| `lib/core/services/voice_service.dart` | Foreground STT/TTS session adapter | Keep distinct from background wake-word service. |
| `lib/core/services/background_voice_service.dart` | Flutter bridge for Android foreground voice service | Typed lifecycle, events, errors, and Stop contract. |
| `lib/core/services/device_command_service.dart` | Android action repository and parser | Keep system intents and explicit user confirmation. |
| `lib/core/services/local_reminder_service.dart` | Reminder repository/notification adapter | Add persistence and scheduling regression tests. |
| `lib/features/chat/**` | Chat presentation, state, models, persistence | Separate UI from provider and storage details. |
| `lib/features/control/**` | Device-control presentation and actions | Permission states and system-intent outcomes. |
| `lib/features/focus/**` | Focus timer feature | Lifecycle-safe timer and notification behavior. |
| `lib/features/memory/**` | Memory feature and structured persistence | Define user-controlled data model and deletion semantics. |
| `lib/features/planner/**` | Planner and reminders | Separate planner data from widgets. |
| `lib/features/productivity/**` | Productivity hub | Avoid duplicate timer/planner business logic. |
| `lib/features/settings/**` | Provider and app settings | Secure key storage, validation, theme, privacy. |
| `lib/features/tools/**` | Quick tools | Keep tools independently testable. |
| `lib/features/vision/**` | Media selection and image analysis | Handle cancellation, permissions, provider errors. |
| `lib/features/voice/**` | Voice UI | Render real service state; do not fake listening. |

## Review and expand tests
| Current path | Action |
|---|---|
| `test/chat_message_test.dart` | Keep; add serialization and provider-independent tests. |
| `test/local_reminder_service_test.dart` | Keep; add permission, timezone, scheduling, and cancellation tests. |
| `test/widget_test.dart` | Keep; split by feature and cover navigation plus all screen states. |

## Removal policy

No baseline file is marked for immediate deletion. Before removing any source:
1. Search all imports, route registrations, method-channel names, template references, scripts, workflows, and tests.
2. Add tests for the behavior being replaced.
3. Migrate callers.
4. Run formatting, analysis, tests, and Android build.
5. Remove only the now-unreferenced implementation and update docs in the same PR.

This audit is deliberately conservative: a generated Android template can look unused in the Dart import graph while still being required by CI.
