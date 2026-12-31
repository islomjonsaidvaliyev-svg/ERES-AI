#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: Flutter SDK is not installed or not on PATH." >&2
  exit 2
fi
if ! command -v dart >/dev/null 2>&1; then
  echo "ERROR: Dart SDK is not installed or not on PATH." >&2
  exit 2
fi

echo "==> Resolve Flutter dependencies"
flutter pub get

echo "==> Dart format check"
dart format --output=none --set-exit-if-changed lib test tool

echo "==> Static analysis"
flutter analyze

echo "==> Unit and widget tests"
flutter test

echo "==> Android debug APK build"
flutter build apk --debug

echo "All configured local verification steps passed."
