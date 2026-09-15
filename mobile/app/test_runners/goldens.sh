#!/usr/bin/env bash
# Linux golden PNG update / verify (same Flutter version as PR CI).
#
#   ./mobile/app/test_runners/goldens.sh update   # write PNGs (--update-goldens)
#   ./mobile/app/test_runners/goldens.sh verify   # compare committed PNGs
#
# Requires Docker. Clones Flutter from .fvmrc into a named volume on first use.
set -euo pipefail

RUNNERS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="$(cd "$RUNNERS/.." && pwd)"
ROOT="$(cd "$APP/../.." && pwd)"

FLUTTER_VERSION="$(python3 -c "import json; print(json.load(open('$APP/.fvmrc'))['flutter'])")"
IMAGE="${FLUTTER_DOCKER_IMAGE:-ghcr.io/cirruslabs/flutter:stable}"
SDK_VOLUME="${FLUTTER_DOCKER_VOLUME:-flutter-sdk-$FLUTTER_VERSION}"
DART_TOOL_VOLUME="${FLUTTER_DART_TOOL_VOLUME:-flutter-dart-tool-$FLUTTER_VERSION}"

TESTS=(
  test/features/auth/presentation/pages/sign_in/sign_in_golden_test.dart
)

usage() {
  cat <<EOF
Usage: $(basename "$0") update|verify

  update  Regenerate golden PNGs inside Linux Docker (commit the PNGs).
  verify  Run golden pixel compares inside Linux Docker (no write).

Flutter version: from mobile/app/.fvmrc (currently $FLUTTER_VERSION)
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

docker run --rm \
  -v "$ROOT":/app \
  -w /app/mobile/app \
  -v "$SDK_VOLUME":/opt/flutter-sdk \
  -v "$DART_TOOL_VOLUME":/app/mobile/app/.dart_tool \
  -e FLUTTER_ROOT=/opt/flutter-sdk \
  -e FLUTTER_VERSION="$FLUTTER_VERSION" \
  -v /dev/null:/app/mobile/app/pubspec_overrides.yaml \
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
    test -f \"\$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf\" \
      || flutter precache --linux
    flutter pub get
    $TEST_CMD_STR
  "

# Docker pub get may rewrite pubspec.lock to the git mk_kit entry; restore local override.
if command -v fvm >/dev/null 2>&1; then
  (cd "$APP" && fvm flutter pub get >/dev/null)
else
  (cd "$APP" && flutter pub get >/dev/null)
fi

if [[ "$MODE" == update ]]; then
  echo "==> Updated:"
  ls -la "$APP"/test/features/auth/presentation/pages/sign_in/goldens/
  echo "Commit the PNG(s) with your test changes."
else
  echo "==> Golden verify OK"
fi
