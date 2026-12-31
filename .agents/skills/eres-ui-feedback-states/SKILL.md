---
name: eres-ui-feedback-states
description: Standardize ERES loading, empty, error, success, offline, notification, and progress animations.
---
# ERES Feedback States
- Create shared visual patterns for loading, empty, success, warning, error, offline, permission-needed, and unavailable states.
- Use skeletons only when content structure is known; otherwise use a compact progress indicator and clear status.
- Progress must reflect measured progress or be explicitly indeterminate.
- Success and completion animations occur only after a real success response.
- Errors remain actionable and explain retry or recovery where possible.
- Offline and provider-unavailable are distinct states.
- Snackbars/toasts must not hide primary controls or disappear before users can read them.
- Use motion sparingly and respect reduced-motion and screen-reader announcements.
- Verify loading cancellation, retry, repeated errors, and stale-state recovery.
