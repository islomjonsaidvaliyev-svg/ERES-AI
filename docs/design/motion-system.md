# ERES Motion System

Status: Stage 1 design specification. Runtime implementation belongs to Stage 4.
Platform: Android-first Flutter. Reference frame: 60 fps baseline; animations must remain graceful at lower refresh rates.

## Principles
- Motion communicates state, hierarchy, continuity, and feedback; never animate only for decoration.
- Prefer transform and opacity. Avoid repeatedly animating layout, blur, shadows, or large shader surfaces.
- Every animation must have a clear start, end, cancellation path, and reduced-motion alternative.
- Do not block input while decorative motion runs. Never imply a capability is active unless the underlying permission/service confirms it.
- Use one shared motion token source; no unexplained one-off durations.

## Global tokens
| Token | Duration | Curve / use |
|---|---:|---|
| instant | 100 ms | easeOut; pressed feedback |
| fast | 160 ms | easeOutCubic; icon/button state |
| standard | 220 ms | easeInOutCubic; cards and controls |
| emphasized | 320 ms | easeOutCubic; panels and navigation |
| enter | 380 ms | easeOutQuart; major screen entrance |
| exit | 180 ms | easeInCubic; dismissal |
| ambient | 2400–5200 ms | slow easeInOutSine; Orb idle breathing |
| spring | physics-based | restrained, critically damped; draggable surfaces only |

Motion distances: 4 dp micro shift, 8 dp control feedback, 16 dp panel transition. Avoid large parallax on mobile. Use opacity + small translation for enter/exit.

## ERES Orb state choreography
The Orb is a state visualizer, not a fake activity indicator. State changes must be driven by the actual runtime/audio state.

| State | Visual motion | Entry/exit |
|---|---|---|
| Idle | slow breathing scale 1.00–1.025; soft radial glow pulse | 2.8–4.2 s loop, pause when app backgrounded |
| Listening | restrained outer ring rotation and amplitude-reactive waveform only when microphone stream is active | 220 ms transition |
| Thinking | two offset orbit arcs and subtle center luminance cycle; no fabricated progress percentage | 1.6–2.4 s loop |
| Speaking | waveform responds to actual output audio amplitude; glow follows speech envelope | audio-driven; settle within 180 ms after playback |
| Paused | motion stops; static pause glyph and muted ring | 160 ms |
| Unavailable | static desaturated Orb; no activity animation | 180 ms |
| Error | one brief ring emphasis + error icon; never continuous flashing | 220 ms, then static |
| Permission required | gentle one-time halo then static permission affordance | 260 ms |

Rules:
- Only one primary Orb loop may run at once.
- Listening and Speaking animation must be connected to real audio amplitude; if unavailable, show a truthful static state.
- Thinking has indeterminate motion; do not invent completion.
- Error must not flash or shake repeatedly.
- Stop/pause ambient controllers when route is not visible, app is backgrounded, or reduced motion is enabled.
- Provide semantic labels for every state, e.g. "Listening", "Thinking", "Speaking", "Paused", "Unavailable", "Error".

## Component motion inventory
- Buttons: pressed scale to 0.98 over 100 ms, restore over 160 ms; disabled state changes immediately without bounce.
- Icon buttons: crossfade/rotate only when icon meaning changes; 160 ms.
- Cards: press elevation/tonal shift 160 ms; reorder uses restrained spring with drag handle and clear drop target.
- Dashboard widgets: add 260 ms fade + 8 dp rise; remove 180 ms fade + 4 dp shrink. Confirm destructive removal.
- Navigation: selected indicator slides/fades over 220 ms; preserve page state when switching tabs.
- Bottom sheets: enter 280 ms, exit 180 ms; drag follows finger, snap uses spring; respect safe areas.
- Dialogs: 220 ms fade + 8 dp scale/translation; focus moves into dialog and returns on close.
- Text field: focus border/color 160 ms; validation message fade/size 180 ms; do not animate text layout excessively.
- Toggle: thumb translation 180 ms with color interpolation; state changes only after user action.
- Loading: use a small indeterminate indicator; skeleton shimmer is optional and stops when content arrives.
- Toast/snackbar: 220 ms enter, 180 ms exit; keep readable duration and do not stack duplicates.
- Theme switch: interpolate semantic colors over 220 ms; avoid full-screen white/black flash.
- Screen transitions: 260–320 ms fade + 8 dp horizontal movement; use platform-consistent back navigation.
- Pull-to-refresh: native-feeling progress tied to gesture; do not use a fake success animation.
- Error/empty/success states: short opacity/scale entrance; success is not a substitute for real operation result.

## Accessibility and performance
- Respect Android system "Remove animations" / reduced-motion preference. Replace loops with static states and transitions with immediate or short fades.
- No strobing, rapid flashing, or repeated attention-grabbing movement.
- Maintain readable contrast independent of glow/animation.
- Test 60 Hz and 90/120 Hz devices; target stable frame pacing, not just average FPS.
- Keep animated surfaces clipped and bounded. Dispose AnimationController instances and stop tickers when no longer visible.
- Profile in Flutter DevTools on a physical Android device; record jank/frame timings and memory.
- Do not use blur or shader animation as a required cue for understanding state.

## Stage 4 implementation checklist
- [ ] Central MotionTokens / MotionTheme source.
- [ ] Reusable motion primitives and lifecycle-aware controllers.
- [ ] Orb state machine wired to real runtime/audio events.
- [ ] Reduced-motion and app-background handling.
- [ ] Golden/widget tests for static states and transitions.
- [ ] Physical-device profiling and screen recording review.
