---
name: eres-ui-inputs-composer
description: Design and implement animated ERES text inputs, chat composer, search, attachment, and voice input controls.
---
# ERES Inputs and Composer
- Text input focus uses a subtle border, label, or surface transition; do not move surrounding layout unexpectedly.
- Preserve drafts across navigation and recover text on send failure.
- Chat composer supports empty, typing, multiline, focused, disabled, sending, and error states.
- Send control is enabled only when valid content or a supported attachment exists.
- The send icon must animate into a sending state after activation, not before; prevent duplicate sends.
- Attachment and microphone actions show permission, selection, recording, upload, and failure states accurately.
- Keyboard insets, IME send behavior, multiline growth, and Android back dismissal must work.
- Do not clear text until the send operation is accepted; do not report delivery without provider acknowledgement.
- Provide semantics for labels, hints, errors, and character limits.
- Respect reduced motion and system text scaling.
