---
name: eres-productivity-tools
description: Implement and maintain ERES on-device productivity features: daily tasks, focus sessions, and quick calculations.
---

# ERES Productivity Tools Skill

## Product rules
- Keep planner data on-device using the existing SharedPreferences dependency.
- Planner actions must support create, complete/uncomplete, delete, empty state, loading state, and damaged-storage recovery.
- Do not silently sync planner content to a cloud or AI provider.
- Focus Timer must clearly distinguish focus and break modes, support pause/resume/reset, and dispose its Timer when the screen closes.
- Use a DateTime deadline to reduce drift when timer callbacks are delayed.
- State clearly that the first version does not guarantee a background alarm after the app process is closed.
- Quick Tools calculations run locally; handle divide-by-zero and non-finite results without crashing.
- Copy-to-clipboard must provide visible confirmation.

## UI and accessibility
- Use the ERES soft blue/lilac palette, Material 3 controls, readable contrast, and responsive layouts.
- Animate state transitions only where they clarify progress; honor reduced-motion settings.
- Ensure touch targets are comfortable and text scales without overflow.
- All visible controls must have working callbacks.

## Release QA
1. Run `flutter analyze --no-fatal-infos`.
2. Run `flutter test` and verify the Home shortcuts open all three pages.
3. Verify planner persistence across app restarts.
4. Check timer pause, resume, reset, and completion.
5. Test calculator arithmetic, decimal values, percentage, and division by zero.
6. Build the Android release APK and verify the uploaded artifact exists before calling it ready.
