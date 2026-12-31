# ERES Core Rive asset specification

Export the authored Rive file to `eres_core.riv` in this directory.

## Required editor structure

- Artboard: `ERES_Core` (set as the default artboard).
- State machine: the default state machine for the artboard.
- Default View Model with one String property named `state`.
- The state property values must be exactly: `idle`, `listening`, `thinking`, `working`, `success`, `error`, `paused`.

The state machine must transition based on the bound `state` property. Keep the idle loop restrained; listening/thinking/working loops should be active only while their real app states are active. Success and error should be short transitions that settle rather than loop.

## Visual direction

- Premium abstract energy core; no cartoon face or human mascot.
- Obsidian/charcoal foundation, white highlights, restrained electric violet accents.
- Layered depth, controlled specular highlights, fine energy filaments and precise motion.
- Transparent background; composition centered with safe margins for a 270dp mobile viewport.
- Provide a still/low-motion state for accessibility.

## Export and licensing

Export the `.riv` runtime file and retain the editable Rive source project separately. Record creator/source and license before shipping. Do not commit an empty or fake `.riv` placeholder.