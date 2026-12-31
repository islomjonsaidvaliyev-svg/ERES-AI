# ERES Live Island — Android background companion

Status: specification only; native Android implementation and device QA are pending.

## Goal
Provide a compact, glanceable ERES surface while the main app is minimized, so users can follow an active assistant response or task without keeping the full app open.

## Product behavior
- Collapsed pill: ERES identity, current activity icon, and a short truthful status (Listening, Thinking, Speaking, Task running, Paused, Offline, or Error).
- Expanded panel: latest response preview, task progress, elapsed time where relevant, and clear actions such as Open ERES, Pause, Resume, Stop, or Dismiss.
- Response updates: show short text previews and a clear indication when more content is available in the app. Do not expose private conversation text on the lock screen by default.
- Multiple activities: prioritize the active voice session or user-selected task; never stack unreadable panels.
- Visual system: match ERES design tokens, safe-area/cutout behavior, touch target sizes, and reduced-motion preference.

## Android delivery strategy
1. Preferred in-app mode: a persistent, user-dismissible Android notification for active work, with notification actions and progress updates. Use a foreground service only for work that genuinely needs to continue while the app is not visible, and declare the correct service type and permissions for the actual work.
2. Optional floating Live Island: a small overlay above other apps, enabled only after a clear explanation and the user's explicit grant of Android's special “display over other apps” access. It must be possible to use ERES without this permission.
3. Fallback: if overlay access is denied or unavailable, keep the ongoing notification and in-app activity center fully usable.
4. Tapping the pill or notification opens the relevant ERES conversation/task and restores context.

## Lifecycle and platform limits
- Minimized/backgrounded is supported only while Android allows the foreground service/notification to run; device vendors may apply battery restrictions.
- Swiping ERES from Recents is not the same as Force stop, but behavior can vary by Android version and device vendor.
- Android Force stop, reboot before restart, revoked permissions, or system resource restrictions can stop background work. Never promise uninterrupted operation.
- Microphone capture must be explicit, visibly indicated, user-controlled, and stopped immediately when the user ends the session. Do not silently listen in the background.
- A foreground service is not a way to bypass Android privacy, permission, or background-execution rules.
- Do not use an overlay to imitate system UI, obscure other apps' controls, collect input from other apps, or display deceptive alerts.

## Privacy and control
- Explain why notifications, foreground execution, or overlay access are requested before opening Android settings.
- Overlay is optional and off by default.
- Provide visible Pause, Stop, and Dismiss controls.
- Lock-screen previews are private by default; offer a user-controlled preview setting.
- Show a persistent status while background work is active.
- Record only the minimum task metadata needed for continuity.

## Acceptance tests
- Notification mode works when the app is minimized and returns to the correct task.
- Overlay permission is optional; denial falls back cleanly to notifications.
- Pause, Stop, Dismiss and Open actions behave correctly.
- No microphone activity occurs without explicit user action.
- Force stop and permission revocation produce honest stopped/unavailable states.
- Test on supported Android versions and at least one physical device, including battery saver and screen-off cases.
- Verify TalkBack labels, large text, cutouts, contrast, and reduced motion.


## Live Agent interaction model

### Agent states and animation
- Idle: calm low-motion orb.
- Listening: animated audio waveform/ring while an explicitly started microphone session is active.
- Thinking: restrained rotating/pulsing indicator while a request is processing.
- Speaking: synchronized or approximate voice-output pulse; never imply audio is playing when it is not.
- Acting: task progress and current approved step.
- Waiting for approval: distinct paused state with a clear review action.
- Paused, Offline, Error, Stopped: truthful status with recovery action where possible.
- Respect Android reduced-motion and system animation settings; always pair animation with readable status text.

### Voice session behavior
- The user starts voice mode while ERES is visible; after microphone permission and a visible ongoing notification are established, the active session may continue while minimized where Android permits.
- Provide a persistent microphone indicator and one-tap Mute, Pause and End controls in the overlay/notification.
- A passive always-listening wake-word mode is not guaranteed and must not be promised. Android restricts starting microphone foreground services from the background; on modern Android versions microphone access is subject to while-in-use rules.
- Do not capture audio when voice mode is off. Do not auto-restart microphone capture after Force stop or permission revocation.

