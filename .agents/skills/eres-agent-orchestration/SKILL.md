---
name: eres-agent-orchestration
description: Build the ERES tool-using agent runtime with planning, bounded execution, memory, cancellation, and approval gates.
---
# ERES Agent Orchestration
## Core architecture
- Separate the chat model from the agent runtime. The model proposes structured tool calls; the runtime validates and executes them.
- Use a finite state machine: idle, planning, awaiting_approval, executing, awaiting_tool, completed, failed, cancelled.
- Every run has a run ID, created time, user request, plan, tool calls, result, cancellation token and audit record.
- Tool contracts use typed JSON schemas with strict required fields, length limits, allowlists and timeouts.
- Keep tools in capability groups: read-only, local reversible, external side-effect, privileged Android.
- Read-only tools may run after validation. External side effects and privileged actions require explicit per-action approval.
- Never let model output directly become shell commands, arbitrary URLs, SQL, intents or reflection calls.
## Planning and execution
- Plan short steps; expose the plan and current step to the user.
- Execute one step at a time unless independent read-only steps can safely run in parallel.
- Validate tool output and pass only necessary summaries back to the model.
- Add retry budgets, backoff, idempotency keys, timeouts and cancellation.
- Detect loops and repeated identical tool calls; stop after a small bounded number of attempts.
- Ask for clarification when required information is missing; do not invent user intent.
## Memory
- Keep short-lived conversation context separate from durable user-approved memory.
- Store memory locally by default; provide review, edit, export and delete controls.
- Never store passwords, API keys, authentication codes or highly sensitive personal data.
- Retrieval must show source and confidence; stale memory must not silently override the user's current instruction.
## Safety and transparency
- Show when cloud processing is used and what data is sent.
- Do not claim an action succeeded until the tool confirms it.
- Keep an audit trail of actions, approvals, failures and cancellations.
- Provide Stop/Cancel controls during long jobs.
- Require confirmation before sending, posting, purchasing, deleting, changing settings or accessing sensitive device data.
## Tests
- Test malformed tool JSON, denied approval, timeouts, duplicate calls, cancellation, model refusal, offline mode and partial failures.
- Verify the agent cannot call tools outside the allowlist or exceed permission scope.
