# ERES-AI

ERES is an Android-first personal AI assistant built with Flutter and Dart.

## Implemented foundation

- Flutter / Material 3 application shell.
- Rive runtime integration with a documented state contract; Lottie runtime registered for authored finite motion assets.
- ERES Core Rive runtime adapter with a reduced-motion fallback to the existing Flutter orb; the authored `.riv` asset is still pending.
- Redesigned animated Home dashboard with direct access to AI Chat, Vision AI, App Control, Memory Timeline, local Reminders, Background Voice, Daily Planner, Focus Timer, and Quick Tools.
- Google Gemini chat integration using the `google_generative_ai` package.
- Secure on-device API-key storage using `flutter_secure_storage`.
- Local chat history persistence using `shared_preferences`.
- Recent conversation turns are sent to Gemini for contextual replies.
- Push-to-talk speech input using the Android speech recognition service.
- Text-to-speech playback for individual ERES replies.
- Local Android actions that do not need an AI API key: open supported apps, launch web search, prepare an alarm in Clock, schedule private ERES notifications, search contacts after runtime permission, open the phone dialer, and prepare an SMS draft.
- GitHub Actions workflow for analysis, tests, and Android APK artifact generation.

## Configure Gemini

1. Create a Gemini API key from Google's AI developer tooling.
2. Run the app and open **Settings**.
3. Paste the API key into the Gemini provider panel and save it.
4. Open **Chat** and send a message.

The key is stored on the device using Android secure storage. Do not commit API keys to Git, README files, source code, or build logs. API availability, quotas, and any charges depend on the provider account and its current terms.

## Run locally

Install the Flutter stable SDK, then run:

```bash
flutter create --platforms=android .
python3 tool/prepare_android.py
flutter pub get
flutter analyze
flutter test
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

## Current limitations

The Gemini text-chat, basic voice input/output, and local Android action paths are implemented in source but still require a successful CI build and real-device verification. Speech recognition uses the device's available speech service; supported languages and offline availability depend on Android and installed speech services. Voice capture starts only after the user taps the microphone. Contact search requires the user to grant Contacts permission. ERES local reminders use Android notifications and approximate-time scheduling; notification permission and battery policies may affect delivery. Persistent cross-session assistant memory, web-connected answer retrieval, advanced agent tools, and full Android device automation are not implemented. The Focus Timer currently runs in the app UI and does not promise background notifications. The current Agents screen is a UI preview, not an active autonomous agent system.

## Voice setup and privacy

The first voice version is push-to-talk: tap the microphone, speak, tap again or wait for recognition to finish, review the transcribed text, then send it yourself. The app requests microphone permission through Android when needed. Speech recognition may use an online service depending on the device's configured speech provider; avoid dictating passwords or other sensitive information. The speaker icon on an assistant reply reads that reply using the Android text-to-speech engine. Available voices and Uzbek pronunciation depend on installed system voices.

The `tool/prepare_android.py` script adds microphone permission and speech-recognition intent visibility to the generated Android manifest during local setup and CI builds.

## Project principles

- Android-first, responsive layouts.
- Clear loading, empty, and error states.
- Respect system accessibility settings and reduced motion.
- Ask for user confirmation before external actions such as sending, publishing, deleting, or changing device settings.
- Never store provider secrets in source code.

## Security

Do not commit API keys, signing keys, passwords, or personal tokens. Use secure device storage for user-supplied provider keys and GitHub Actions Secrets for CI/CD credentials.

## Background voice assistant (Android)

The Android build generates a native Vosk-based voice foreground service through `tool/prepare_android.py`. This is an experimental, opt-in path rather than a guaranteed always-on assistant.

- Wake phrase candidate: **“Hey ERES”** using a Vosk phrase grammar over the Uzbek model. This is not a dedicated trained wake-word model and is not yet validated on a physical phone.
- First-use model download: approximately **51 MB**, downloaded once to the app's private files directory.
- Recognition: Vosk Uzbek small model, processed locally on the phone.
- Background mode: user must enable the Hey ERES switch on the Home screen while ERES is visible and grant microphone + notification permissions.
- Android shows an ongoing **ERES VOICE — MIKROFON FAOL** notification with a **STOP** action. The Home screen also shows the current service state and a Stop switch.
- Raw microphone audio is not saved or uploaded. Only the final recognized command is temporarily stored locally so the app can retrieve it after reopening.
- Android Force Stop, revoked permissions, battery restrictions, and some manufacturer power managers can stop the service. ERES does not bypass these controls.
- A partial wake lock is used while the user has explicitly enabled background listening; this can increase battery use.

### Current milestone boundary

This milestone contains the Android foreground service, offline Uzbek model download, phrase-grammar/command recognition pipeline, Home-screen controls, and a persistent microphone-active notification. It does **not** guarantee recognition while the app is backgrounded, execute every command from every app state, or provide a full Gemini voice conversation while the Flutter UI is closed. Background command delivery is currently handled when Chat is active or reopened. The phrase “Hey ERES” must be validated on real devices; if the Uzbek acoustic model does not reliably recognize it, a separately licensed dedicated model is required.

### Android generation

The CI workflow creates the Android platform directory and then runs:

```bash
python3 tool/prepare_android.py
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The Android service and activity templates live under `tool/android/`.


