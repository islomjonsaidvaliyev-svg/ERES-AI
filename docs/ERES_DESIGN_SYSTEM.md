# ERES Design System

**Version:** 0.1.0 — initial specification  
**Stage:** 1

## 1. Semantic palette

| Token | Dark | Light | Purpose |
|---|---|---|---|
| brand | #78CFFF | #0872A8 | Brand and primary action |
| brandStrong | #A5E2FF | #08699D | High-emphasis brand state |
| brandSoft | #18394B | #DDF3FC | Selected / subtle surface |
| canvas | #0A1118 | #F4F8FB | App background |
| surface | #111C26 | #FFFFFF | Main card / panel |
| surfaceRaised | #192734 | #EAF1F6 | Raised panel / sheet |
| surfaceMuted | #0E1821 | #EDF3F7 | Secondary surface |
| border | #263846 | #D7E2E9 | Outline / divider |
| textPrimary | #F2F7FA | #12212C | Main text |
| textSecondary | #A8BAC7 | #536876 | Supporting text |
| textTertiary | #8295A3 | #5C6F7C | Metadata; verify contrast |
| success | #55C99A | #137A52 | Success |
| warning | #F2C36B | #9A6200 | Warning |
| danger | #F07880 | #C43D4B | Error / destructive |
| info | #78CFFF | #087EBA | Informational |

Contrast spot-check (sRGB relative luminance calculation): dark primary 17.59:1, dark secondary 9.50:1, dark tertiary 6.13:1, dark brand on canvas 11.00:1; light primary 15.37:1, light secondary 5.45:1, light tertiary 4.89:1, light brand on canvas 4.94:1, light success on canvas 5.00:1, light warning 4.77:1 and light danger 4.78:1. These are text-pair spot checks against the listed canvas/surface, not a full audit of every component or composited glass surface. Small text target: WCAG AA 4.5:1. Never communicate status by color alone.

## 2. Typography
Use one primary sans-serif family; a second is optional only for display numerals. Type scale:
- Display: 30–34sp, rare hero use.
- Title: 20–24sp.
- Heading: 16–18sp.
- Body: 14–16sp.
- Label: 12–13sp, metadata only.
Use tabular figures for counters/timers. Respect Android font scaling; reflow instead of clipping. User-facing language defaults to Uzbek Latin; keep standard technical terms unchanged.

## 3. Spacing and shape
8dp base rhythm with 4dp micro-adjustments: 4, 8, 12, 16, 24, 32, 40, 48, 64.
- Small controls: 10–12dp radius.
- Cards: 16–20dp.
- Sheets/panels: 24–28dp.
- Capsules: fully rounded.
Avoid outlining every nested element.

## 4. Glass and elevation
Prefer surface contrast and subtle borders over heavy shadows. Real blur is reserved for stationary chrome (floating navigation, modal overlay, pinned header). Scrolling cards use lightweight translucent fills, not backdrop blur. Never stack blurred layers. Recheck text contrast after compositing.

## 5. Adaptive layout
Measure available constraints using MediaQuery.sizeOf or LayoutBuilder. Do not infer layout from device name or orientation; do not lock orientation.
Initial bands (validate on real windows):
- Compact: under 600 logical dp — single-column priority, bottom navigation.
- Medium: 600–839 dp — wider cards, optional two-column dashboard.
- Expanded: 840 dp and above — navigation rail/sidebar and multi-column workspace.
Support split-screen, large text and changing window size.

### Home dashboard
Users can add, remove and rearrange widgets. Provide explicit edit mode, drag affordances and accessible move-up/move-down alternatives. Persist layout locally. Provide defaults and reset. Widget sizes use supported small/medium/large variants.

## 6. Component vocabulary
EresScaffold, EresTopBar, EresCard, EresPrimaryButton, EresIconButton, EresTextField, EresStatusBadge, EresBottomNavigation, EresAgentCapsule, EresOrb, EresApprovalSheet, EresEmptyState, EresLoadingState and EresErrorState.

Components expose semantic labels, enabled/loading states and keyboard/focus behavior. Business logic stays outside widgets.

## 7. Orb state language
| State | Visual | Motion |
|---|---|---|
| Idle | Stable Arctic core, quiet halo | No required loop |
| Listening | Active ring + mic indicator | Gentle response only while mic is truly active |
| Thinking | Layered core + activity indicator | Controlled motion only during a real request |
| Speaking | Waveform/ripple | Audio-reactive only with real audio-level data |
| Paused | Muted/static | None |
| Unavailable | Muted + explicit label | None |
| Error | Error accent + explanation | One brief acknowledgement only |

Never imply microphone access when it is off. Background wake-word is a separate opt-in feature with a visible foreground notification and stop control.

## 8. Motion language
Every animation answers: what changed, and where did it go?
Starting timing ranges; tune on physical Android hardware:
- Micro feedback: 100–160ms.
- Toggle/selection: 140–200ms.
- Component transition: 180–260ms.
- Sheet/dialog: 240–360ms.
- Route transition: 280–420ms.
- Stagger: 30–60ms.

Prefer transform/opacity and Flutter's built-in animation APIs. Keep transitions interruptible. Never block input. Avoid expensive blur/shadow work in animation frames. Do not animate every list item on scroll. Reduce large movement/parallax and ambient motion when reduced motion is enabled; retain clear static feedback.

## 9. Accessibility
Primary interactive targets at least 48×48 logical dp. Add meaningful Semantics labels/values, logical focus order, visible keyboard focus and large-text support. Every gesture has a button/menu alternative. Test TalkBack, contrast and reduced motion.

## 10. Theme contract
Palette values live in one palette layer and map to semantic tokens through ThemeExtension or an equivalent typed theme object. Dark/light share the same semantic contract. Persist theme choice locally. User accent choices must come from validated palettes. Avoid deprecated ColorScheme background/onBackground APIs; use current surface-based APIs. No palette literals inside feature widgets.

## 11. Stage boundary
Stage 1 delivers design direction, semantic tokens, component rules, orb state language, motion/accessibility/responsive rules and Agent Skills. It does not deliver working Flutter screens, navigation, model connections, Android controls, voice capture or media generation.
