# ERES Professional Motion & 3D Asset Pipeline

## Goal

Replace hand-drawn placeholder motion with authored, reusable assets. This phase establishes the toolchain and production rules; it does not pretend that placeholder files are finished artwork.

## Runtime choices

- **Rive (`rive: ^0.14.11`)** — primary runtime for interactive vector motion, state-driven Core visuals, and animated iconography. Author state machines in Rive Editor; expose stable inputs to Flutter.
- **Lottie (`lottie: ^3.2.0`)** — secondary runtime for authored After Effects / Bodymovin motion such as short success, loading, and onboarding sequences. Prefer finite playback over infinite loops.
- **3D models** — author in Blender and export optimized GLB/glTF. Choose the renderer only after an Android device benchmark. A WebView-based GLB viewer is a possible option, but it adds a platform view and local HTTP configuration; do not add it blindly to every screen.
- **Icons** — use one coherent icon family for static UI; use Rive for animated stateful icons. Do not mix emoji, random icon packs, and unrelated stroke weights.

## ERES Core state contract

The Core visual must support these named states:

| State | Visual direction | Playback |
|---|---|---|
| idle | calm, restrained breathing | low-frequency loop |
| listening | focused listening response | only while microphone session is active |
| thinking | layered internal motion | only while a request is processing |
| working | directional progress / activity | while a tool task is running |
| success | brief confirmation accent | once, then settle |
| error | clear non-alarming error signal | once, then settle |
| paused | still, low-energy state | no continuous animation |

State transitions must be driven by actual app state, not timers that merely simulate AI activity.

## Asset structure

When authored assets are ready, place them here:

- `assets/animations/rive/` — `.riv` files
- `assets/animations/lottie/` — `.json` / `.lottie` files
- `assets/models/` — optimized `.glb` files
- `assets/icons/` — source SVG and icon exports

Keep source project files (Rive source, Blender `.blend`, After Effects project) in a design-source folder or a separately versioned asset repository. Ship only optimized runtime assets in the APK.

## 3D production requirements

- Use GLB/glTF with baked or carefully limited materials.
- Keep polygon count, texture resolution, draw calls, and animation tracks appropriate for mid-range Android.
- Avoid large transparent layers and expensive post-processing.
- Provide a static poster/fallback for reduced-motion, low-memory, and renderer-failure cases.
- Do not keep a 3D scene active when its screen is not visible.
- Validate every GLB with a glTF validator before integrating it.

## Motion and accessibility rules

- Respect Android/Flutter reduced-motion settings.
- No perpetual decorative animation when a component is off-screen.
- Dispose controllers and release model resources.
- Use finite, purposeful transitions for success and error.
- Keep touch feedback, focus states, semantic labels, and minimum touch targets intact.
- Profile on a physical Android device before claiming 60 FPS.

## Licensing and provenance

Every shipped animation, icon, and model must have a recorded source, license, and attribution requirement. Do not download random assets from search results or ship assets with unclear redistribution rights.

## Integration sequence

1. Add runtime dependencies and establish this asset contract.
2. Author the ERES Core Rive state machine and animated icon set.
3. Integrate the Core with real app states and reduced-motion fallback.
4. Add a single optimized GLB hero model behind a renderer abstraction.
5. Add Lottie for short, non-interactive feedback sequences.
6. Test startup, memory, thermal behavior, and frame pacing on Android before expanding to more 3D scenes.

## Current implementation status

- Rive `0.14.11` and Lottie `3.2.0` runtimes are registered in Flutter.
- `EresCoreVisual` loads `assets/animations/rive/eres_core.riv`, binds the default View Model String property `state`, and maps the seven app states into that property.
- Home uses the Rive adapter and retains the existing orb as a loading/failure/reduced-motion fallback.
- The authored `.riv` file and its editable Rive source are not yet present. Until that artwork is created and exported, the Home screen will continue to show the fallback orb.
- No `.glb` model renderer or 3D asset is integrated yet. The 3D renderer decision remains gated on a real Android device benchmark.

The integration tests cover the state-name contract and reduced-motion fallback. Flutter dependency resolution, analyzer, test execution, APK build, and physical-device profiling still need to run in CI or on a development device.

## Phase 8 — Live state integration

The seven-state contract is now driven by real app events rather than a permanently hard-coded Home state:

- Chat submission emits `thinking`; a returned response emits `success`; request failures emit `error`; the Core returns to `idle` after a short acknowledgement interval.
- Foreground microphone recognition emits `listening`; stopping recognition emits `paused`; speech-recognition errors emit `error`.
- The background voice card emits `listening` when its service starts, `paused` when it stops, and `error` when startup or its event stream fails.
- Home displays a matching state label and status color. The Core animation receives the same state value through the Rive View Model contract.

The 3D renderer remains intentionally unselected. A WebView-backed GLB viewer adds a platform view and Android local-HTTP configuration; it must be evaluated on the target device before becoming part of the Home screen. Do not interpret the existing animated orb as a GLB model or the absent `.riv` file as completed artwork.

## Phase 8 verification status

- Source-level wiring added for Chat, foreground microphone, background voice, and Home status presentation.
- The seven-state enum and reduced-motion fallback tests remain in place.
- Flutter format, dependency resolution, analyzer, automated tests, APK build, and physical-device profiling have **not** been executed in this environment.
- The Rive artwork and Blender GLB source/export are still production assets to be authored and validated separately.


## Phase 9 — Core hardening and accessibility

- Repaired the background voice event handler so its status branch and method boundaries are complete.
- Background voice `status` events now update the shared Core state according to the service's running state.
- Wrapped the Core visual in a live-region semantic label (for example, `ERES Core: listening`) so assistive technology can announce state changes.
- Added a widget test for the Core live-region label and extended the reduced-motion fallback test to check semantics.
- This is source-level work only until CI and a real Android build complete. The Rive artwork and Blender GLB are still not present.


## Phase 10 — State-aware Core fallback

The Home Core now has a purpose-built Flutter fallback while the authored Rive asset is unavailable:

- Idle: slow, restrained orbital motion.
- Listening: expanded listening rings and a waveform glyph.
- Thinking: faster orbital movement and a thinking glyph.
- Working: active motion and a bolt glyph.
- Success: success accent and confirmation glyph.
- Error: coral-red accent and warning glyph.
- Paused: static neutral presentation.

The fallback respects Android's reduced-motion setting, stops its controller while paused, and isolates its custom painter with a repaint boundary. Widget tests cover all seven states and the reduced-motion rendering path.

This is a native Flutter 2D fallback, not a Rive file and not a 3D model. The authored `.riv`, Blender `.blend`, and GLB export remain separate production asset work.
