---
name: eres-ui-icons
description: Select, create, size, and implement a consistent icon system for ERES Flutter Android interfaces.
---
# ERES Icon System
- Use one coherent icon family and consistent stroke weight; prefer the project's existing icon dependency or Flutter Material Symbols when adequate.
- Icons must be semantically recognizable and consistent across Home, Chat, Control, Memory, Settings, notifications, and empty states.
- Do not use emoji as primary navigation or action icons.
- Do not place every icon inside a colored rounded-square tile; use direct-on-surface icons unless a container communicates a real state or grouping.
- Define standard sizes for navigation, inline actions, feature headers, and status indicators; align optical centers, not just bounding boxes.
- Every icon-only button needs a tooltip, semantic label, and accessible touch target.
- Use filled/outlined variants consistently for selected and unselected navigation states.
- Do not invent brand marks from unrelated third-party logos. ERES Core is the product identity; icons are supporting controls.
- Check contrast, RTL behavior if introduced, and rendering at Android display scales.
