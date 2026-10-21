#!/usr/bin/env bash
# Linux golden PNG update / verify (same Flutter version as PR CI).
#
# Runs flutter test inside Docker so committed PNGs match ubuntu PR runners.
# Works for any Flutter package under mobile/ that has @Tags(['golden']) tests.
#
#   ./mobile/scripts/linux_goldens.sh update <package-dir>
#   ./mobile/scripts/linux_goldens.sh verify <package-dir>
#   ./mobile/scripts/linux_goldens.sh update <package-dir> -- path/to/foo_golden_test.dart
#
# <package-dir> is relative to mobile/ (e.g. packages/features/auth) or absolute.
#
# Requires Docker. Clones Flutter from .fvmrc into a named volume on first use.
# The Docker image is a Linux shell only; Flutter comes from the volume pinned
# to mobile/.fvmrc (not the image's preinstalled SDK).
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOBILE="$(cd "$SCRIPTS/.." && pwd)"
ROOT="$(cd "$MOBILE/.." && pwd)"

FLUTTER_VERSION="$(python3 -c "import json; print(json.load(open('$MOBILE/.fvmrc'))['flutter'])")"
IMAGE="${FLUTTER_DOCKER_IMAGE:-ghcr.io/cirruslabs/flutter:stable}"
SDK_VOLUME="${FLUTTER_DOCKER_VOLUME:-flutter-sdk-$FLUTTER_VERSION}"
DART_TOOL_VOLUME="${FLUTTER_DART_TOOL_VOLUME:-flutter-dart-tool-$FLUTTER_VERSION}"

usage() {
  cat <<EOF
Usage: $(basename "$0") update|verify <package-dir> [-- <test paths...>]

  update  Regenerate golden PNGs inside Linux Docker (commit the PNGs).
  verify  Run golden pixel compares inside Linux Docker (no write).

  package-dir  Path relative to mobile/ (e.g. packages/features/auth),
               or an absolute path under mobile/.

  Optional test paths (after --) are relative to the package. Default is
  every test tagged golden in that package.

Example:
  $(basename "$0") update packages/features/auth
  $(basename "$0") verify packages/features/auth
  $(basename "$0") update packages/features/auth -- \\
    test/presentation/pages/sign_in/sign_in_golden_test.dart

Flutter version: from mobile/.fvmrc (currently $FLUTTER_VERSION)
EOF
}

MODE="${1:-}"
case "$MODE" in
  update | verify) ;;
  -h | --help | help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
shift

PACKAGE_ARG="${1:-}"
if [[ -z "$PACKAGE_ARG" ]]; then
  usage >&2
  exit 1
fi
shift

if [[ "$PACKAGE_ARG" = /* ]]; then
  PACKAGE_DIR="$PACKAGE_ARG"
else
  PACKAGE_DIR="$MOBILE/$PACKAGE_ARG"
fi
PACKAGE_DIR="$(cd "$PACKAGE_DIR" && pwd)"

case "$PACKAGE_DIR" in
  "$MOBILE" | "$MOBILE"/*) ;;
  *)
    echo "Package must be under mobile/: $PACKAGE_DIR" >&2
    exit 1
    ;;
esac
PACKAGE_REL="${PACKAGE_DIR#"$MOBILE"/}"

TEST_PATHS=()
if [[ "${1:-}" == -- ]]; then
  shift
  TEST_PATHS=("$@")
elif [[ $# -gt 0 ]]; then
  echo "Unexpected arguments: $*" >&2
  echo "Pass test paths after --" >&2
  usage >&2
  exit 1
fi

if [[ ${#TEST_PATHS[@]} -gt 0 ]]; then
  for p in "${TEST_PATHS[@]}"; do
    if [[ ! -f "$PACKAGE_DIR/$p" ]]; then
      echo "Test not found: $PACKAGE_DIR/$p" >&2
      exit 1
    fi
  done
fi

TEST_CMD=(flutter test --tags golden)
if [[ "$MODE" == update ]]; then
  TEST_CMD=(flutter test --update-goldens --tags golden)
fi
if [[ ${#TEST_PATHS[@]} -gt 0 ]]; then
  TEST_CMD+=("${TEST_PATHS[@]}")
fi

echo "==> goldens $MODE ($PACKAGE_REL, Flutter $FLUTTER_VERSION, image $IMAGE)"

TEST_CMD_STR=$(printf '%q ' "${TEST_CMD[@]}")
WORK_DIR="/app/mobile/$PACKAGE_REL"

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
  -w "$WORK_DIR" \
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
  echo "==> Updated golden PNGs under $PACKAGE_REL (if any):"
  find "$PACKAGE_DIR" -type d -name goldens -print0 2>/dev/null \
    | while IFS= read -r -d '' d; do
        ls -la "$d"
      done
  echo "Commit the PNG(s) with your test changes."
else
  echo "==> Golden verify OK ($PACKAGE_REL)"
fi
