---
name: eres-local-reminders
description: Build private on-device reminders and notifications in ERES with Flutter Local Notifications, including Android permission and scheduling behavior.
---

# ERES Local Reminders Skill

## Mission
Provide reminders that work locally on the user's device without an AI API key.

## Implementation checklist
1. Inspect the current Flutter and Android Gradle versions before selecting a plugin version.
2. Read the current plugin README and example app before implementation; do not rely on old blog posts.
3. Add only the required dependency and Android manifest permissions.
4. Initialize the notification plugin once during app startup and handle initialization errors.
5. Ask notification permission in context. Explain that Android 13+ may require notification permission.
6. For scheduled reminders, use timezone-aware scheduling and initialize the timezone database correctly. Do not assume the device timezone is UTC.
7. Explain exact-alarm restrictions on recent Android versions; prefer inexact scheduling unless precise timing is an explicit product requirement.
8. Persist reminder metadata locally and support listing, editing, cancelling, and deleting reminders.
9. Handle reboot behavior only if the selected plugin and Android permission model support it; test on a physical device.
10. Add tests for date/time conversion, past dates, duplicate IDs, cancellation, and permission denial.

## Privacy
- Keep reminder titles and notes on-device by default.
- Do not upload reminder text to the AI provider unless the user explicitly asks.
- Never schedule or publish a reminder silently from an ambiguous natural-language request; show the date and time for confirmation.

## Upstream reference
- https://github.com/MaikuB/flutter_local_notifications
