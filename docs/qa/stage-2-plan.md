# ERES Stage 2 — UX and Application Shell Plan

Status: planned; do not mark complete until implementation and QA evidence exists.

## Objective
Turn the Stage 1 visual direction into a complete, navigable, accessible Flutter application shell without pretending that AI services or device integrations are connected.

## Work packages
1. Navigation architecture and typed routes.
2. Design tokens, reusable controls, responsive layout primitives.
3. Onboarding and permission education.
4. Home dashboard with widget management.
5. Assistant conversation and composer states.
6. Agents, Tasks, Activity and Approvals screens.
7. Memory and Integrations screens.
8. Settings, accessibility and diagnostics.
9. Empty/loading/offline/error/success state coverage.
10. Android Live Island: ongoing notification, optional overlay, lifecycle handling, and privacy controls.
11. Widget, golden and Android integration tests.

## Quality gates
- No placeholder route presented as a finished feature.
- Every visible control has a real action or is explicitly disabled with an explanation.
- Approval gate must prevent external side effects until user confirmation.
- Cloud routing must show data disclosure before network transmission.
- Local routing must clearly report unavailable model status rather than simulate a response.
- Run formatter, analyzer, widget tests and Android build.
- Review on a physical Android phone and record screenshots/video evidence.

## Exit criteria
Stage 2 is accepted only when all primary screens are implemented, navigation and key journeys pass tests, no critical analyzer issues remain, and physical-device QA evidence is attached.


## Live Agent acceptance criteria
- Live Island has collapsed and expanded layouts with truthful listening/thinking/speaking/acting/paused/offline/error states.
- Active responses and task progress are visible while minimized when Android permits background execution.
- Voice capture is explicit, visibly indicated, and has immediate mute/end controls; no covert always-on listening.
- Screen viewing requires Android MediaProjection consent, visible active-sharing status, and a stop action.
- Accessibility-based UI operation requires manual enablement in Android Settings and remains limited by platform/app security.
- Sensitive or consequential actions require exact-target user confirmation.
- Overlay denial falls back to notification controls; force stop and revoked permissions stop active work.
- Physical-device tests cover minimized state, Recents dismissal, screen sharing, accessibility revocation, battery saver, and Android version differences.


## AI Capability Center acceptance criteria
- A dedicated capability dashboard lists the ten requested functions and their current runtime states.
- Status counts are computed dynamically; the example 3 Ready / 5 Setup required / 2 Off is not hard-coded.
- Full app and expanded Live Island show consistent capability state and safe quick controls.
- Complex or sensitive enrollment and Android permission flows open the full app/system settings.
- Local model readiness is verified by model-file/runtime checks; cloud AI remains clearly opt-in with data disclosure.
- Voice profile data has local-first handling, explicit enrollment, reset/delete controls, and is not treated as secure authentication.
