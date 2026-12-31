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
