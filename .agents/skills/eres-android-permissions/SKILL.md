---
name: eres-android-permissions
description: Design and implement ERES Android runtime and special-access permissions using least privilege, clear disclosure, and user-controlled settings.
---
# ERES Android Permissions
## Core policy
- Never silently grant, request, or bypass Android permissions. Explain the feature and request access only when the user invokes it.
- Keep a permission registry with feature, Android permission/special access, reason, request timing, denial behavior, data retention, and tests.
- Request the narrowest permission possible. Prefer Android intents and system pickers over broad access.
- Show current state accurately: not requested, denied, permanently denied, granted, restricted by OS, or unavailable.
- Provide an in-app explanation and a button that opens the relevant Android settings page when special access is required.
- Do not treat an old permission grant or recent-use label as proof that a feature currently works.
- Never bypass Android Force Stop, privacy indicators, permission revocation, background restrictions, or OEM controls.
## Permission-specific guidance
- Display over other apps: use SYSTEM_ALERT_WINDOW special access only for a clearly user-enabled floating overlay; provide a persistent close control and do not imitate system dialogs.
- Modify system settings: use WRITE_SETTINGS special access only for specific settings the user asks to change; disclose exactly which setting is affected.
- Notifications: use POST_NOTIFICATIONS where required. Notification-listener access is a separate special access and must be opt-in with a clear explanation of what notification content is read.
- Location: request coarse or fine location only for a user-started location feature; avoid background location unless a separately justified feature truly needs it.
- Contacts: request read access only when user starts contact lookup; do not upload contacts to AI providers by default.
- Microphone: request record-audio only for active speech/wake-word feature; show Android microphone foreground-service notification and stop action; process offline audio locally when promised.
- SMS: avoid READ_SMS/RECEIVE_SMS/SEND_SMS for general assistant functionality. Prefer ACTION_SENDTO with editable system SMS composer. SMS permissions are restricted by Google Play policy and may require default-handler eligibility.
- Photos and videos: prefer Android Photo Picker and selected-item access over broad media permissions.
- Calendar: prefer Calendar Provider access only for in-app calendar integration; otherwise use calendar insert intents with user confirmation.
- Phone: prefer ACTION_DIAL. Do not request call-log or direct-call permissions for ordinary call assistance; any direct call action requires explicit user confirmation and applicable permission.
- Nearby devices: request only the relevant Bluetooth/nearby permission for a user-started device discovery or connection; do not scan continuously.
## Implementation and QA
- Check target SDK and Android version-specific permission rules before implementation.
- Keep permission declarations minimal in the manifest and explain each declaration in docs.
- Handle denial, permanent denial, one-time grants, revocation, app resume, and process recreation.
- Never infer permission state from UI toggle alone; query the Android OS and reflect actual service state.
- Test on a physical Android device and record Android version/OEM; CI build success is not runtime validation.
