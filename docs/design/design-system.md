# ERES Design System

Status: Stage 1 specification — initial tokens; contrast and device review still required.
Source of truth: semantic tokens below. UI components must not hard-code raw palette values.

## 1. Color primitives

| Primitive | Value | Intended use |
|---|---|---|
| graphite-950 | #0B1118 | Dark app background |
| graphite-900 | #121D29 | Dark base surface |
| graphite-800 | #1A2A3A | Dark elevated surface |
| graphite-700 | #26394B | Dark border / separator |
| graphite-100 | #EAF1F7 | Light elevated surface |
| graphite-50 | #F4F8FC | Light app background |
| white | #FFFFFF | Light base surface |
| arctic-400 | #69B7FF | Dark theme accent |
| arctic-700 | #145B96 | Light theme accent |
| text-dark-primary | #F4F8FC | Primary text on dark |
| text-dark-secondary | #B4C2D0 | Secondary text on dark |
| text-light-primary | #152536 | Primary text on light |
| text-light-secondary | #536779 | Secondary text on light |

## 2. Semantic color roles

Map primitives to semantic roles; components consume semantic roles only.

| Role | Dark mapping | Light mapping |
|---|---|---|
| background | graphite-950 | graphite-50 |
| surface | graphite-900 | white |
| surfaceContainer | graphite-800 | graphite-100 |
| surfaceHighest | graphite-700 | white |
| onBackground / onSurface | text-dark-primary | text-light-primary |
| onSurfaceVariant | text-dark-secondary | text-light-secondary |
| primary | arctic-400 | arctic-700 |
| onPrimary | graphite-950 | white |
| outline | graphite-700 | #AAB9C7 |
| error | #FF7777 | #B3261E |
| success | #62D6A5 | #16734A |
| warning | #FFD27A | #805500 |
| focus | arctic-400 | arctic-700 |

Status colors must be paired with text/icon labels. Do not use accent glow as the only indication of selection or status. Validate all semantic pairs in the rendered UI; anchor-pair contrast checks are not a substitute for measuring every component state.

## 3. Typography

Use the platform system sans-serif as the default for consistent Android rendering. Keep Uzbek Latin text readable and avoid overly condensed display faces.

| Token | Size / line height | Weight | Use |
|---|---:|---:|---|
| display | 32 / 40 sp | 700 | Rare hero heading |
| headline | 24 / 32 sp | 700 | Screen title |
| title | 20 / 28 sp | 600 | Card / section title |
| body | 16 / 24 sp | 400 | Main content |
| bodySmall | 14 / 20 sp | 400 | Supporting content |
| label | 12 / 16 sp | 600 | Compact metadata |

Respect system text scaling; do not clip or truncate essential instructions at larger text sizes.

## 4. Spacing, sizing and shape

Spacing base: 4 dp.
- xxs 4 dp; xs 8 dp; sm 12 dp; md 16 dp; lg 20 dp; xl 24 dp; 2xl 32 dp; 3xl 40 dp.
- Screen horizontal inset: 20 dp on compact phones, with responsive adjustment at wider widths.
- Minimum practical touch target: 48 × 48 dp.
- Card radius: 20 dp; large panel radius: 24 dp; input radius: 16 dp; compact control radius: 12 dp.
- Border: 1 dp semantic outline at low emphasis; increase contrast for focus and selected states.
- Elevation: prefer tonal surface layering; use shadows sparingly.

## 5. Layout and breakpoints

- Compact phone: one primary column; widgets stack vertically.
- Expanded phone / small tablet: two-column widget grid only when each card retains useful width.
- Landscape: preserve task composer and Orb visibility; avoid fixed-height layouts.
- Insets: use safe areas and keyboard insets; no controls behind system bars or IME.
- Dashboard grid: user can add, hide, remove, reorder and resize widgets; persist layout locally.
- Empty, loading, offline, permission-required, unavailable and error states must be designed for every data-driven card.

## 6. Themes

- Provide explicit light and dark theme mappings from the same semantic role set.
- Theme switching should not change the meaning of a role.
- Do not apply Android wallpaper dynamic colors automatically in the initial release; ERES brand tokens remain stable. A future user opt-in may be considered.
- Support system theme and manual override.
- Check high-contrast / accessibility settings and system text scaling.

## 7. Component states

Every interactive component must specify: default, pressed, focused, selected, disabled, loading, success and error where applicable.
- Buttons: primary, secondary, tonal, text and destructive.
- Fields: idle, focused, filled, validation error, disabled.
- Cards: default, selected, edit/reorder, loading, empty and error.
- Brain selector: Local active, Cloud active, Cloud confirmation, provider unavailable.
- Orb: Idle, Listening, Thinking, Speaking, Paused, Unavailable, Permission required, Error.
- Approval gate: pending, approved, rejected, expired; show exact action and destination before approval.

## 8. Motion references

Motion values and Orb choreography are defined in motion-system.md. All transitions must use shared tokens. The implementation must honor Android's reduced-animation preference and stop off-screen loops.

## 9. Contrast verification

Minimum targets:
- Normal text: 4.5:1.
- Large text: 3:1.
- Meaningful non-text controls and graphics: 3:1 against adjacent colors.

Initial palette anchor calculations (WCAG relative-luminance method):
| Foreground | Background | Ratio |
|---|---|---:|
| #F4F8FC | #0B1118 | 17.77:1 |
| #B4C2D0 | #0B1118 | 10.44:1 |
| #69B7FF | #071521 | 8.63:1 |
| #152536 | #F4F8FC | 14.58:1 |
| #536779 | #F4F8FC | 5.49:1 |
| #FFFFFF | #145B96 | 7.08:1 |

These calculations cover only the listed pairs. Measure actual component pairings, overlays, disabled states, focus rings, gradients and opacity blends before acceptance.

## 10. Flutter implementation mapping

- Theme: central ThemeData / ColorScheme and typed design-token classes.
- Avoid raw Color values inside feature widgets.
- Prefer Material 3 components where they fit; custom Orb and workspace cards must still expose semantics and focus behavior.
- Use implicit animation widgets for simple property transitions; use explicit controllers only for coordinated or repeating motion.
- Respect MediaQuery.disableAnimations; do not override the platform setting to force decorative motion.
- Keep animation controllers lifecycle-bound and pause them when the route/app is not visible.

## References
- Flutter animations: https://docs.flutter.dev/ui/animations
- Flutter implicit animations: https://docs.flutter.dev/ui/animations/implicit-animations
- Flutter MediaQueryData.disableAnimations: https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html
- Material 3 color roles: https://m3.material.io/styles/color/roles
