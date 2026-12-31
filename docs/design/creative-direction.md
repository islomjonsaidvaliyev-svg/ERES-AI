# ERES — Creative Direction

Status: Stage 1 working direction; project-owner review required.
Platform: Android-first, phone-first Flutter application.
Product: Personal AI Agent OS, not a generic chat wrapper.

## Product promise
ERES is one assistant runtime with two explicit brains:
- **Local Brain** — on-device inference when a compatible model is installed and device resources allow it.
- **Cloud Brain** — a user-selected remote provider, used only after the user chooses it and approves sending the relevant prompt or attachment.

The user must always understand which brain is active, what data will leave the device, and whether an action is only a draft or changes something outside ERES.

## Experience principles
1. **Calm capability:** powerful tools presented through a quiet, focused interface.
2. **Truthful state:** the Orb reflects real runtime, audio and permission states; it never pretends to listen, think, speak or execute.
3. **Local-first privacy:** Local is the default. Cloud selection and data transfer are explicit.
4. **Human approval:** sending, publishing, deleting, spending and device-setting changes pause at an approval gate.
5. **Progressive disclosure:** show the next useful action first; keep advanced controls available without crowding Home.
6. **Personal workspace:** Home widgets can be added, removed, reordered, resized and hidden.
7. **Accessible motion:** animation supports comprehension and feedback, with a reduced-motion alternative for every nonessential effect.

## Visual direction — Arctic Blue / Graphite
A crisp, cool, technical atmosphere. Graphite and blue-grey surfaces carry most of the interface; Arctic Blue is reserved for primary actions, active states, focus and the ERES Orb. Avoid a saturated-neon look, excessive glow, noisy gradients and decorative glass blur behind every component.

### Palette anchors
- Dark foundation: #0B1118
- Dark surface: #121D29
- Elevated surface: #1A2A3A
- Light foundation: #F4F8FC
- Light surface: #FFFFFF
- Light elevated surface: #EAF1F7
- Arctic Blue (dark accent): #69B7FF
- Arctic Blue (light accent): #145B96
- Primary text dark: #F4F8FC
- Primary text light: #152536
- Secondary text dark: #B4C2D0
- Secondary text light: #536779

These are initial brand anchors, not permission to hard-code colors in widgets. Semantic roles and theme mappings live in the design system. Contrast must be measured for every actual foreground/background pair before Stage 1 is accepted.

## Home composition
1. **Top identity row:** ERES mark, concise greeting/context, profile and settings entry points.
2. **Brain status control:** Local/Cloud selection, current provider/model availability, privacy indicator and a clear explanation before switching to Cloud.
3. **Orb focus area:** one dominant stateful Orb with a text label and accessible action label.
4. **Universal task composer:** text entry, attachment affordance and voice affordance; no hidden automatic cloud routing.
5. **Adaptive widget canvas:** user-controlled cards for recent work, tasks, memory status, connected tools and agent activity. Empty state explains how to add a widget.
6. **Primary navigation:** Home, Agents/Activity, Workspace and Settings. Labels can be refined during owner review; navigation must remain reachable on compact Android screens.

## Orb art direction
- Form: clean circular core with a restrained layered ring system; avoid a literal robot face.
- Material: luminous but not glass-heavy; keep edge definition and contrast independent of glow.
- Idle: slow breathing, low amplitude.
- Listening: microphone-active ring and optional real input-level visualization.
- Thinking: indeterminate orbital movement, never a fabricated percentage.
- Speaking: real output-level visualization.
- Paused, unavailable, permission-required and error: static or one-shot transitions, with clear labels.
- The Orb is decorative in addition to its semantic state label; color or motion alone never communicates status.

## Component language
- Rounded geometry with consistent radii, not pill-shaped everything.
- Cards use clear surface separation, thin borders and restrained elevation.
- Primary buttons are high-contrast and easy to tap.
- Secondary actions are quiet but remain discoverable.
- Use blur only for a small number of overlay surfaces and only where it does not reduce legibility or performance.
- Icons must be consistent in stroke weight and paired with labels where meaning is not universal.

## Responsive and accessibility direction
- Design from a narrow Android phone width first; support larger phones and landscape without stretching content excessively.
- Respect status/navigation bars, cutouts, keyboard, system font scaling and display size.
- Target at least 48 dp interactive hit areas where practical.
- Support light and dark themes, text scaling, screen readers, logical focus order and Android reduced-animation settings.
- Never rely on color, glow, animation or sound alone to communicate an important state.

## Out of scope for Stage 1
- No provider API keys, OAuth flows or real model calls.
- No device automation or background microphone service.
- No claims of complete phone control.
- No production APK or release signing.
- No real external side effects; use clearly marked mock/demo states in design prototypes.

## Review questions for the project owner
- Approve Arctic Blue / Graphite as the baseline visual direction.
- Approve the Home information hierarchy and four-area navigation.
- Approve the Orb's restrained, state-driven visual identity.
- Record changes before freezing Stage 1 tokens.
