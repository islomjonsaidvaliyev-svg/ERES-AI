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


## ERES Permission Center

Provide a dedicated, searchable permission dashboard. Each capability row must show: purpose, current verified state, whether it is optional/required for a specific feature, Android settings action, and a fallback when denied. Never display “Granted” based only on a previous tap; verify the live OS permission/service state.

### Permission groups
- Microphone: voice conversation and user-started voice commands.
- Notifications: ongoing agent status, task progress, and Live Island notification fallback.
- Contacts: find and select a contact by name; request only when the user invokes contact lookup.
- Phone: initiate calls through supported Android intents/roles; access call history only where the OS, permission model, and distribution policy permit it.
- Messages: read or reply only through supported Android roles/APIs and permissions. Do not assume unrestricted SMS access; explain any default-SMS-role requirement and offer share/compose fallback.
- Location: foreground location for navigation and contextual help; background location only for a user-enabled arrival/departure reminder that genuinely needs it.
- Calendar: view/create events only after the relevant access is granted.
- Photos and media: prefer Android Photo Picker; request broader media access only when a specific feature genuinely requires it.
- Nearby devices: Bluetooth headset and supported nearby-device connections.
- Display over other apps: optional floating Live Island overlay.
- Accessibility: optional user-enabled service for supported UI assistance; explain its scope and limitations before opening Settings.
- Screen capture: per-session Android MediaProjection consent, with a visible sharing indicator and stop action.
- Background execution: correctly declared foreground service and ongoing notification for eligible active work.
- Auto-start/background allowance: manufacturer-specific guidance only where available; never promise that this overrides Android background limits.

### Permission UX rules
- Ask just in time, after the user invokes the feature, not as a wall of requests on first launch.
- Explain the concrete feature benefit before opening the Android system permission dialog/settings.
- Distinguish “Not requested”, “Granted”, “Denied”, “Permanently denied”, “Restricted by system”, and “Unavailable on this device”.
- Offer “Not now” and a usable fallback wherever possible.
- Provide a route to Android App info/settings to revoke permissions.
- Do not request call-log, SMS, background-location, broad photo, or accessibility access unless the corresponding feature is implemented, necessary, policy-compliant, and clearly explained.


## AI Capability Center and Live Island settings parity

The app and Live Island must use one shared capability registry and one source of truth for status. Settings changed in either surface must be reflected in the other. The expanded Live Island may expose quick controls and concise diagnostics; detailed enrollment, permissions, model configuration, privacy explanations, and troubleshooting open the full in-app settings screen.

### Capability inventory
The following is the user's initial example state, not a hard-coded claim about runtime:
1. Microphone — permission required.
2. Speech recognition (GigaAM) — offline model marked ready; verify model files and runtime before showing Ready.
3. Owner voice profile (CAM++) — voice sample enrollment required.
4. Speech output (“Gapiring”) — Uzbek offline output marked ready; verify installed voice/model and successful playback.
5. Wake phrase (“Yujin eshit”) — voice adaptation/calibration required; do not show active until setup and explicit enablement are complete.
6. Noise suppression (GTCRN) — currently disabled; enable only after model availability and audio pipeline checks.
7. Voice separation — owner sample/enrollment required; do not claim speaker separation until tested.
8. Screen control — Android Accessibility service must be manually enabled by the user; explain scope and limitations.
9. On-screen text (OCR) — marked ready; verify the OCR engine is available and returns results.
10. Online AI — currently disabled; configure a provider/model and clearly disclose when user content will be sent to a cloud service.

### Status model
- Ready: runtime dependency and required permission are verified and a capability health check succeeds.
- Setup required: a concrete user action remains (permission, voice enrollment, calibration, or configuration).
- Off: user has disabled an optional feature.
- Unavailable: device, model, Android version, or policy does not support it.
- Error: a previously configured capability failed its latest health check.
- Never infer Ready from a static preference flag or display a success count from the example inventory.
- Dashboard totals are computed from live registry states; the example 3 Ready / 5 Setup required / 2 Off is illustrative only.

### Shared controls and data
- Capability state, selected local/cloud route, voice enrollment completion, and user preference are shared between the full app and Live Island.
- Live Island quick actions: open capability settings, enable/disable eligible optional processing, mute/unmute active voice session, pause/end voice session, and show the current agent state.
- Sensitive setup flows (microphone permission, voice enrollment, Accessibility, screen capture, provider credentials) must open the full app or Android system UI; do not attempt to collect these through a cramped overlay.
- Changes take effect in both surfaces immediately after the authoritative state is verified.
- If the app is minimized, show only concise state and safe controls. Do not expose voice samples, credentials, full logs, or private conversation content by default.

### Voice profile safety and privacy
- CAM++ owner-voice matching and wake phrase personalization are convenience features, not reliable identity authentication or a substitute for device lock/security.
- Voice samples are sensitive biometric-like data: explain purpose, store locally where possible, provide delete/reset controls, and never upload without separate explicit disclosure and consent.
- Do not enroll or identify other people without their informed consent.
- Microphone capture must be visibly active only during an explicitly enabled session; no covert always-listening behavior.
