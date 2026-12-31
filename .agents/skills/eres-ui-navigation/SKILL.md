---
name: eres-ui-navigation
description: Own ERES navigation structure, routes, deep links, back behavior, and navigation state.
---
# ERES Navigation
- Keep the main destinations clear: Home, Chat, Control, Memory, and Settings unless product scope is deliberately revised.
- Every navigation item must open a real route and show a truthful selected state.
- Preserve expected Android back behavior and restore sensible state after returning from a feature.
- Prevent duplicate routes and accidental data loss during navigation.
- Keep notification actions and deep links routed to a valid screen with safe fallback behavior.
- Test back, system back gesture, process recreation, and narrow-screen navigation.
