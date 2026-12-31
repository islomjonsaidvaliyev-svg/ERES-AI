---
name: eres-4k-media-pipeline
description: Implement truthful high-resolution image/video export, scaling, encoding and quality verification.
---
# ERES 4K Media Pipeline
## Distinguish the terms
- Native 4K generation: the model itself produces 3840x2160 (or higher) output.
- Upscaling: a separate process enlarges a lower-resolution source; detail is estimated, not guaranteed to be original.
- 4K export: the output file is encoded at 3840x2160; this alone does not mean the source contains native 4K detail.
## Pipeline
1. Inspect input metadata: width, height, fps, duration, codec, pixel format, color space and audio tracks.
2. Keep a lossless/original source copy and a reproducible edit manifest.
3. Choose output dimensions from source aspect ratio; avoid accidental stretch.
4. Offer fit, crop or pad modes with preview.
5. Encode with a compatible codec and quality preset; make hardware acceleration optional and capability-detected.
6. Verify output dimensions, duration, audio sync, frame rate, decode success and file size.
7. Preserve metadata where possible and record any lossy conversion.
## Mobile performance
- Do not run heavy 4K upscaling on the UI thread.
- Check available storage and battery before rendering; allow pause/cancel when supported.
- Use a background worker only when Android platform policy permits it and expose progress.
- Provide 1080p fallback when memory, thermal state or storage is insufficient.
## Acceptance
- Show actual source and output resolution.
- Never label resized video as AI-native 4K.
- Keep a clear quality/compression trade-off and export report.
