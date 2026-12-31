---
name: eres-ui-performance
description: Optimize ERES Flutter rendering, animation, startup, memory, and battery behavior for Android phones.
---
# ERES UI Performance
- Measure before optimizing; record device, build mode, scenario, and observed metric.
- Avoid expensive rebuilds of unrelated screen regions and unnecessary widget churn.
- Keep continuous animation lightweight and pause or simplify it when not visible or when reduced motion is enabled.
- Avoid excessive blur, large shadows, repeated clipping, and unbounded particle effects.
- Move expensive parsing and model work off the UI thread where appropriate.
- Monitor microphone service battery use and release audio resources promptly.
- Verify startup, navigation, scrolling, animation frame pacing, and memory on representative Android hardware.
- Do not report benchmark gains without repeatable measurements.