### Screen understanding and device actions
- Accessibility-based actions require the user to explicitly enable the service in Android Settings. Use only capabilities that are appropriate for the app's declared accessibility purpose and current Android/Google Play policy.
- Support only exposed, permitted UI actions; secure system surfaces, protected content, and some third-party app screens may be unavailable.
- Screen capture, when offered, uses Android MediaProjection with the system consent flow. Explain what is captured and provide a visible stop control.
- Before consequential actions (sending, posting, deleting, purchasing, changing security settings, or sharing data), show the exact action/target and require user approval.
- Never claim unrestricted or complete control over every screen or every app.

### Meaning of “closed”
- Minimized / moved to background: active supported session can continue with foreground notification and optional overlay.
- Swiped away from Recents: behavior is device/vendor-dependent; ongoing foreground work may continue, but must be tested.
- Force stop: Android stops app work; Live Agent, microphone and overlay actions stop until the user launches ERES again.
- Process reclaimed / battery saver: the system may stop work; restore only through permitted user-visible flows and report the interruption honestly.


## Full Live Island agent experience

The floating surface is the primary compact interface for an active ERES session, not merely a notification badge.

### Collapsed and expanded layouts
- Collapsed: ERES orb, truthful state animation, microphone/session indicator when applicable, and a concise status.
- Expanded: conversation response preview, user input control, voice mute/pause/end controls, current task and progress, and shortcuts to the relevant full ERES screen.
- The user can drag or reposition the overlay where Android permits, collapse it, dismiss it, or open the full app.
- Keep controls away from system gesture areas, display cutouts, and important controls in other apps. Do not obstruct other apps or impersonate Android system UI.

### Live conversation
- Text responses stream into the expanded panel only when the connected model actually provides them.
- Voice output displays Speaking only while audio output is active; Listening only while an explicitly started microphone session is active.
- Users can interrupt generation, mute audio, pause, end the session, or return to the full conversation.
- If the app loses connectivity or the process is stopped, show Offline/Interrupted/Stopped instead of a fake live state.

### Screen context and control
- “See my screen” is an explicit user-started screen-sharing session using Android MediaProjection consent. Display a persistent sharing indicator and a stop action in Live Island.
- “Help me operate this screen” uses the Android Accessibility service only after the user manually enables it in Settings and understands its purpose. Provide an in-app explanation, a link to the relevant settings page, a verified enabled/disabled state, and a clear way to turn it off.
- Use only screen content and actions that Android exposes and the user has authorized. Do not attempt to bypass secure windows, lock screens, authentication, protected media, or app security restrictions.
- Before a consequential action, show a confirmation card with the exact target and action. Require a separate user confirmation before sending, posting, deleting, purchasing, or changing security/privacy settings.
- Do not claim “full control of the entire phone”; actual capabilities vary by Android version, device, target app, and granted access.

### Background session lifecycle
- When minimized, supported work can continue through a correctly declared Android foreground service and ongoing notification, subject to Android policy and runtime restrictions.
- The optional overlay remains available only while its special access is granted and the process/service is alive.
- Force stop, user-ended session, revoked permission, or system termination must stop capture and action execution. Relaunch must be user-initiated where Android requires it.


## Live Island capability controls
- Expanded Live Island reads the same AI capability registry as the full app and shows current verified status for microphone, GigaAM, CAM++ profile, Uzbek speech output, wake phrase, GTCRN, voice separation, Accessibility screen control, OCR, and online AI.
- Provide compact quick actions for safe controls; complex setup opens the full ERES settings screen.
- A setting changed in the app or Live Island must update the other surface from the shared state source.
- Never show model readiness, permission grants, or voice enrollment as complete until verified at runtime.
- Voice samples and provider credentials are never displayed in the overlay.
