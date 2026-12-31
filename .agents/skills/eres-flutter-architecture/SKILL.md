---
name: eres-flutter-architecture
description: Structure ERES Flutter code using testable UI, state, repository, service, and Android platform boundaries.
---
# ERES Flutter Architecture

## Default structure
Follow Flutter's official separation-of-concerns guidance:
- Views: render UI and forward user events.
- ViewModels/controllers: transform repository state into immutable UI state.
- Repositories: source of truth for application data and coordinate services.
- Services: wrap APIs, databases, files, notifications, and Android platform calls.
- Optional domain/use-case layer only when workflows are genuinely complex or repeated.

## Rules
- Keep business logic out of widget build methods.
- Use unidirectional data flow and immutable state models.
- Inject services/repositories rather than creating global singletons in widgets.
- Keep AI provider clients behind a provider-neutral interface.
- Keep Android-only APIs behind typed platform-channel interfaces.
- Separate preferences from structured conversation/memory data.
- Use route names and typed arguments consistently.
- Avoid adding a state-management or routing package until the current architecture and version constraints have been reviewed.

## Testing
- Unit-test parsers, services, repositories, and ViewModels.
- Widget-test loading, empty, success, error, offline, disabled, and permission-denied states.
- Fake repositories and providers in tests; do not call live AI services from normal CI.
- Test Android method-channel errors and cancellation paths.
- Run format, analyze, tests, and Android build in CI.

## Refactor discipline
- Refactor one feature at a time.
- Keep behavior unchanged during pure architecture moves.
- Add regression tests before deleting an old implementation.
- Update imports and documentation in the same change.
