# Stage 1 — Design Acceptance & Verification

Status: NOT PASSED — documentation-only review is possible until Flutter UI exists.
Branch: `rebuild/eres-v2-zero`

## Scope
Stage 1 validates design decisions and implementation-ready specifications. It does not claim a running app, APK, runtime animation, or device-level test. Flutter scaffolding and executable UI tests begin after this gate.

## Acceptance matrix
| Area | Required evidence | Current result |
|---|---|---|
| Design tokens | semantic color, typography, spacing, radius, elevation tokens documented | Pending repository audit |
| Light/dark themes | paired semantic mappings; no raw color scattered through components | Pending repository audit |
| Contrast | text, icons, controls, focus, disabled and error states meet WCAG 2.2 AA targets (4.5:1 normal text; 3:1 large text and meaningful UI graphics) | Not measured |
| Adaptive Android | compact phone layouts, insets, keyboard, orientation and larger screens specified | Pending visual prototype |
| Orb | all eight states, truthful state source, labels and transition rules | Motion specification added; runtime not built |
| Home | widget add/remove/reorder/resize rules and empty/loading/error states | Pending visual prototype |
| Motion | global tokens, component inventory, lifecycle, reduced-motion behavior and performance constraints | Motion specification added |
| Accessibility | semantics, touch targets, focus order, text scaling, contrast and reduced motion | Not verified on UI |
| Visual QA | screenshots on representative Android sizes, light/dark review | Not possible before UI |
| Build/test | Flutter analyze, unit/widget/golden tests on actual source | Not applicable before scaffold |

## Required design review cases
1. Light and dark theme: primary/secondary surfaces, text, borders, focus, disabled, success, warning, error.
2. Contrast: normal text >= 4.5:1; large text and meaningful non-text UI >= 3:1.
3. Orb: each state shown as a static frame and a transition storyboard; verify that no state implies an inactive permission or service is running.
4. Home: empty dashboard, one widget, dense dashboard, edit/reorder mode, remove confirmation, loading and error.
5. Adaptive: narrow Android phone, larger phone, landscape, keyboard visible, display cutout/system bars, 1.3–2.0 text scaling.
6. Motion: reduced motion enabled; app background/foreground; route leave/return; controller disposal; no perpetual off-screen tickers.
7. Interaction: pressed, focused, disabled, loading, success and failure states.

## Stage 1 exit criteria
- [ ] Design token inventory reviewed and internally consistent.
- [ ] Contrast measurements recorded for both themes.
- [ ] Orb storyboard and Home visual prototype reviewed at phone size.
- [ ] Adaptive and accessibility review completed.
- [ ] Motion spec reviewed and accepted.
- [ ] Open issues resolved or explicitly deferred with rationale.
- [ ] Stage 1 status updated to ACCEPTED in README only after evidence exists.

## Stage 2 entry criteria
Stage 2 may begin only after all Stage 1 exit criteria are met, or the project owner explicitly accepts documented exceptions. Stage 2 produces Flutter project structure, dependency policy, app bootstrap, routing/state architecture, Local/Cloud brain interfaces, secure configuration boundaries, and automated CI checks. No provider secrets are committed.
