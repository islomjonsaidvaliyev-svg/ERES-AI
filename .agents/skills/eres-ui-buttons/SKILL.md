---
name: eres-ui-buttons
description: Design and implement ERES buttons and icon buttons with complete motion, async states, accessibility, and real action semantics.
---
# ERES Buttons
- Define primary, secondary, tertiary, destructive, text, floating, and icon-only button variants with consistent dimensions and semantic color roles.
- Every button must have a real callback or be visibly disabled with an explanation.
- Press: immediate subtle compression; release: restrained spring return. Do not over-scale or add cartoon bounce.
- Async action: prevent duplicate activation, show loading state, preserve context, then show success only after confirmed completion.
- Failure: return to actionable state and show a clear error; never leave a spinner indefinitely.
- Send button: validate message, handle empty input, send once, show sending progress, clear composer only when accepted by the app's send flow, restore draft on failure, and distinguish sent from delivered/read.
- Stop/listening controls must change the actual Android voice service, not only their appearance.
- Destructive actions require clear labels and confirmation when appropriate.
- Icon-only buttons require tooltip, semantic label, focus state, and accessible touch target.
- Respect reduced motion, text scaling, contrast, and TalkBack.
- Test rapid taps, network loss, timeout, cancellation, keyboard interaction, and navigation during pending work.
