# ERES — Product and design decisions

## Product
ERES is an Android-first personal AI assistant. It should feel like a calm, capable system interface rather than a generic chatbot template.

## Design direction
- Light, cool-neutral surfaces with soft blue as a functional accent.
- Deep blue-grey text for readable hierarchy.
- One signature element: the animated ERES orb.
- Spacious but efficient mobile layout; avoid repeating decorative cards.
- Keep navigation and touch controls familiar to Android users.

## Interaction and accessibility
- Design first for compact phone widths (320–440 logical px).
- Primary touch targets should be at least 48dp.
- Maintain readable contrast and support text scaling.
- Include loading, empty, error, and populated states for data-driven regions.
- Animation must communicate state or identity; provide a reduced-motion path as motion features expand.
- Respect system insets, keyboard resizing, and Android back navigation.

## Current implemented scope
- Home dashboard and animated orb.
- Chat screen connected to Gemini when a user configures an API key.
- Local chat-history persistence.
- Provider settings with secure on-device API-key storage.
- Agents and settings navigation shell.

## Not yet implemented
- Speech recognition, text-to-speech, wake-word detection.
- Long-term semantic memory.
- Web search and agent tool execution.
- Android device automation.
- User approval workflow for external or irreversible actions.

## Engineering rules
- Keep features separated by domain.
- Keep secrets out of source control.
- Do not present a placeholder as a working integration.
- Add tests for pure models and business logic.
- Verify Flutter analyze, unit tests, APK build, and real-device behavior before claiming release readiness.
