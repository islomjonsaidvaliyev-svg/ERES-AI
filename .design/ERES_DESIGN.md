# ERES — Product and design decisions

## Product
ERES is an Android-first personal AI assistant. It should feel like a calm, capable system interface rather than a generic chatbot template.

## Approved visual identity — Obsidian Violet
- Obsidian Black #060508 is the primary app background.
- Charcoal Surface #1A191D is used for panels and elevated surfaces.
- Slate Border #2E2D33 defines quiet separation.
- Pure White #FFFFFF is reserved for primary text and high-priority icons.
- Muted Gray #8A8891 and Neutral Stone #B8B8B8 support secondary hierarchy.
- Electric Violet #9B30FF is the primary interactive accent.
- Deep Indigo-Violet #4A0E78 is a restrained secondary accent.
- Neon Magenta #D938A8 is rare (approximately 1% of visible accent usage), never a dominant gradient or surface.
- Coral Red #FF4B4B is reserved for errors and destructive warnings.

## Visual principles
- Dark-first; no white page backgrounds.
- Abstract ERES Core identity; no human mascot.
- Avoid generic purple gradients, constant glow, excessive glass blur, and decorative cards without hierarchy.
- Use violet to communicate active/selected/primary actions, not as a background wash.
- Prefer matte surfaces with clear depth and restrained edge lighting.

## Interaction and accessibility
- Design first for compact phone widths (320–440 logical px).
- Primary touch targets should be at least 48dp.
- Maintain readable contrast and support text scaling and TalkBack.
- Include loading, empty, error, offline, and populated states for data-driven regions.
- Animation must communicate state or identity; provide a reduced-motion path.
- Respect system insets, keyboard resizing, and Android back navigation.

## Engineering rules
- Keep features separated by domain.
- Keep secrets out of source control.
- Do not present a placeholder as a working integration.
- Add tests for pure models and business logic.
- Verify Flutter analyze, unit tests, APK build, and real-device behavior before claiming release readiness.

## Migration note
The approved theme tokens are introduced in Phase 1. Existing feature screens are migrated incrementally so their behavior and data flows can be regression-tested rather than replaced with a visual-only mockup.
