---
name: eres-smooth-motion
description: Deliver polished 60/120Hz Flutter motion with measured frame pacing, restrained effects and reduced-motion support.
---
# ERES Smooth Motion
- Use Flutter's built-in animation primitives before adding third-party animation packages.
- Use Impeller where supported by the Flutter/Android version; do not force a renderer override without profiling.
- Target frame budgets of about 16ms at 60Hz and 8ms at 120Hz; measure in profile/release-like mode on physical hardware.
- Use RepaintBoundary only where it reduces unnecessary repaint work; avoid indiscriminate layer creation.
- Avoid costly full-screen blur, huge shadows, repeated saveLayer/opacity stacks and high-count particles.
- Animate transforms and opacity carefully; keep large static regions out of animated subtrees.
- Pause animations when offscreen, app inactive or reduced motion is enabled.
- Provide subtle touch response, predictable navigation transitions and no blocking entrance animations.
- Profile the weakest supported Android device and record frame timing rather than promising fixed FPS on every phone.
