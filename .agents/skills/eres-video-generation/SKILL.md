---
name: eres-video-generation
description: Build ERES video generation and editing workflows with honest model capability reporting and resilient long-running jobs.
---
# ERES Video Generation
## Provider interface
- Define VideoGenerationProvider with capabilities, estimate, submit, poll, cancel, download and optional audio-track methods.
- Support text-to-video and image-to-video only when the selected provider explicitly supports them.
- Model jobs are asynchronous; persist job IDs and recover polling after app restart.
- Use bounded polling with exponential backoff; avoid aggressive polling and short HTTP timeouts.
- Handle queue, running, finalizing, downloading, failed, expired and cancelled states.
## Creative workflow
- Prompt fields: scene, subject, motion, camera movement, lighting, style, aspect ratio and duration.
- Allow storyboard/shot list editing before submission.
- Support image reference only after the user selects and confirms the image.
- Separate generated video from locally edited/exported video.
- Keep source clip, generated clip, audio and final render as separate assets.
## Truthful quality
- Display native model output resolution and frame rate from provider metadata.
- Never promise 4K when the model only outputs 720p/1080p.
- If upscaling is offered, label it as an enhancement and preserve the original.
- Explain that interpolation or upscaling cannot recreate all missing source detail.
## Reliability and safety
- Validate file type, size, duration and dimensions before upload.
- Ask approval before remote upload and before publishing/sharing.
- Do not auto-publish or send generated media.
- Test queue interruption, app restart, provider outage, quota exhaustion, corrupt output and cancellation.
