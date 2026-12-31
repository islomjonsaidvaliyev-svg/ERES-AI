# ERES free/open-source capability toolkit

This document records the current tool choices and why ERES uses them. The goal is zero mandatory subscription cost, Android-first support, local execution where practical, and clear license boundaries.

## Integrated in the current source

| Capability | Implementation | API key required? | Boundary |
|---|---|---:|---|
| Speech-to-text | `speech_to_text` Flutter package | No ERES API key | Uses the Android speech service; language/offline support depends on device. Intended for short utterances, not always-on listening. |
| Text-to-speech | `flutter_tts` | No ERES API key | Uses installed Android TTS voices. |
| Runtime permissions | `permission_handler` | No | Requests microphone, notifications, and Contacts only when the relevant feature is enabled/used. |
| Secure provider key | `flutter_secure_storage` | User supplies their own key | Keeps each installation's provider key in Android secure storage. |
| Chat history | `shared_preferences` | No | Local chat history only; not a synced long-term memory system. |
| Alarm | Android `AlarmClock.ACTION_SET_ALARM` | No | Opens Clock UI; user saves the alarm. |
| App launch | Android package manager + intents | No | Limited to known package IDs; OEM package differences may require additional mappings. |
| Web search | Android `ACTION_WEB_SEARCH` / browser fallback | No | Opens search; does not fetch or summarize results inside ERES yet. |
| Contact lookup | Android `ContactsContract` via MethodChannel | No | Runs only after runtime Contacts permission; the user selects the matching contact. |
| Call | Android `ACTION_DIAL` | No | Opens the dialer; user initiates the call. |
| SMS | Android `ACTION_SENDTO` | No | Opens an editable SMS draft; user sends it. |
| Calendar reminder | Android `ACTION_INSERT` + CalendarContract | No | Opens an event form; user saves it. |

## Free upstream projects reviewed

- [csdcorp/speech_to_text](https://github.com/csdcorp/speech_to_text) — BSD-3-Clause. The upstream README describes speech recognition for commands and short phrases, not continuous always-on recognition.
- [dlutton/flutter_tts](https://github.com/dlutton/flutter_tts) — Flutter TTS plugin for Android and other platforms.
- [Baseflow/flutter-permission-handler](https://github.com/Baseflow/flutter-permission-handler) — cross-platform runtime permission handling; current project dependency is `permission_handler`.
- [MaikuB/flutter_local_notifications](https://github.com/MaikuB/flutter_local_notifications) — BSD-3-Clause local notification scheduling. Kept as a reviewed candidate, not yet integrated; exact-alarm and Android notification permissions need a separate implementation/test pass.
- [alphacep/vosk-api](https://github.com/alphacep/vosk-api) — Apache-2.0 offline speech recognition. The Android Vosk artifact is already included by the generated Android build.
- [takeoutfm/takeout_assistant](https://github.com/takeoutfm/takeout_assistant) — offline Android assistant reference using Vosk and Android intents.
- [msnilsen/openwakeword-android](https://github.com/msnilsen/openwakeword-android) — Apache-2.0 Android implementation code, but the pre-trained model assets have separate CC BY-NC-SA terms. Do not bundle those model assets into a commercial distribution without checking the asset terms. Built-in “Hey Jarvis” is not an ERES wake phrase.

## Selection rules

1. Prefer Android system intents for actions Android already owns (Clock, Dialer, SMS, Calendar). This avoids broad permissions and avoids pretending ERES completed an action when the system UI still needs confirmation.
2. Use a runtime permission only at the moment a user invokes the related feature.
3. Do not use cloud wake-word detection or upload raw microphone audio.
4. Do not label a wake phrase as reliable until it passes quiet-room, noisy-room, false-trigger, battery, and OEM background tests on physical Android devices.
5. Verify license terms for code and model/data assets separately. A permissive source-code license does not automatically license every model file in the repository.
6. Keep the AI provider key optional for local actions. General AI chat uses the individual installer's own provider key.

## Not yet implemented

- Scheduled ERES-owned local notifications and reminder database.
- Web result retrieval and in-chat citations/summaries.
- Full contact-name parsing from arbitrary Uzbek sentences (current flow asks for the contact name in a dialog).
- ERES-specific trained wake-word model and physical-device validation.
- Broad app discovery and OEM-specific app launch aliases.
- Long-term searchable memory and active multi-agent execution.

## References

- [Android intents and intent filters](https://developer.android.com/guide/components/intents-filters)
- [Android Contacts Provider](https://developer.android.com/identity/providers/contacts-provider)
- [Android Calendar Provider / intents](https://developer.android.com/identity/providers/calendar-provider)
- [Android foreground service types](https://developer.android.com/develop/background-work/services/fgs/service-types)
- [Android exact alarms](https://developer.android.com/develop/background-work/services/alarms)
