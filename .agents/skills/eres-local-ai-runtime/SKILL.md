---
name: eres-local-ai-runtime
description: Integrate no-key local language models into ERES with explicit offline status and resource-aware Android behavior.
---
# ERES Local AI Runtime
## Default mode
- Local-first: connect to a local inference server only when the user has explicitly configured and started it.
- For Ollama local server, use its documented local HTTP API at 127.0.0.1:11434; local requests do not require a cloud API key.
- Keep the base URL configurable and validate that it is loopback or a user-approved LAN address.
- Never silently switch from local processing to a cloud provider.
## Android constraints
- Treat local model inference on Android as best-effort; memory pressure, thermal throttling, storage and battery can make it slow.
- Prefer small quantized models and modest context lengths; show model download size before download.
- Do not download large models automatically or in the background without user consent.
- Detect server unavailable, model missing, out of memory, timeout and unsupported capability separately.
- If the model server runs in Termux, document that Termux and its server must remain running; Android may stop background processes.
## API adapter
- Define a provider interface: healthCheck, listModels, generate, stream, cancel, capabilities.
- Map local OpenAI-compatible chat endpoints without embedding real provider secrets.
- Do not assume all local models support tool calling, JSON mode, image input or streaming.
- Feature-gate unsupported capabilities based on model metadata and runtime probes.
## Privacy
- Local mode must keep prompts and files on device unless a user explicitly chooses a remote provider.
- Add an obvious Local/Cloud label to each conversation.
- Avoid logging prompts and generated private content.
## Tests
- Mock the local server for success, missing model, malformed response, stream interruption, server shutdown and timeout.
- Verify no network request leaves the device in local-only mode.
