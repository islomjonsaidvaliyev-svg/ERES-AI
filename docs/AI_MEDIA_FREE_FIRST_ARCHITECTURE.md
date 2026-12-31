# ERES — Free-first AI Agent and Media Studio Architecture

Date: 2026-12-31  
Target: Android-first Flutter app, Termux-assisted local development  
Delivery: stages 1–6 implement; stage 7 tests/QA; stage 8 release APK

## 1. Product outcome

ERES is a personal AI Agent OS with:
- A premium adaptive Home workspace and ERES Core visualization.
- Chat and a bounded tool-using agent runtime.
- Local-first memory, tasks and user-approved Android actions.
- Voice input/output and explicit microphone status.
- An Image Studio for image creation, variations, edits and exports.
- A Video Studio for text/image-to-video jobs, editing and export.
- A media library with original files, previews, metadata and job history.
- Light/dark themes, accessibility, reduced motion and responsive layouts.

The interface must be honest: a preview is not a working feature, a connected provider is not an available model, and an export size is not proof of native generation quality.

## 2. Free-first promise — what is and is not possible

There is no dependable cloud service that guarantees unlimited, high-quality, native 4K image/video generation through a free API with no account, no token and no rate limits.

Four different cases must not be confused:

1. **Free/open-source software:** the software may be free, but the hardware and electricity are not.
2. **Free cloud quota:** a provider may grant a limited number of requests; limits and eligibility can change.
3. **No-key local inference:** a model runs on hardware you control. No cloud API key is needed, but compute, storage, heat and battery are real constraints.
4. **Free website UI:** a website may offer a small free allowance in its browser UI but no supported public API. ERES must not scrape it, reverse-engineer private endpoints or automate around its limits.

ERES therefore uses local-first defaults and provider adapters. Remote media providers remain disabled until their terms, account eligibility, data policy, quota and cost are explicitly reviewed. No fake “unlimited free” claims.

## 3. Local text agent — no cloud API key

### Baseline
- Optional Ollama local server at `http://127.0.0.1:11434`.
- Use documented local API endpoints; local server requests do not require a cloud API key.
- Support health check, installed-model list, chat stream, cancel and timeout.
- Show “Local model” and “Offline” status clearly.
- Do not silently fall back to a cloud model.
- If the server is in Termux, it must be started by the user and Android may stop it under background/battery restrictions.

Official docs:
- https://docs.ollama.com/quickstart
- https://docs.ollama.com/api/openai-chat-completions
- https://docs.ollama.com/api/openai-responses
- https://docs.ollama.com/faq

### Android resource constraints
- Small quantized language models only; model download size and memory needs must be shown before download.
- Probe memory/storage and allow the user to select a smaller context.
- The phone may run small text models slowly; do not promise desktop-class reasoning.
- Model tool-calling support is capability-probed, never assumed.
- Keep a deterministic local command router for safe Android intents even when the model is unavailable.

## 4. Agent runtime

The model is not allowed to directly execute arbitrary actions. The app uses:
- Planner: turns a request into a short, visible plan.
- Tool registry: allowlisted typed tools with strict schemas.
- Policy gate: permission, risk and approval checks.
- Executor: bounded timeouts, cancellation, retry budget and idempotency.
- Memory repository: user-controlled local memory.
- Audit timeline: request, planned step, approval, tool result and failure.

Read-only tools can run after validation. Calls, messages, posting, deleting, purchases, changing device settings and sharing files require explicit confirmation. No hidden background actions.

## 5. Image Studio

### Provider contract
`ImageGenerationProvider` exposes:
- capabilities and model metadata;
- estimate/quote when available;
- submit, progress/poll, cancel and download;
- output dimensions, format, seed, model and provenance.

### UI
- Prompt and optional negative prompt (only if supported).
- Aspect ratio and supported resolution options.
- Reference image selection with preview and upload confirmation.
- Queue, progress, cancel, retry and history.
- Original/edited/upscaled versions are separate assets.
- Export metadata includes real pixel dimensions.

### Local mode
Local generation needs a compatible runtime and enough RAM/VRAM. ComfyUI supports node workflows for image, video, audio and 3D, but its typical use requires a separate capable host. A phone with around 7.5 GiB RAM must not be assumed capable of running large image/video diffusion models at useful speed. Do not download multi-gigabyte checkpoints automatically.

Official ComfyUI concepts:
- https://docs.comfy.org/basic-concepts/workflow

## 6. Video Studio

### Provider contract
`VideoGenerationProvider` exposes:
- text-to-video / image-to-video capabilities;
- model, duration, aspect ratio, native resolution and audio support;
- estimate, submit, poll, cancel and download.

