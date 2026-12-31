#!/usr/bin/env bash
set -u

echo "ERES development environment check"
echo "----------------------------------"

check_tool() {
  local name="$1"
  local required="$2"
  if command -v "$name" >/dev/null 2>&1; then
    printf "[OK] %-12s %s\n" "$name" "$("$name" --version 2>&1 | head -n 1)"
  elif [ "$required" = "yes" ]; then
    printf "[MISSING] %-12s required for local Flutter validation\n" "$name"
  else
    printf "[OPTIONAL] %-12s not found\n" "$name"
  fi
}

check_tool git yes
check_tool python3 yes
check_tool node no
check_tool npm no
check_tool flutter yes
check_tool dart yes
check_tool java no

echo
if command -v flutter >/dev/null 2>&1 && command -v dart >/dev/null 2>&1; then
  echo "Flutter and Dart are available. Run: bash tool/verify.sh"
else
  echo "Flutter/Dart are not both available here."
  echo "Use GitHub Actions CI or configure the Flutter + Android SDK toolchain first."
fi
