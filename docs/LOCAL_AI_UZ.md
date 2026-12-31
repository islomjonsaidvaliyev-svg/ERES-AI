# ERES — Android Local AI setup (Uzbek)

This setup keeps chat inference on the same Android phone. ERES does not bundle a large language model in the APK: install and run Ollama separately in Termux, then point ERES at the loopback URL.

## 1. Start Ollama in Termux

```bash
pkg update -y
pkg install ollama -y
ollama pull qwen2.5:1.5b
ollama serve
```

Keep the Termux session running while you use Local AI. If the package manager says the package is unavailable, do not install an unofficial binary; check the current Termux package source and the official Ollama Android/Linux support status first.

## 2. Configure ERES

Open **Settings → Local / Cloud AI connections** and set:

- Local server URL: `http://127.0.0.1:11434`
- Local model: `qwen2.5:1.5b`

Tap **Test Local server**. ERES checks Ollama's `/api/tags` endpoint and reports whether the selected model is installed. Then select **Local** on Home and send a test message in Uzbek.

## 3. Offline Uzbek voice input

The first time the microphone is used, ERES downloads the multilingual Whisper base model. After it has downloaded, transcription runs on the phone without sending microphone audio to a server. Grant microphone permission when Android asks.

- Tap the microphone to start listening.
- Speak Uzbek; partial text appears in the composer.
- Tap stop to finalize the transcription.
- Review the recognized text before sending it to the AI.

The initial model download requires an internet connection and storage. Keep enough free space available. Accuracy depends on microphone quality, background noise, pronunciation, and the model/device speed.

## 4. Uzbek voice output

ERES currently uses Android's installed Text-to-Speech engine for spoken replies. Uzbek output is available only if that engine has an Uzbek voice installed. If it does not, text chat and offline Whisper input still work; ERES reports the missing voice instead of silently speaking in another language.

## Privacy and safety

- Local AI requests use the phone's loopback address; non-loopback HTTP endpoints are rejected.
- Cloud AI is optional and requires a provider key. Cloud requests leave the phone.
- Conversation memory is stored locally in app preferences and can be cleared in **Settings → Local conversation memory**.
- Keep Termux and ERES on the same device. Android may stop background processes to save battery.