Video jobs are asynchronous. Persist job IDs and recover progress after app restart. Use bounded polling/backoff. Keep generated source separate from edited timeline and final render.

### Video editor
- Timeline with clips, trim, split, reorder and audio tracks.
- Captions and titles, transitions and simple color controls.
- Preview quality separate from export quality.
- Save project manifest and preserve original media.
- Ask before remote upload, publishing or sharing.

## 7. What “4K” means

- **Native 4K generation:** the model itself produced 3840×2160 pixels.
- **AI upscaling:** a model estimates missing detail from a smaller source.
- **Ordinary scaling:** pixels are resized; it does not restore detail.
- **4K export:** the output file has 3840×2160 dimensions, but may originate from a lower-resolution source.

ERES must show the source and final resolution separately. Keep the original. Never badge a resized 720p clip as “native 4K”.

Use FFmpeg/Android media APIs for encoding and verification, not as proof of AI detail reconstruction. Verify dimensions, aspect ratio, frame rate, duration, audio sync, codec and decode success.

Official references:
- https://ffmpeg.org/ffmpeg.html
- https://ffmpeg.org/ffmpeg-scaler.html
- https://docs.flutter.dev/perf/ui-performance
- https://docs.flutter.dev/perf/best-practices
- https://docs.flutter.dev/perf/impeller

Flutter targets approximately 16 ms per frame at 60 Hz and 8 ms at 120 Hz. These are engineering budgets, not guaranteed device results. Profile on the real target phone.

## 8. API keys and account eligibility

- Local Ollama server: no cloud API key is needed.
- A remote provider may require an account, token, billing setup, age eligibility and usage limits.
- Never embed a provider master key in the APK. A mobile APK can be inspected.
- For personal provider keys, use platform secure storage and allow deletion; never print or commit the key.
- For shared app-wide cloud access, use a controlled backend broker with quotas and abuse prevention.
- Do not bypass age gates, payment gates, quotas, or provider terms.
- Do not submit private files or sensitive information to unpaid services without checking data-use terms.

**Google Gemini API / AI Studio is not an eligible route for this ERES target:** the current additional terms require the API user to be 18+ and prohibit API clients directed to or likely accessed by people under 18. Therefore this project must not instruct its teen developer to create/use that API key or ship Gemini API as the app's teen-facing provider. The existing Gemini integration is legacy and must be reviewed/replaced before enabling a teen-facing release.
Official terms: https://aistudio.google.com/docs/terms (Age Requirements and Use Restrictions).

## 9. Recommended staged implementation

### Stage 1 — Creative Design & Design System
- Finalize the Arctic Signal visual language and component library.
- Add Image Studio and Video Studio design prototypes, job states, media library and 4K metadata UI.
- Create design tokens, responsive layout and motion inventory.

### Stage 2 — App Architecture & Foundation
- Feature-first structure, repositories, provider interfaces, local database and secure settings.
- Local Ollama provider adapter with no cloud key.
- Remove cloud provider assumptions from app bootstrap.

### Stage 3 — Main UI & Navigation
- Home, Chat, Core, Workspace, Settings, Image Studio, Video Studio and Media Library.
- Real empty/loading/offline/error/permission states.

### Stage 4 — Motion & Interaction
- State-driven Core animation, screen transitions, timeline gestures, progress, feedback and reduced motion.
- Profile rendering performance on physical Android device.

### Stage 5 — Functional Systems
- Local text model, agent tool registry, local memory, speech, image/video provider interfaces and FFmpeg export.
- Remote provider integrations only after legal/account/terms review; no secret in client.

### Stage 6 — Integration & Polish
- End-to-end local workflows, job recovery, storage management, accessibility, privacy and security.

### Stage 7 — Full Testing & QA
- Unit, widget, integration, performance, visual, permission, offline and security tests.
- Verify native-vs-upscaled media metadata.

### Stage 8 — APK Build & Release
- Build and inspect release APK, install, launch and verify artifact.
- No APK claim before successful CI artifact and install check.

## 10. Acceptance criteria

- Chat works in local mode without a cloud token when Ollama is running.
- Local-only mode sends no prompt/file to a remote host.
- Agent cannot call tools outside the registry and cannot perform external side effects without approval.
- Image/video UI never fakes generation or resolution.
- Media job can resume after app restart or clearly reports expired/failed state.
- Export verifies actual output metadata and preserves original media.
- Reduced motion, large text, TalkBack, narrow screen and low-storage states are covered.
- 60/120Hz smoothness is measured in profile/release mode on the real device; no universal FPS promise.
- All dependencies and model weights have a reviewed license.
