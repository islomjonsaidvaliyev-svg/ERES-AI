---
name: eres-anti-slop-design
description: Prevent generic AI-generated visual patterns in ERES while preserving its approved brand, behavior, and Flutter architecture.
---
# ERES Anti-Slop Design

## Principle
A design is generic when choices are made without product reasons. Gradients, glass, cards, animation, and bold color are allowed when they serve ERES and remain coherent.

## Precedence
1. User's explicit instruction.
2. Approved ERES design brief.
3. Existing coherent ERES tokens and product identity.
4. Supplied reference material.
5. Flutter/Android platform conventions.
6. This skill's defaults.

## Before coding
- Identify the product surface: home, conversation, settings, device control, memory, voice, or onboarding.
- Inspect existing screens and tokens.
- Choose one clear visual thesis and one signature moment.
- Define hierarchy, typography, palette roles, spacing, shape, surfaces, and motion.
- Record what changes and what must remain functionally identical.

## Visual-only boundary
For a visual-only request, do not alter business logic, routes, API calls, state semantics, persistence, permission handling, or event handlers without explicit authorization. For a full rebuild, functional changes are allowed only when they are part of the approved implementation plan and tested.

## Anti-pattern review
- Do not default to a centered hero + two buttons + gradient blob.
- Do not turn every section into the same rounded card.
- Do not use color alone to communicate status.
- Do not add decorative motion that competes with content.
- Do not hide real controls to improve a screenshot.
- Do not replace working functionality with static mock data.

## Final check
Review the full diff. Confirm every visible control is functional, design tokens are reused, responsive layouts work, and the result is still recognizably ERES.
