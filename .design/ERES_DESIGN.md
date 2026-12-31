# ERES — Creative direction and design system

## Product identity
ERES is an Android-first personal assistant. It should feel like a focused, capable system interface: calm, precise, responsive, and personal without looking like a generic chatbot, admin dashboard, or game UI.

The ERES Core is an abstract light-form/orb. It is a visual identity, not a character and not a live status indicator. The interface must never imply that the microphone, AI provider, or background service is active unless the underlying service confirms it.

## Creative direction: Arctic Signal
- Primary mood: Arctic Blue, cool graphite, clear white space, and a restrained lavender secondary accent.
- Signature: one luminous Core orb with controlled depth; no competing glow elements.
- Surfaces: matte graphite in dark mode and cool white/blue-grey in light mode. Frosted glass is reserved for selected overlays, not every card.
- Composition: clear hierarchy, asymmetry used sparingly, one primary action per screen, purposeful negative space.
- Typography: strong compact headlines, readable Uzbek Latin body text, restrained uppercase metadata.
- Avoid: generic SaaS dashboard grids, excessive gradients, rainbow neon, decorative controls, mascot faces, and permanent high-area blur.

## Color tokens

### Dark
| Token | Hex | Role |
|---|---|---|
| ink | #0A111A | App canvas |
| darkSurface | #131F2C | Main surface |
| darkRaised | #1B2B3B | Raised surface |
| darkElevated | #22364A | Highest neutral surface |
| ice | #91D9FF | Primary accent |
| iceText | #E4F5FF | Main text |
| mutedDark | #A2B7C7 | Secondary text |
| outlineDark | #405B70 | Borders and dividers |

### Light
| Token | Hex | Role |
|---|---|---|
| canvas | #F3F7FB | App canvas |
| white | #FFFFFF | Main surface |
| lightRaised | #EAF2F9 | Raised surface |
| lightLavender | #F0EEFA | Optional quiet secondary surface |
| navy | #142638 | Main text |
| mutedLight | #536B7D | Secondary text |
| blue | #246B91 | Primary accent |
| lavender | #6E70A8 | Secondary accent |
| outlineLight | #7890A1 | Borders and dividers |

### Semantic status colors
- Success: #27815E
- Warning: #9A671B
- Error: #B7464E

Status must always be communicated with a label/icon/semantics as well as color. Listening, offline, permission denied, and processing need distinct states and copy. Never use the accent alone to imply state.

## Layout and component rules
- Design for compact widths first (320–440 logical px); adapt through constraints rather than device-specific dimensions.
- Use a consistent 4dp spacing rhythm; keep screen gutters around 20dp where content permits.
- Primary touch targets are at least 48dp.
- Use 18–24dp corner radii for major surfaces and smaller radii for controls.
- Prefer one hero composition and a small number of purposeful sections over repeating card grids.
- Every control must have a real action or be clearly marked as unavailable / planned.
- Support SafeArea, keyboard insets, system bars, large text, TalkBack and landscape layouts.
- Light/dark are paired semantic systems, not simple color inversions.
- Avoid expensive blur, particles and large-area continuous animation until profiled on target hardware.

## Screen direction
1. **Home:** identity header, concise welcome/context, Core visual, one primary action, and a short list of useful modules. Future features must be marked as planned rather than clickable fakes.
2. **Chat:** conversation-first layout, message history, composer, attachment affordance only when implemented, clear provider state and error/retry handling.
3. **Core:** explicit state machine for idle, listening, processing, speaking, offline, permission blocked, and stopped. Push-to-talk is the initial interaction.
4. **Workspace:** user-configurable widgets and task surfaces; do not pre-fill with fabricated metrics or demo data.
5. **Settings:** theme, provider configuration, privacy, voice permissions, data controls and diagnostics, each with clear explanations.

## Motion system
- Micro interaction: 120ms.
- Standard transition: 260ms.
- Emphasis transition: 420ms.
- Core idle breath: 3600ms, low amplitude and limited to the orb.
- Use staggered entrance only for first appearance; do not replay on every rebuild.
- Use fade/slide for destination continuity; no motion may delay input.
- Press feedback is subtle and immediate.
- Every continuous animation has a lifecycle owner and pauses/simplifies when offscreen or when reduced motion is enabled.
- Reduced-motion mode renders the stable end state and removes custom movement.
- The Core pulse never means listening, speaking, or processing.

## Required states for data-driven features
Every feature must specify: initial, loading, populated, empty, offline, permission denied, error, retry, disabled, and success states as applicable. Do not invent connection state or use fake placeholder values.

## Visual acceptance
- Check 320dp, 360dp, 390dp, and wide layout constraints.
- Check light/dark, 1.0–2.0 text scale, keyboard-open, and system insets.
- Inspect contrast, focus, semantics order, touch target sizes, clipping and scroll behavior.
- Capture actual screenshots when an emulator/device is available; source review alone is not visual QA.
- Record any unverified physical-device behavior explicitly.
