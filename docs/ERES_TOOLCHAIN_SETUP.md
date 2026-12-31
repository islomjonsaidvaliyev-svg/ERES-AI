# ERES Toolchain and Skills Setup

## Current repository state

The project already includes:
- Flutter/Dart app source and Android templates.
- `flutter_lints` and Flutter test dependencies in `pubspec.yaml`.
- GitHub Actions CI and security workflows.
- Python Android preparation tooling.
- Project-local Agent Skills in `.agents/skills/`.

Agent Skills are development instructions for a coding agent. They do not add runtime features to the Android app and do not replace Flutter packages.

## Tool classification

| Tool | Classification in this work session | Purpose |
|---|---|---|
| GitHub repository integration | Available + executable | Inspect and write repository files/branches |
| Web research | Available + executable | Official docs, source repositories, license references |
| Project Agent Skills | Available + executable | Read/write project-local skill files |
| Flutter SDK / Dart CLI on a local Android phone | Requires user/local setup | Format, analyze, test, and build |
| Android SDK / emulator | Requires user/local setup | Android compile and emulator validation |
| Physical Android device | Requires user action | Permission, notification, background service, battery, OEM tests |
| Gemini API key | Requires user setup | Live cloud AI requests; keep it out of Git |
| Dedicated “Hey ERES” model | Requires model selection/training and license review | Wake-word recognition |
| Figma/Rive/Lottie assets | Not verified in this repository | Do not claim these tools/assets are installed |

## Recommended local commands

From the repository root:

```bash
git status --short
git branch --show-current
python3 tool/prepare_android.py
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

If Flutter or Android SDK is not installed on the local environment, use the repository's GitHub Actions workflow to build. Do not claim a local build passed if it was not run.

## Optional skills CLI

The repository now has ERES-specific skills in `.agents/skills/`. To inspect or install upstream skills separately, the Vercel Skills CLI can be used after reviewing the upstream source and license:

```bash
npx skills add Surajmaurya1/anti-slop-ui --skill anti-slop-ui
npx skills add RubenGlez/mobile-design --skill mobile-design
npx skills add thakur698/universal-ui-skills --skill ui-flutter
npx skills add thakur698/universal-ui-skills --skill ui-tool-discovery
npx skills add thakur698/universal-ui-skills --skill ui-preflight
```

These are optional upstream installs; the ERES-specific adaptations are already stored in this repository. Avoid installing duplicate copies into the same agent profile.

## Build and verification script

Run:

```bash
bash tool/eres_doctor.sh
bash tool/verify.sh
```

`eres_doctor.sh` reports which tools are present. `verify.sh` runs Flutter validation and stops if the required SDK is missing.

## Security

- Never commit API keys, keystores, passwords, or personal tokens.
- Store user-provided provider keys with Android secure storage.
- Use GitHub Actions Secrets only for CI credentials that are actually required.
- Review third-party skill instructions before allowing an agent to execute shell commands.
- Do not upload private APKs or source to public analysis services without explicit permission.
