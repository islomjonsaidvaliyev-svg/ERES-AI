# ERES UX Architecture

Status: planning specification; not implemented or accepted as production UI.

## Product shell
- Android-first Flutter application.
- Persistent top app identity and contextual status.
- Bottom navigation: Home, Agents, Tasks, Activity, Settings.
- Global assistant composer available from Home and task contexts.
- Navigation must preserve draft input and restore scroll/selection when returning.

## Screen inventory
1. Onboarding: welcome, language, theme, privacy summary, permissions explained separately.
2. Home: user-configurable widget grid; add/remove/reorder/resize; empty, loading, offline and error states.
3. Assistant: conversation, attachments, voice controls, streaming status, retry and stop.
4. Orb: eight states; accessible text status always accompanies animation.
5. Agents: agent list, capability, local/cloud route, availability, pause/resume.
6. Tasks: inbox, running, waiting-for-approval, completed, failed; detail, logs and retry.
7. Activity: chronological tool and task events with filters.
8. Memory: inspect, search, edit and delete stored items; explicit local/cloud scope.
9. Tools & integrations: connection status, granted scopes, revoke controls.
10. Approvals: preview exact action and destination, approve/reject; no silent posting, sending, spending or deployment.
11. Settings: appearance, language, accessibility, model routing, privacy, permissions, data export and diagnostics.
12. Diagnostics: model connectivity, storage, permissions, logs and safe troubleshooting.


13. Live Island: optional Android floating companion and persistent activity notification for minimized-app responses and running tasks.

## Background companion journey
- Start an assistant response or task -> explain background behavior -> show ongoing notification while active.
- User may optionally enable floating Live Island -> explain overlay access -> open Android special access settings -> verify grant -> show compact/expanded panel.
- Overlay denied or disabled -> continue with notification and Activity screen; no feature lockout.
- Pause/Stop/Dismiss -> immediately update service, notification, and overlay state.
- Force stop or revoked access -> report stopped/unavailable honestly; never imply continuous operation.

## Core journeys
- First launch -> language/theme -> privacy explanation -> optional permissions -> Home.
- Ask assistant -> choose Local/Cloud route -> show route and data disclosure -> response.
- Start external action -> create approval request -> show exact content/target -> user approves -> execute -> record result.
- Offline -> explain unavailable cloud features -> keep local UI functional -> retry when connected.

## UX invariants
- No permission request without an immediately understandable feature reason.
- Cloud-bound content must be disclosed before transmission.
- Dangerous or irreversible actions require explicit review and confirmation.
- Loading, empty, offline, error and success states must be designed for every data-backed screen.
- Touch targets, contrast, semantics, keyboard/screen reader and reduced motion must be verified.
- Do not claim a model, microphone, phone control, or integration is connected unless runtime confirms it.

## Responsive rules
- Small phones: single column, bottom navigation, compact cards.
- Large phones/tablets: adaptive grid and optional navigation rail.
- Respect safe areas, system text scaling and display cutouts.
- Avoid fixed heights for content-bearing cards.

## Acceptance evidence required
- Figma or equivalent screen inventory and flow review.
- Flutter implementation of all listed primary screens.
- Widget tests for navigation, empty/error/loading states and approvals.
- Android screenshots at compact and large phone sizes.
- TalkBack, large text, contrast and reduced-motion review.
- End-to-end tests for Local/Cloud routing and approval gates.


## Live Agent capabilities and consent journeys
- Live Island is the compact interaction surface for an active agent session: collapsed orb/status and expanded response, task, and voice controls.
- Voice session: user explicitly starts -> microphone access is explained and granted -> visible listening indicator and Stop control remain available -> user ends session.
- Screen understanding: user explicitly starts screen sharing -> Android MediaProjection consent is completed -> persistent sharing indicator and Stop control remain visible.
- Screen operation: user reads the accessibility explanation -> manually enables Android Accessibility in Settings -> ERES verifies the state -> actions are limited to exposed, permitted UI elements.
- Consequential actions always require an exact-action confirmation; no silent send/post/delete/purchase/security changes.
- Minimized/background operation is supported only within Android foreground-service, microphone, overlay, and battery policies. Force stop ends active work.
