#!/usr/bin/env bash
# Linux golden PNG update / verify (same Flutter version as PR CI).
#
# Sign In goldens live in packages/features/auth (not the app). PR CI runs them
# via the packages/features matrix; this script matches that Linux environment.
#
#   ./mobile/app/test_runners/goldens.sh update   # write PNGs (--update-goldens)
#   ./mobile/app/test_runners/goldens.sh verify   # compare committed PNGs
#
# Requires Docker. Clones Flutter from .fvmrc into a named volume on first use.
set -euo pipefail

RUNNERS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="$(cd "$RUNNERS/.." && pwd)"
MOBILE="$(cd "$APP/.." && pwd)"
ROOT="$(cd "$MOBILE/.." && pwd)"
AUTH="$(cd "$MOBILE/packages/features/auth" && pwd)"

FLUTTER_VERSION="$(python3 -c "import json; print(json.load(open('$MOBILE/.fvmrc'))['flutter'])")"
IMAGE="${FLUTTER_DOCKER_IMAGE:-ghcr.io/cirruslabs/flutter:stable}"
SDK_VOLUME="${FLUTTER_DOCKER_VOLUME:-flutter-sdk-$FLUTTER_VERSION}"
DART_TOOL_VOLUME="${FLUTTER_DART_TOOL_VOLUME:-flutter-dart-tool-$FLUTTER_VERSION}"

# Paths relative to packages/features/auth.
TESTS=(
  test/presentation/pages/sign_in/sign_in_golden_test.dart
)
GOLDENS_DIR="$AUTH/test/presentation/pages/sign_in/goldens"

usage() {
  cat <<EOF
Usage: $(basename "$0") update|verify

  update  Regenerate golden PNGs inside Linux Docker (commit the PNGs).
  verify  Run golden pixel compares inside Linux Docker (no write).

Package: mobile/packages/features/auth
Flutter version: from mobile/.fvmrc (currently $FLUTTER_VERSION)
EOF
}

MODE="${1:-}"
case "$MODE" in
  update)
    TEST_CMD=(flutter test --update-goldens "${TESTS[@]}")
    ;;
  verify)
    TEST_CMD=(flutter test --tags golden)
    ;;
  -h | --help | help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac

echo "==> goldens $MODE (Flutter $FLUTTER_VERSION, image $IMAGE)"

TEST_CMD_STR=$(printf '%q ' "${TEST_CMD[@]}")

# Docker resolves the git mk_kit dependency and may rewrite the workspace lock.
# Preserve the caller's lockfile even when the container or a golden comparison fails.
LOCK_BACKUP="$(mktemp)"
cp "$MOBILE/pubspec.lock" "$LOCK_BACKUP"
restore_lockfile() {
  cp "$LOCK_BACKUP" "$MOBILE/pubspec.lock"
  rm -f "$LOCK_BACKUP"
}
trap restore_lockfile EXIT

docker run --rm \
  -v "$ROOT":/app \
  -w /app/mobile/packages/features/auth \
  -v "$SDK_VOLUME":/opt/flutter-sdk \
  -v "$DART_TOOL_VOLUME":/app/mobile/.dart_tool \
  -e FLUTTER_ROOT=/opt/flutter-sdk \
  -e FLUTTER_VERSION="$FLUTTER_VERSION" \
  -v /dev/null:/app/mobile/pubspec_overrides.yaml \
  "$IMAGE" \
  bash -lc "
    set -euo pipefail
    if [[ ! -x /opt/flutter-sdk/bin/flutter ]]; then
      echo \"==> cloning Flutter \$FLUTTER_VERSION\"
      rm -rf /opt/flutter-sdk/*
      git clone --depth 1 -b \"\$FLUTTER_VERSION\" https://github.com/flutter/flutter.git /opt/flutter-sdk
    fi
    export PATH=\"/opt/flutter-sdk/bin:\$PATH\"
    flutter --version
    flutter config --no-analytics >/dev/null
    if ! command -v clang >/dev/null 2>&1; then
      echo \"==> installing Clang for native asset build hooks\"
      apt-get update
      DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends clang
      rm -rf /var/lib/apt/lists/*
    fi
    test -f \"\$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf\" \
      || flutter precache --linux
    (cd /app/mobile && dart pub get)
    $TEST_CMD_STR
  "

if [[ "$MODE" == update ]]; then
  echo "==> Updated:"
  ls -la "$GOLDENS_DIR"
  echo "Commit the PNG(s) with your test changes."
else
  echo "==> Golden verify OK"
fi
