# ERES Dual Brain Architecture

Status: approved product requirement for the zero-based rebuild.

## Core rule

ERES has one shared Agent Runtime and two selectable inference backends:
- **Local Brain** — inference on the user's device or a local trusted host.
- **Cloud Brain** — inference through a user-selected remote provider.

They are not two unrelated assistants. They share the same conversation model, agent planner, tool registry, permission policy, approval gates, memory interface and audit timeline. The selected backend performs model inference.

## Modes

### Local mode
- Default privacy-first mode.
- Uses a supported local runtime such as Ollama on loopback or a future on-device runtime.
- No provider API key is required for a local Ollama server.
- Works only while the local runtime and selected model are available.
- Must show model installed/not installed, runtime online/offline, estimated resource needs and download size before model installation.
- Never silently sends prompts to a cloud provider when Local is unavailable.
- If offline or the model is missing, explain the limitation and offer an explicit user choice to switch mode or install/configure a model.

### Cloud mode
- Uses a provider adapter chosen by the user and available under that provider's current terms.
- Requires network access and may require the user's own account, key, quota or payment.
- Never advertise a provider as free or unlimited unless current terms and quota substantiate it.
- Store user credentials only in platform-backed secure storage; never embed shared keys in the app or repository.
- Show provider, model, data destination, quota/usage information when available, and whether content leaves the device.
- Review provider age eligibility, product terms, privacy policy, regional availability and app audience before enabling any provider.
- No bypassing provider age restrictions or account requirements.

## User experience

- Persistent brain selector in Chat and Settings: Local / Cloud / Auto (if enabled).
- Default selection: Local.
- Auto mode is opt-in and must disclose its routing rules. It may choose only from providers the user explicitly enabled.
- Before a cloud request, clearly show that the prompt/attachment will leave the device. Do not upload without the user's selection/consent.
- A request must retain the selected mode for its full lifecycle; no hidden mid-request fallback.
- Show clear statuses: Local ready, Local model missing, Local runtime offline, Cloud ready, Cloud needs setup, No network, Rate limited, Provider error.
- Allow cancel and retry. Preserve unsent input on failure.

## Shared Agent Runtime

The Agent Runtime owns:
1. Conversation/session state.
2. Task classification and bounded planning.
3. Model adapter selection.
4. Typed tool registry and policy checks.
5. Approval gate for external side effects.
6. Memory retrieval and controlled writes.
7. Execution limits, cancellation and retry policy.
8. Auditable events with sensitive content redacted.

Model output is untrusted input. It cannot directly execute arbitrary shell commands, SQL, Android intents or network requests. Tools are typed, allowlisted, validated and permission-checked.

## Memory and privacy

- Memory is local-first and independent of inference backend.
- Cloud inference receives only the minimum context required for the current request.
- User can disable cloud memory context, inspect what context is sent, and delete local memories.
- Secrets, API keys, passwords, authentication codes and private tokens are never included in model context.
- Cloud provider retention/training terms must be surfaced before first use where applicable.

## Capability routing

The app must not assume every model can do every task. Each adapter declares supported capabilities:
- text generation and streaming;
- structured tool-call proposals;
- image understanding;
- image generation;
- video generation;
- audio transcription/speech;
- context window and supported output limits.

The router selects a backend only if it supports the requested capability. If no enabled backend supports it, report that clearly. Image/video generation are separate capability contracts and must not be implied by text-chat support.

## Testing requirements

- Local ready: request stays local.
- Local unavailable: no silent cloud fallback.
- Cloud selected: explicit disclosure and consent before sending.
- Cloud error: no automatic Local/Cloud mode switch.
- Auto mode: routes only to enabled providers and logs the reason.
- Credentials never appear in logs, crash reports, screenshots or source.
- Cancellation stops the active request where the provider supports it.
- Tests cover capability mismatch and provider quota/rate-limit responses.

## Implementation sequence

1. Define `BrainMode`, `BrainProvider`, `BrainCapabilities`, `BrainRequest`, `BrainResponse` contracts.
2. Implement Local adapter and health check.
3. Implement provider-neutral Cloud adapter contract, initially with no hard-coded provider.
4. Add explicit Local/Cloud selector and privacy disclosure UI.
5. Connect both to the same Agent Runtime.
6. Add capability routing and deterministic tests.
7. Enable a real Cloud provider only after terms, age eligibility, security and integration tests pass.
