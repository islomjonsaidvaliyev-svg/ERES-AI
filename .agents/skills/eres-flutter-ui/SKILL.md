---
name: eres-flutter-ui
description: Implements ERES interfaces in Flutter using approved tokens, adaptive constraints, reusable components and testable view architecture. Use for all Flutter screen and UI component work.
---

# ERES Flutter UI Skill

## Required reading
- .agents/skills/eres-design-system/SKILL.md
- docs/ERES_DESIGN_SYSTEM.md
- https://docs.flutter.dev/app-architecture/recommendations
- https://docs.flutter.dev/ui/adaptive-responsive/general
- https://docs.flutter.dev/ui/accessibility

## Rules
1. Views render state; ViewModels hold UI logic; repositories own data; services wrap external systems.
2. Use dependency injection, immutable state and unidirectional data flow.
3. Use LayoutBuilder and MediaQuery.sizeOf for layout decisions.
4. Use small reusable widgets and lazy builders for large/unknown collections.
5. Keep theme tokens separate from feature UI.
6. Never use orientation or platform checks as substitutes for window constraints.
7. Preserve user input when a request fails.
8. Provide explicit loading, empty, error and unavailable states.
9. Check package maintenance, platform support, license and size before adding dependencies.
10. Never put API keys or private credentials in the APK or repository.
11. Test repositories/ViewModels, widgets and platform-critical flows separately.
12. No hidden microphone or background service behavior.

## Done means
No business logic in widgets, no hard-coded brand colors, no inaccessible gesture-only actions, no unverified platform claims, and flutter analyze plus relevant tests pass.