## Local phone commands (no AI key required)

The Chat screen checks a small set of common Uzbek commands before calling Gemini:

- “Soat 7:30 ga budilnik qo‘y” — opens the Android Clock alarm setup screen; review and save the alarm there. If no time is spoken, ERES asks you to choose one.
- “YouTube’ni och”, “Telegramni och”, “Chrome’ni och”, “Maps’ni och”, “Sozlamalarni och”, “Kalkulyatorni och”, or “Gmail’ni och” — opens the matching installed app.
- “Toshkent ob-havosini qidir” — opens a web search for the query.
- “+998… raqamiga telefon qil” — asks you to confirm the number and opens the dialer. ERES does not place the call itself.
- “+998… raqamiga ‘Salom’ deb yubor” — asks you to review/edit the recipient and text, then opens the SMS app. ERES never sends the SMS automatically.

These commands are handled locally by Android intents and do not require a Gemini key. Availability depends on the apps installed on the device. Contact-name lookup, messaging through third-party apps, and more advanced actions remain later milestones. Local ERES reminders are stored as scheduled Android notifications and can be reviewed or cancelled from the Home screen's Reminders control. AI chat and general reasoning still require the user to add their own provider API key; each installation stores its key locally in Android secure storage.


## Free and open-source Android capability stack

ERES prioritizes permissively licensed, free-to-use components and native Android intents. Review exact upstream licenses before redistributing third-party model assets.

