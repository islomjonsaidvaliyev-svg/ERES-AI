---
name: eres-ui-preflight
description: Run a binary pre-release check for ERES mobile screens, interactions, accessibility, motion, and Android behavior.
---
# ERES UI Preflight

Mark each applicable check PASS or FAIL; do not use "mostly done".

## Functionality
- [ ] Every visible control has a real callback and correct enabled/loading behavior.
- [ ] Async actions cannot be submitted repeatedly by rapid taps.
- [ ] Success appears only after the underlying operation succeeds.
- [ ] Error, retry, cancellation, and offline paths are understandable.
- [ ] Destructive/external actions have confirmation and safe cancellation.

## Mobile layout
- [ ] 320dp, 360dp, 393dp, and 440dp widths.
- [ ] Landscape and keyboard-open states.
- [ ] Safe areas, status/navigation bars, and Android back behavior.
- [ ] Large text does not clip essential content.
- [ ] Touch targets are at least 48dp.

## Accessibility and motion
- [ ] TalkBack labels, roles, values, and focus order.
- [ ] Contrast and non-color status cues.
- [ ] Reduced-motion mode removes nonessential movement.
- [ ] No continuous animation when off-screen or inactive.
- [ ] Motion communicates actual app/service state.

## Data and platform
- [ ] Loading, empty, populated, offline, and error states.
- [ ] Permission prompt rationale and denied/permanently denied flows.
- [ ] Android system actions use supported intents/APIs.
- [ ] User data survives process interruption where promised.
- [ ] Privacy and retention behavior are documented.

## Evidence
- [ ] flutter format
- [ ] flutter analyze
- [ ] flutter test
- [ ] Android build
- [ ] CI result
- [ ] Visual screenshots reviewed
- [ ] Physical-device checks completed where required

If evidence is unavailable, mark it NOT VERIFIED rather than PASS.
