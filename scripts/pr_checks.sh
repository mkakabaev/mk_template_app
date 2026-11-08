#!/usr/bin/env bash
# Local mirror of .github/workflows/pr.yml — run before opening/pushing a PR.
#
# What it verifies (no Flutter flavor; not an APK/IPA build):
#   1. Format check for hand-written Dart under mobile/ (same as PR job format)
#   2. Resolve the mobile pub workspace once (CI-safe git mk_kit)
#   3. Workspace build_runner from packages/local_store (Hive writes relative to
#      the process directory). Fail if mobile/app, mobile/packages, or mobile/lib changes.
#   4. mobile/packages/core — dart analyze (--fatal-infos) + dart test
#   5. mobile/packages/image_processor — verify ffigen bindings + dart analyze + dart test (build hooks)
#      (outside the workspace)
#   6. mobile/packages/platform_monitor — verify Pigeon bindings + flutter analyze + flutter test
#      (outside the workspace)
#   7. shared packages (l10n, ui, backend_client, local_store, app_storage)
#      — flutter analyze (--fatal-infos)
#   8. feature packages under packages/features/ — flutter analyze + flutter test
#      (auth goldens compare pixels on Linux only; macOS pumps UI and skips PNG)
#   9. mobile/app — flutter analyze (--fatal-infos) + flutter test (RIVERPOD_PAGES)
#  10. If mobile/pubspec_overrides.yaml exists (local mk_kit path), temporarily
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

# --- format (hand-written Dart under mobile/; matches PR job format) ---
echo "==> format"
zsh "$MOBILE/scripts/format.zsh" --check

# --- mobile workspace (single shared resolution, CI-safe git mk_kit) ---
echo "==> mobile (workspace pub get)"
cd "$MOBILE"
if [[ -f pubspec_overrides.yaml ]]; then
  echo "    (parking pubspec_overrides.yaml so lock uses git mk_kit)"
  mv pubspec_overrides.yaml .pubspec_overrides.yaml.tmp
fi
"${DART[@]}" pub get

# --- generated sources (matches PR job generated) ---
# Hive CE writes relative to this directory; --workspace still builds every member.
echo "==> generated sources (workspace build_runner)"
cd "$MOBILE/packages/local_store"
"${DART[@]}" run build_runner build --workspace --delete-conflicting-outputs
cd "$ROOT"
if [[ -n "$(git status --porcelain --untracked-files=all -- mobile/app mobile/packages mobile/lib)" ]]; then
  git --no-pager diff -- mobile/app mobile/packages mobile/lib
  git status --short --untracked-files=all -- mobile/app mobile/packages mobile/lib
  exit 1
fi

# --- packages/core (pure Dart kernel) ---
echo "==> mobile/packages/core"
cd "$MOBILE/packages/core"
"${DART[@]}" analyze --fatal-infos
"${DART[@]}" test

# --- packages/image_processor (package_ffi + build hooks; outside workspace) ---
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

# --- packages/platform_monitor (Pigeon Flutter plugin; outside workspace) ---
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

# --- shared Flutter packages ---
for pkg in l10n ui backend_client local_store app_storage; do
  echo "==> mobile/packages/$pkg"
  cd "$MOBILE/packages/$pkg"
  "${FLUTTER[@]}" analyze --fatal-infos
done

# Packages with their own test/ suites
for pkg in ui backend_client local_store; do
  echo "==> mobile/packages/$pkg (test)"
  cd "$MOBILE/packages/$pkg"
  "${FLUTTER[@]}" test
done

# --- feature packages (analyze + test; matches PR matrix packages/features) ---
for feat in reachability auth settings users posts comments; do
  echo "==> mobile/packages/features/$feat"
  cd "$MOBILE/packages/features/$feat"
  "${FLUTTER[@]}" analyze --fatal-infos
  "${FLUTTER[@]}" test
done

# --- Flutter app (analyze + unit/widget tests) ---
echo "==> mobile/app"
cd "$MOBILE/app"
"${FLUTTER[@]}" analyze --fatal-infos
"${FLUTTER[@]}" test --dart-define=RIVERPOD_PAGES=true

# --- Restore local path overrides if we parked them ---
cd "$MOBILE"
if [[ -f .pubspec_overrides.yaml.tmp ]]; then
  mv .pubspec_overrides.yaml.tmp pubspec_overrides.yaml
  echo "Note: run 'dart pub get' in mobile/ to re-apply local mk_kit path overrides."
fi

echo "==> OK"
