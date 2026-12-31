---
name: eres-media-security
description: Protect ERES provider credentials, user media, uploads, generated assets and local job metadata.
---
# ERES Media and Provider Security
- Never hardcode API keys in Flutter assets, Dart source, Android resources, Git history, logs or analytics.
- Mobile app secrets cannot be made truly secret once embedded in an APK. For shared app-wide provider access, use a server-side broker with rate limits and abuse controls; never ship a master key in the client.
- For personal keys, store through Android-backed secure storage, show masked values, allow removal and never echo them.
- Do not log prompt content, image bytes, video bytes, tokens or private file paths.
- Use HTTPS for remote services; validate certificates and reject cleartext traffic except explicitly configured local loopback development.
- Restrict file access to user-selected media via Android's picker/SAF; request broad media permissions only when strictly necessary.
- Show the destination and provider before uploading files.
- Delete temporary files and revoke access grants when jobs finish or are cancelled.
- Validate MIME type, file signature, file size, dimensions and duration.
- Keep user approval before public sharing, publication or external transmission.
- Test key removal, app backup behavior, logs, network errors and expired credentials.
