# Stage 1 — Design Acceptance & Verification

Status: NOT PASSED — specification is documented; visual and device evidence is still required.
Branch: `rebuild/eres-v2-zero`

## Scope
Stage 1 validates design decisions and implementation-ready specifications. It does not claim a running app, APK, runtime animation, or device-level test. Flutter scaffolding and executable UI tests begin after this gate.

## Acceptance matrix
| Area | Required evidence | Current result |
|---|---|---|
| Creative direction | Product principles, visual direction, Home hierarchy and Orb art direction | Documented; owner review pending |
| Design tokens | Semantic color, typography, spacing, radius and elevation tokens | Documented in `docs/design/design-system.md` |
| Light/dark themes | Paired semantic mappings; no raw color scattered through components | Mappings documented; UI not implemented |
| Contrast | Text, icons, controls, focus, disabled and error states meet WCAG 2.2 AA targets | Six palette anchor pairs calculated; full UI pairings not measured |
| Adaptive Android | Compact phone layouts, insets, keyboard, orientation and larger screens specified | Rules documented; visual/device review pending |
| Orb | All eight states, truthful state source, labels and transition rules | Eight visual states and idle/orbit preview added; live audio/runtime wiring not implemented |
| Home | Widget add/remove/reorder/resize rules and empty/loading/error states | Phone-first Flutter visual preview added; widget management remains a design-only placeholder |
| Motion | Global tokens, component inventory, lifecycle, reduced-motion behavior and performance constraints | Motion specification documented; runtime not built |
| Accessibility | Semantics, touch targets, focus order, text scaling, contrast and reduced motion | Requirements documented; not verified on UI |
| Visual QA | Screenshots on representative Android sizes, light/dark review | Preview source added; screenshots and physical-device review pending |
| Build/test | Flutter analyze, unit/widget/golden tests on actual source | CI workflow added; run result not yet confirmed |

## Evidence recorded
- Creative direction: `docs/design/creative-direction.md`
- Semantic design tokens: `docs/design/design-system.md`
- Motion specification: `docs/design/motion-system.md`
- This acceptance matrix: `docs/qa/stage-1-acceptance.md`
- Isolated Flutter preview: `prototype/flutter_preview/`
- CI workflow: `.github/workflows/eres-stage1-preview.yml`

## Required design review cases
1. Light and dark theme: primary/secondary surfaces, text, borders, focus, disabled, success, warning, error.
2. Contrast: normal text >= 4.5:1; large text and meaningful non-text UI >= 3:1.
3. Orb: each state shown as a static frame and a transition storyboard; verify that no state implies an inactive permission or service is running.
4. Home: empty dashboard, one widget, dense dashboard, edit/reorder mode, remove confirmation, loading and error.
5. Adaptive: narrow Android phone, larger phone, landscape, keyboard visible, display cutout/system bars, 1.3–2.0 text scaling.
6. Motion: reduced motion enabled; app background/foreground; route leave/return; controller disposal; no perpetual off-screen tickers.
7. Interaction: pressed, focused, disabled, loading, success and failure states.

## Stage 1 exit criteria
- [ ] Project owner reviews and accepts the creative direction.
- [ ] Design token inventory reviewed and internally consistent.
- [ ] Contrast measurements recorded for both themes and actual UI pairings.
- [ ] Orb storyboard and Home visual prototype reviewed at phone size (preview source now available; owner review pending).
- [ ] Adaptive and accessibility review completed.
- [ ] Motion spec reviewed and accepted.
- [ ] Open issues resolved or explicitly deferred with rationale.
- [ ] Stage 1 status updated to ACCEPTED in README only after evidence exists.

## Stage 2 entry criteria
Stage 2 may begin only after all Stage 1 exit criteria are met, or the project owner explicitly accepts documented exceptions. Stage 2 produces Flutter project structure, dependency policy, app bootstrap, routing/state architecture, Local/Cloud brain interfaces, secure configuration boundaries, and automated CI checks. No provider secrets are committed.
