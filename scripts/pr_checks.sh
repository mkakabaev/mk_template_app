#!/usr/bin/env bash
# Local mirror of .github/workflows/pr.yml — run before opening/pushing a PR.
#
# What it verifies (no Flutter flavor; not an APK/IPA build):
#   1. mobile/packages/core — dart analyze (--fatal-infos) + dart test
#   2. mobile/packages/image_processor — verify ffigen bindings + dart analyze + dart test (build hooks)
#   3. mobile/packages/platform_monitor — verify Pigeon bindings + flutter analyze + flutter test
#   4. mobile/app — flutter analyze (--fatal-infos) + flutter test
#   5. If app/pubspec_overrides.yaml exists (local mk_kit path), temporarily
#      drop it and re-run pub get so pubspec.lock stays on the git dependency
#      that CI can resolve.
#
# Exits non-zero on the first failure.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MOBILE="$ROOT/mobile"

if command -v fvm >/dev/null 2>&1; then
  FLUTTER=(fvm flutter)
  DART=(fvm dart)
else
  FLUTTER=(flutter)
  DART=(dart)
fi

# --- packages/core (pure Dart kernel) ---
echo "==> mobile/packages/core"
cd "$MOBILE/packages/core"
"${DART[@]}" pub get
"${DART[@]}" analyze --fatal-infos
"${DART[@]}" test

# --- packages/image_processor (package_ffi + build hooks) ---
echo "==> mobile/packages/image_processor"
cd "$ROOT"
git submodule update --init --recursive -- mobile/packages/image_processor/third_party/stb
cd "$MOBILE/packages/image_processor"
"${DART[@]}" pub get
"${DART[@]}" run ffigen --config ffigen.yaml
if [[ -n "$(git status --porcelain --untracked-files=all -- lib/src/bindings/image_processor_bindings_generated.dart)" ]]; then
  git --no-pager diff -- lib/src/bindings/image_processor_bindings_generated.dart
  git status --short -- lib/src/bindings/image_processor_bindings_generated.dart
  exit 1
fi
"${DART[@]}" analyze --fatal-infos
"${DART[@]}" test

# --- packages/platform_monitor (Pigeon Flutter plugin) ---
echo "==> mobile/packages/platform_monitor"
cd "$MOBILE/packages/platform_monitor"
"${FLUTTER[@]}" pub get
"${DART[@]}" run pigeon --input pigeons/platform_monitor_api.dart
git diff --exit-code -- \
  lib/src/platform_monitor_api.g.dart \
  android/src/main/kotlin/com/kakabaev/mk_template_app/platform_monitor/PlatformMonitorApi.g.kt \
  ios/platform_monitor/Sources/platform_monitor/PlatformMonitorApi.g.swift
"${FLUTTER[@]}" analyze --fatal-infos
"${FLUTTER[@]}" test

# --- Flutter app (analyze + unit/widget tests) ---
echo "==> mobile/app"
cd "$MOBILE/app"
"${FLUTTER[@]}" pub get
"${FLUTTER[@]}" analyze --fatal-infos
"${FLUTTER[@]}" test

# --- Keep pubspec.lock CI-safe ---
# Local overrides rewrite mk_kit to ../../mk_kit; that path does not exist on Actions.
if [[ -f pubspec_overrides.yaml ]]; then
  echo "==> re-lock mk_kit to git (CI-safe pubspec.lock)"
  mv pubspec_overrides.yaml "$MOBILE/app/.pubspec_overrides.yaml.tmp"
  "${FLUTTER[@]}" pub get
  mv "$MOBILE/app/.pubspec_overrides.yaml.tmp" pubspec_overrides.yaml
fi

echo "==> OK"
echo "Note: run 'flutter pub get' in mobile/app/ when you need the local mk_kit path override again."
