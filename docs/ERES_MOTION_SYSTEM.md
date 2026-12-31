# ERES Motion System

Status: foundation added; rollout across every feature is still in progress.

## Principles
- Motion communicates state, hierarchy, continuity or feedback; never animate only for decoration.
- Keep the interface calm and precise. Use one dominant motion at a time.
- Prefer transform and opacity animations. Avoid animating large blur, shadows, layout constraints or full-screen particle fields.
- Respect Android's system "Remove animations" / Flutter `MediaQuery.disableAnimations` signal.
- Keep touch targets at least 48dp and preserve keyboard, screen-reader and back-navigation behavior.

## Shared tokens
Implemented in `lib/core/motion/eres_motion.dart`:
- instant: 90ms
- fast: 160ms
- normal: 240ms
- emphasized: 360ms
- page: 300ms
- enter: easeOutCubic
- exit: easeInCubic
- move: easeInOutCubic

## Reusable primitives
- `EresPressable`: press scale, focus outline, disabled opacity and semantics.
- `EresReveal`: fade + short vertical entrance.
- `EresStatusPulse`: subtle status pulse, static under reduced motion.
- `eresMotionTransition`: shared fade + subtle slide for AnimatedSwitcher.

The main navigation now uses the shared page transition. The Home avatar and orb stop their continuous animation when reduced motion is requested.

## Required interaction state contract
Every interactive component must define these states explicitly:

| State | Visual behavior |
|---|---|
| Idle | Stable base appearance; no unnecessary looping |
| Hover / focus | Visible focus outline or tonal emphasis; hover only where supported |
| Press | Brief scale/ink response; restore on cancel as well as release |
| Active | Persistent selected/connected/listening treatment |
| Loading | Progress indicator; prevent duplicate submission where appropriate |
| Success | Short confirmation, then return to stable state |
| Error | Clear error color + readable message; do not rely on color alone |
| Disabled | Reduced emphasis, no press animation, semantics report disabled |

## Screen and component motion map

### App shell
- Splash: logo opacity + scale; no long blocking intro.
- Home / Chat / Control / Memory / Settings: shared page transition.
- Bottom navigation: native Material selection animation; no competing custom bounce.
- Drawer, tabs and sheets: short directional transition matching their origin.
- Theme changes: animate surface and text colors only when motion is allowed.
- Scroll: no custom scroll physics that fight Android expectations; refresh uses native progress.

### Controls
- Buttons and icon buttons: press feedback + loading/disabled contract.
- Switches, checkboxes, radios and sliders: native Material motion, selected state clearly visible.
- Inputs and search: animated focus border/label; preserve text and cursor on state changes.
- Dropdowns, menus, chips and tabs: short fade/scale or native Material transitions.
- Cards and list rows: press feedback only when actionable.
- Dialogs, popups and bottom sheets: native route/sheet transitions, barrier dismissal and Android back support.
- Tooltips and snackbars: concise entrance/exit; avoid stacking repeated confirmations.

### AI and voice
- Wake word: brief core ring response, then Listening.
- Listening: microphone state + low-cost waveform; stop immediately when permission is revoked or user stops.
- Thinking: restrained orbit/progress; never imply the model is working when the request has failed.
- Speaking: waveform follows actual audio state; stop control always visible.
- Offline / provider error: static state + actionable explanation.
- Avoid always-on particle systems; pause when off-screen or app is backgrounded.

### Device permissions and integrations
- Permission request: explain why before opening Android's permission sheet.
- Granted: short confirmation and enabled state.
- Denied / permanently denied: explain how to open the relevant system settings; never fake a granted state.
- Starting / stopping a service: show real operation progress and confirmed result.
- External actions (send, publish, call, deploy, spend): show a review step and require user confirmation.

### Other modules
- Memory add/delete: row insertion/removal + undo where practical.
- Planner/reminders: state transition on completion; empty/loading/error states.
- Focus timer: animate progress with elapsed time, not a free-running decorative loop.
- Vision/media: image reveal and analysis progress; preserve selected media on retry.
- Quick Tools and provider settings: native control feedback and validation states.
- Profile, privacy and security: clear toggles and explicit permission status.

## Performance and accessibility checklist
- Target 60 FPS on supported Android devices; test on the actual target phone.
- Prefer `AnimatedOpacity`, `AnimatedScale`, `SlideTransition`, `AnimatedContainer` and CustomPainter with bounded repaint regions.
- Use `RepaintBoundary` for independently animated complex painters where profiling proves it helps.
- Do not run animation controllers when a widget is off-screen, disabled, or reduced motion is enabled.
- Dispose every controller and subscription.
- Test 320dp, 360dp, 393dp and 440dp widths; test text scaling and keyboard open.
- Verify focus order, semantics labels, contrast and touch target sizes.
- Reduced motion must remove nonessential movement while keeping state changes understandable.

## Rollout and verification
1. Foundation + shell transition: implemented on this branch.
2. Make avatar/orb motion respect reduced motion: implemented on this branch.
3. Apply shared press/focus/loading patterns to all actionable tiles and controls.
4. Add explicit loading/success/error/disabled states to each async feature.
5. Add voice-state visuals tied to actual microphone/TTS events.
6. Add Android permission-state transitions and confirmation gates.
7. Run `flutter analyze`, `flutter test`, build the APK and perform device testing.

Do not describe the entire motion system as complete until steps 3–7 are implemented and verified.
