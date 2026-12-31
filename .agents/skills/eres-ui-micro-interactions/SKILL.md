---
name: eres-ui-micro-interactions
description: Define consistent, accessible, state-aware micro-interactions for every interactive ERES UI element.
---
# ERES Micro-Interactions
## Scope
Apply interaction feedback to every meaningful control, not only the AI Core: buttons, icon buttons, navigation items, text fields, chips, switches, sliders, cards, lists, tabs, dialogs, bottom sheets, menus, snackbars, progress indicators, and gestures.
## Universal interaction contract
- Every interactive element has resting, pressed, focused, disabled, loading, success, and error states where applicable.
- Feedback must correspond to a real state change or action result; never animate success before the operation succeeds.
- Use consistent timing and easing tokens. Keep press feedback immediate; keep transitions short and interruptible.
- Provide tactile/visual feedback without delaying the action.
- Respect reduced motion, TalkBack semantics, keyboard focus, and comfortable touch targets.
- Avoid gratuitous bounce, shimmer, glow, particles, and continuous motion on ordinary controls.
- Avoid conflicting nested gesture recognizers and ensure Android back/scroll gestures remain predictable.
## Component coverage
- Buttons: press compression, release spring, loading morph, success/error confirmation.
- Icon buttons: subtle scale/tint feedback and clear selected state.
- Send action: send icon transitions to a compact sending state only after valid submission; disable duplicate sends; restore on failure; show sent state only after acknowledgement. Do not animate a message as delivered before the provider confirms it.
- Text fields: focus border/label transition, validation feedback, character/limit state, keyboard-safe layout.
- Switches: thumb travel and track color morph, with actual service state reflected.
- Navigation: selected indicator movement and restrained destination transition.
- Cards/list items: pressed surface feedback; swipe/drag only where the action is discoverable and reversible.
- Dialogs/sheets/menus: coherent enter/exit motion and focus restoration.
- Toasts/snackbars: appear, remain readable, dismiss without blocking.
- Loading/progress: reflect actual progress or indeterminate work honestly.
- Toggles/chips/tabs: animate selection, not the content meaning.
## QA
Create a component interaction matrix. Verify all states, interruption, rapid repeated taps, failure, offline mode, reduced motion, large text, TalkBack, and small-screen behavior.

## Full ERES motion coverage
Apply this motion map consistently across the entire app:
- App launch: restrained logo/core reveal, then content entrance; never delay usability for an intro.
- ERES Core: distinct idle, listening, wake-detected, processing, speaking, offline, paused, and error visual states driven by real service state.
- Navigation: selected-indicator glide, short page transitions, subtle shared-element continuity where stable.
- Chat: message arrival, streaming text cursor, typing indicator, message action reveal, copy feedback, retry, and send lifecycle.
- Composer: focus response, multiline growth, attachment preview entrance/removal, voice capture waveform, send morph, and keyboard-safe movement.
- Buttons: tactile press/release, async loading, success/error feedback, disabled state, and cancellation.
- Icons: coherent state morphs only where meaning changes; avoid arbitrary spinning icons.
- Switches and settings: thumb/track transition tied to confirmed setting state; permission rows show pending, granted, denied, and permanently denied states.
- Cards and lists: restrained press feedback, reorder/drag affordances, swipe reveal only when discoverable, reversible, and accessible.
- Dialogs, sheets, popovers, menus: coordinated entrance/exit, backdrop treatment, focus restoration, and system-back handling.
- Notifications and banners: enter/exit motion that preserves readability and does not cover important controls.
- Permission education: explain first, request on explicit tap, then reflect Android's actual result; never imply a permission is granted before the OS confirms it.
- Location, contacts, calendar, photos, phone, SMS, nearby devices, overlay, and system-settings features: animate status indicators only from actual permission/service results.
- Timers and progress: time-driven but lifecycle-safe; progress must reflect real values.
- Vision/media: image preview, scan frame, upload, processing, and result reveal with cancellation and error paths.
- Memory/planner/tools: add, edit, delete, search, and empty states with clear reversible feedback.
- Settings and theme: coordinated palette transition with reduced-motion fallback.
## Motion tokens
Centralize duration and easing tokens. Use short durations for taps and feedback, medium durations for navigation and state changes, and longer durations only for meaningful Core sequences. Avoid hard-coded inconsistent timings across widgets.
## Mandatory QA
Maintain a motion inventory listing each interactive component, states, trigger, actual underlying action, semantics, reduced-motion behavior, and test. Test repeated taps, interruption, app background/foreground, offline, permission denial, screen-reader use, and low-end Android performance.
