# ERES Design System — Phase 1

## Design read

Reading this as: a personal productivity and assistant utility for an Android-first audience, with a calm premium technical interface.

**Screen thesis:** Home should let the user see the real ERES state and begin one useful action immediately. ERES Core is the product signature; it is not a mascot and must not imply an active microphone or AI process unless the service confirms that state.

## Design dials

- Design variance: 6/10 — distinctive product identity, but familiar Android controls.
- Motion intensity: 4/10 — calm by default; cinematic moments are rare.
- Information density: 5/10 — useful at phone width without dashboard clutter.
- Glass intensity: 3/10 — limited to bars, overlays and the Core stage; ordinary content uses clear surfaces.

## Color tokens

### Dark palette
| Role | Token | Value |
|---|---|---|
| App background | `deep` | `#0B1018` |
| Main surface | `surface` | `#182433` |
| Raised surface | `surfaceRaised` | `#213247` |
| Primary text | `textPrimaryDark` | `#D9F2FF` |
| Secondary text | `textSecondaryDark` | `#8FA9BC` |
| Primary action | `primaryDark` | `#8BD8FF` |
| On primary | `onPrimaryDark` | `#0B1018` |
| Outline | `outlineDark` | `#42627B` |

### Light palette
| Role | Token | Value |
|---|---|---|
| App background | `lightCanvas` | `#F2F8FC` |
| Main surface | `lightSurface` | `#FFFFFF` |
| Raised surface | `lightSurfaceRaised` | `#E8F3FA` |
| Primary text | `textPrimaryLight` | `#102131` |
| Secondary text | `textSecondaryLight` | `#526B7A` |
| Primary action | `primaryLight` | `#246B91` |
| On primary | `onPrimaryLight` | `#FFFFFF` |
| Outline | `outlineLight` | `#668397` |

### Semantic status roles
- Success: green with icon + text label.
- Warning: amber with icon + text label.
- Error: red with icon + text label.
- Listening: ice blue with explicit “Tinglayapman” label and microphone semantics.
- Offline: neutral/slate with explicit “Offline” label.
- Permission needed: warning role plus the permission name and next action.

Never use color alone to communicate a status.

### Contrast audit

Ratios below are computed using WCAG relative luminance for the selected token pairs. Body text target: at least 4.5:1; meaningful large text/icons and control boundaries target: at least 3:1.

| Foreground | Background | Ratio |
|---|---|---:|
| `#102131` | `#F2F8FC` | 15.27:1 |
| `#102131` | `#FFFFFF` | 16.36:1 |
| `#526B7A` | `#F2F8FC` | 5.24:1 |
| `#D9F2FF` | `#0B1018` | 16.43:1 |
| `#8FA9BC` | `#182433` | 6.40:1 |
| `#8BD8FF` | `#0B1018` | 12.13:1 |
| `#246B91` | `#FFFFFF` | 5.85:1 |
| `#246B91` | `#F2F8FC` | 5.47:1 |

Decorative translucent surfaces must be rechecked against their actual composited background; these solid-pair ratios do not certify every glass overlay.

## Typography

Use the Android system Roboto family for Phase 1. Define semantic roles rather than scattering arbitrary sizes:
- Display: 30–34sp, only for the main Core or a rare product moment.
- Screen title: 24–28sp.
- Section title: 16–20sp.
- Body: 14–16sp.
- Supporting: 12–14sp, still readable at system text scaling.
- Numeric/status: tabular figures where comparison or time alignment matters.

Keep Uzbek Latin spelling and apostrophes consistent. Do not force fixed heights around text. Test long labels and system font scaling.

## Spacing, shape and elevation

- Base spacing unit: 4dp.
- Spacing scale: 4, 8, 12, 16, 20, 24, 32, 40dp.
- Radius scale: 10, 14, 18, 22, 28dp.
- Elevation: 0–1dp for ordinary surfaces; 2–4dp for overlays; avoid stacked shadows.
- Main touch targets: at least 48×48dp with sufficient separation.
- Use cards only for distinct grouped or actionable content. Prefer lists, sections and whitespace to nested card grids.

## Motion tokens

| Tier | Duration | Purpose |
|---|---:|---|
| Micro | 100–180ms | Press, toggle, focus and acknowledgement |
| Standard | 220–360ms | Sheet, panel, navigation and state transition |
| Signature | 600–1000ms | Rare ERES Core/launch reveal only |

- Use ease-out for entrances and quicker exits.
- Touch-driven motion follows the finger and remains interruptible.
- No scale-from-zero, constant shimmer across many components, or fake progress.
- Every animation documents what changed, why it matters, its trigger, and its reduced-motion alternative.
- When Android reduced animations is enabled, replace nonessential movement with a short fade or immediate state change.
- Pause continuous Core animation when offscreen or inactive; profile on a real device before increasing particle/blur complexity.
- Never animate a listening/thinking/speaking state unless the underlying service reports it.

## Layout and navigation

- Compact: below 600dp.
- Medium: 600–840dp.
- Expanded: 840dp and above.
- Use `LayoutBuilder` for local composition and `MediaQuery` for window/accessibility settings.
- Respect SafeArea, keyboard insets, cutouts, system bars and Android back gestures.
- Mobile uses familiar bottom navigation for a small number of primary destinations; secondary destinations live in a clear secondary surface.
- Larger windows may use NavigationRail or a wider navigation pattern.
- Do not branch on device model names or assume portrait-only use.

## Component states

Every data region must define: loading, empty, populated, stale/offline, error and disabled where applicable. Every action needs a real callback, visible disabled reason, or explicit unavailable state. Success is shown only after confirmed completion.

## Visual QA checklist

- [ ] Compact width around 320dp and standard phone width.
- [ ] Large text scale and long Uzbek strings.
- [ ] Light and dark themes.
- [ ] Safe areas and keyboard-open layout.
- [ ] TalkBack labels, roles, states and reading order.
- [ ] Reduced-motion behavior.
- [ ] Idle, loading, offline, error and permission-denied states.
- [ ] Rendered screenshots inspected; if unavailable, mark visual verification as pending.