- Flutter speech input: [csdcorp/speech_to_text](https://github.com/csdcorp/speech_to_text) (BSD-3-Clause). It is intended for short command/dictation sessions, not continuous always-on wake listening.
- Flutter speech output: [dlutton/flutter_tts](https://github.com/dlutton/flutter_tts).
- Offline speech engine: [alphacep/vosk-api](https://github.com/alphacep/vosk-api) and Android artifact `com.alphacephei:vosk-android` (Apache-2.0).
- Local notifications candidate: [MaikuB/flutter_local_notifications](https://github.com/MaikuB/flutter_local_notifications) (BSD-3-Clause). Integrate only after Android 13+ notification permission and Android 14+ exact-alarm behavior are tested.
- Contact access: current implementation uses Android `ContactsContract` through the app's native MethodChannel and requests `READ_CONTACTS` only when a user invokes contact lookup.
- Calendar reminders: current implementation opens the system Calendar insert screen; ERES does not write to a calendar silently.
- Wake-word research: [msnilsen/openwakeword-android](https://github.com/msnilsen/openwakeword-android) has Apache-2.0 code, but the upstream pre-trained wake-word model assets have separate CC BY-NC-SA terms. Do not bundle those assets in a commercial build without checking rights. Its built-in examples also do not provide the custom “Hey ERES” model.
- Offline assistant reference: [takeoutfm/takeout_assistant](https://github.com/takeoutfm/takeout_assistant) demonstrates Vosk and Android intent-based local actions.

### Current safety and privacy boundaries

- No microphone starts until the user enables voice mode and grants permission. Background listening must use a visible foreground-service notification and an in-app stop control.
- Contacts are queried only after an explicit call/SMS command and runtime permission approval.
- Calls open the Dialer; SMS opens a draft; Calendar opens an event form; alarms open the Clock form. The user confirms each action in Android.
- AI chat requires the user's own provider API key. Local Android commands do not require an API key.
- “Hey ERES” remains unverified on a physical phone. A wake phrase must not be advertised as working until a correctly licensed ERES-specific model and real-device tests are complete.


## Automated security review

The repository has a separate **ERES Security Audit** GitHub Actions workflow. It runs on pushes, pull requests, manual dispatch, and weekly schedule:

- **Gitleaks** checks the Git history for accidentally committed API keys, tokens, and passwords. If a real key is exposed, revoke/rotate it; deleting the line alone does not make a leaked key safe.
- **MobSF mobsfscan** checks the generated Android Kotlin/Manifest/XML sources and the native templates for known insecure mobile-code patterns. Its SARIF report is saved as a GitHub Actions artifact.
- **OSV-Scanner** checks the resolved Dart and other supported dependencies against known vulnerability advisories.

These are automated defensive checks for this repository, not proof that the app is unhackable. The MobSF source scanner does not test every Dart UI path or the running APK. A complete mobile assessment still needs the built APK, a controlled Android emulator/device, runtime permission and storage checks, and review of network traffic. Dynamic tests must only target ERES builds and systems we own or have explicit permission to assess.

Useful upstream projects:
- [MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF) — Android/iOS app static and dynamic security assessment.
- [mobsfscan](https://github.com/MobSF/mobsfscan) — source-level Android/iOS security checks for Kotlin, Java and Android XML.
- [OSV-Scanner](https://github.com/google/osv-scanner) — known dependency vulnerability scanning, including Dart ecosystem support.
- [Gitleaks](https://github.com/gitleaks/gitleaks) — exposed secret detection in Git history.


## ERES 0.4.0 — yangi modullar

- **Animated Avatar:** Home ekranida Flutter CustomPainter orqali chizilgan, yengil idle animatsiyali 2.5D cartoon avatar.
- **App Control:** qo‘llab-quvvatlanadigan Android ilovalarini foydalanuvchi bosishi bilan ochish. Qurilmada mavjud bo‘lmagan ilova haqida xatolik ko‘rsatiladi.
- **ERES Vision:** kamera yoki galereyadan tanlangan rasmni Gemini Vision orqali tahlil qilish. Rasm tahlil uchun Gemini API provideriga yuboriladi.
- **Memory Timeline:** foydalanuvchi qo‘lda kiritgan xotiralarni SharedPreferences ichida mahalliy saqlash, sana bo‘yicha ko‘rish va o‘chirish.
- Android release build uchun compileSdk 37 va core library desugaring sozlamalari build tayyorlash skriptiga qo‘shildi.


## ERES 0.6.0 — productivity tools

- **Daily Planner:** create, complete, and delete daily tasks. The task list is stored locally on the device with SharedPreferences.
- **Focus Timer:** 15/25/45-minute focus sessions, 5-minute breaks, pause, resume, and reset controls. The countdown is app-screen functionality; background alarm delivery is not included.
- **Quick Tools:** on-device calculator with addition, subtraction, multiplication, division, percentage, sign toggle, decimal input, and copy-result action.
- The three tools work without a Gemini API key and are accessible from the Home dashboard.


## ERES Productivity Hub (0.7.0)

Includes manual Smart Clipboard access, Quick Actions for Android settings, App Shortcuts, user-started Voice Commands, locally stored Smart Notes, user-triggered Routines with optional one-time reminders, and an ERES-only Notification Center. Routines do not auto-launch apps from the background; the user starts them. Notification Center shows ERES reminders and activity, not notifications from other apps.


## ERES v2 rebuild workspace

The rebuild is being developed on the `rebuild/eres-v2-foundation` branch. The existing application source is being audited and migrated incrementally rather than deleted blindly.

- [Rebuild blueprint](docs/ERES_REBUILD_BLUEPRINT.md)
- [Reference library and sample projects](docs/ERES_REFERENCE_LIBRARY.md)
- [Toolchain setup](docs/ERES_TOOLCHAIN_SETUP.md)
- [Agent Skills index](docs/ERES_SKILL_INDEX.md)
- [Phase 0 audit status](docs/ERES_REBUILD_STATUS.md)
- [File cleanup audit](docs/ERES_FILE_CLEANUP_AUDIT.md)

Check the local environment with `bash tool/eres_doctor.sh`. Run the configured local validation with `bash tool/verify.sh` when Flutter and the Android SDK are available.

The project-local Agent Skills are stored in `.agents/skills/`. They are development playbooks, not runtime Android features.


## ERES v2 — Phase 1 app foundation

The Phase 1 implementation branch is `rebuild/phase-1-app-foundation` (based on `rebuild/eres-v2-foundation`). It introduces the approved Obsidian Violet palette and shared Material 3 dark theme, applies the new theme to the app shell/Home foundation, and adds theme tests. The feature screens are being migrated in small, behavior-preserving slices; this branch is not yet a completed app-wide redesign. See `docs/ERES_REBUILD_STATUS.md` for scope and verification status.


## Phase 2 — Chat and Settings

Branch: `rebuild/phase-2-chat-settings` (based on `rebuild/phase-1-app-foundation`). Chat and Provider Settings have been migrated to the Obsidian Violet design tokens while preserving existing chat, voice, and secure API-key storage flows. See `docs/ERES_REBUILD_STATUS.md` for scope and verification status.


## Phase 3 — Voice, Vision and Memory

Branch: `rebuild/phase-3-voice-vision-memory` (based on `rebuild/phase-2-chat-settings`). The Home voice card, Vision page, and Memory Timeline have been migrated to Obsidian Violet tokens while preserving their existing service, image-analysis, and local-storage flows. See `docs/ERES_REBUILD_STATUS.md` for scope and verification status.


## Phase 4 — Planner, Productivity, Tools and Android Control

Branch: `rebuild/phase-4-planner-productivity-control` (based on `rebuild/phase-3-voice-vision-memory`). Daily Planner, Focus Timer, Quick Tools, Productivity Hub, and App Control have been migrated to the shared Obsidian Violet palette while preserving their existing local storage, timer, clipboard, speech, reminder, and app-launch flows. See `docs/ERES_REBUILD_STATUS.md` for scope and verification status.


## Phase 5 — Shared Motion System

Branch: `rebuild/phase-5-motion-system` (based on `rebuild/phase-4-planner-productivity-control`). Adds shared motion tokens, accessible press feedback, reveal transitions, status pulse, page transitions, and reduced-motion-aware ERES Core animation. Includes focused widget tests. See `docs/ERES_REBUILD_STATUS.md` for scope and verification status.
