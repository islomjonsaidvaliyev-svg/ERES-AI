# ERES AI Brain — Phase 4

## Provider architecture

ERES chat uses a replaceable provider boundary inside `AiService`.

### Local provider
- Uses an OpenAI-compatible Chat Completions endpoint.
- Sends the configured model name, the latest 20 conversation turns, and a concise ERES system instruction.
- Defaults are a local Ollama-compatible endpoint and a small example model name; these defaults do not install or start a model.
- The user must install/start a compatible local server and save its endpoint and model name in Settings.
- Plain HTTP is accepted only for loopback, localhost, or private-network hosts. Public hosts must use HTTPS.
- No API key is sent to the local endpoint.

### Cloud provider
- Google Gemini remains available through the existing `google_generative_ai` SDK.
- The Gemini key is stored with `flutter_secure_storage`, not SharedPreferences or source code.
- The user explicitly selects Gemini before chat text is sent to the cloud provider.
- Vision image analysis continues to use Gemini and requires its own configured key.

## Privacy and fallback behavior

- There is no silent Local-to-Cloud fallback. A local failure is shown as an error instead of transmitting chat history to a cloud provider unexpectedly.
- The UI explains which provider is selected and where chat data is sent.
- The service sends at most the latest 20 turns for each chat completion request.
- Provider settings are local app preferences; API credentials remain in platform secure storage.

## Current limitations

- This phase adds a client adapter, not a bundled on-device model.
- The configured endpoint must implement the OpenAI-compatible `/v1/chat/completions` request/response shape.
- Endpoint reachability is verified only when a chat request is made; a saved endpoint is not reported as online.
- Android loopback/LAN access depends on the server process, Android network configuration, and device environment.
- Cloud provider availability, rate limits, and any usage charges are controlled by the provider account.

## QA coverage

`test/ai_provider_config_test.dart` covers accepted local/private endpoints, public plaintext rejection, HTTPS acceptance, embedded credential rejection, and invalid URL rejection.

The repository CI workflow currently targets pull requests into `main`; this work is on the stacked draft PR branch, so no CI result is assumed until the workflow is run against the applicable base.
