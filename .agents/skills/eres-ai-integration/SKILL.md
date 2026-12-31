---
name: eres-ai-integration
description: Integrate ERES AI providers, chat context, tool routing, local memory, and user-approved actions.
---
# ERES AI Integration
- Keep provider access behind a replaceable service/repository boundary.
- Store user API credentials only in platform-backed secure storage; never commit keys or print them in logs.
- Separate model response generation from tool execution and device actions.
- Use explicit tool schemas, argument validation, permission checks, and user confirmation for consequential actions.
- Show provider availability, offline state, rate limits, and errors truthfully.
- Minimize conversation context sent to providers and explain when network transmission occurs.
- Keep memory opt-in and provide user-visible controls for reviewing and clearing stored data.
- Test provider failure, malformed output, timeouts, duplicate actions, and cancellation.
