---
name: eres-image-generation
description: Design a provider-neutral image generation studio with prompt editing, job tracking, previews, variants and safe export.
---
# ERES Image Generation
## Provider-neutral design
- Define ImageGenerationProvider with capabilities, estimate, submit, poll, cancel and download methods.
- Store provider capabilities separately: text-to-image, image-to-image, inpainting, aspect ratios, output sizes, seed, style references and safety filters.
- Do not display a model or resolution option unless the connected provider reports support.
- Separate local generation, remote API generation and imported user images in the UI.
## UX
- Prompt composer supports prompt, negative prompt only when model supports it, aspect ratio, output size and variant count.
- Show estimated quota/cost before submission where provider exposes it.
- Show queued, generating, downloading, failed, cancelled and completed states.
- Preserve prompts and job metadata locally; do not upload user files until the user confirms.
- Add before/after preview, zoom, compare and export.
## Quality
- Preserve original outputs; never overwrite originals with upscaled versions.
- Record actual width, height, color profile, format, model, seed and provenance.
- Label upscaled or enhanced outputs honestly; do not call them native 4K.
- Use content safety checks and respect model licenses and commercial-use restrictions.
## Tests
- Test provider timeouts, quota exhaustion, invalid prompts, image download interruption, duplicate submission and cancellation.
