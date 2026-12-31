---
name: eres-android-security
description: Audit ERES Android security, permissions, exported components, secret handling, dependencies, and APKs. Use only for authorized testing of this ERES repository and its own builds.
---

# ERES Android Security Skill

## Mission
Perform defensive security reviews only on this ERES repository and APKs built from it. Never test third-party targets or attempt credential theft, persistence, stealth, or bypasses.

## Workflow
1. Read AndroidManifest.xml, Gradle files, Kotlin platform-channel handlers, Flutter permission requests, and secure-storage usage.
2. Check least-privilege permissions, exported components, intent validation, cleartext traffic, backup rules, WebView exposure, deep links, and pending intents.
3. Run the repository's GitHub Actions security workflow: Gitleaks for committed secrets, mobsfscan for Android source patterns, and OSV-Scanner for dependency advisories.
4. When an APK is available, run MobSF static analysis in a private, controlled environment. Do not upload private source or APKs to public scanners without explicit permission.
5. For dynamic testing, use only an owned emulator/device and ERES test account. Review runtime permissions, network/TLS behavior, local data, logs, and service lifecycle.
6. Classify each finding as confirmed, likely, or false positive; include file/line, impact, safe reproduction limited to the owned test app, and a minimal remediation.
7. Patch only confirmed issues, add a regression test, rerun Flutter tests and security scans, and report what remains unverified.

## Safety and quality gates
- Never print, copy, or commit real API keys, tokens, or personal data.
- If a secret is exposed, advise revocation/rotation; deleting the visible line is insufficient if it exists in Git history.
- Do not claim a dynamic penetration test from static scan output.
- Do not auto-upgrade dependencies without checking compatibility and changelogs.
- Preserve user confirmation for calls, SMS, calendar events, and other sensitive device actions.

## Upstream references
- OWASP Mobile Application Security Testing Guide: https://github.com/OWASP/owasp-mastg
- MobSF: https://github.com/MobSF/Mobile-Security-Framework-MobSF
- OSV-Scanner: https://github.com/google/osv-scanner
- Gitleaks: https://github.com/gitleaks/gitleaks
