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
