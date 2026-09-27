#!/usr/bin/env bash
# Warm deep-link integration smoke: runs the on-device test, waits for a ready
# marker, then opens mk-app:// from the host (adb or simctl). No MethodChannel.
#
# Usage:
#   test_runners/deep_link_warm.sh <device-id>
#
# Env:
#   FLAVOR          default: dev
#   DEEP_LINK_URI   default: mk-app://posts/12/comments
#
# Examples:
#   flutter devices
#   test_runners/deep_link_warm.sh 52002401ead0758f
#   test_runners/deep_link_warm.sh CA1A61BC-FFEC-43B9-B2DE-08292CA0B62F
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

DEVICE="${1:-}"
if [[ -z "$DEVICE" ]]; then
  echo "Usage: $0 <device-id>" >&2
  echo >&2
  flutter devices >&2 || true
  exit 1
fi

FLAVOR="${FLAVOR:-dev}"
URI="${DEEP_LINK_URI:-mk-app://posts/12/comments}"
MARKER="DEEP_LINK_WARM_TEST_READY"
LOG="$(mktemp -t deep_link_warm.XXXXXX)"
TAIL_PID=""
cleanup() {
  [[ -n "$TAIL_PID" ]] && kill "$TAIL_PID" 2>/dev/null || true
  rm -f "$LOG"
}
trap cleanup EXIT

detect_platform() {
  local adb_bin=""
  if command -v adb >/dev/null 2>&1; then
    adb_bin="$(command -v adb)"
  elif [[ -x "$HOME/Library/Android/sdk/platform-tools/adb" ]]; then
    adb_bin="$HOME/Library/Android/sdk/platform-tools/adb"
  elif [[ -n "${ANDROID_HOME:-}" && -x "$ANDROID_HOME/platform-tools/adb" ]]; then
    adb_bin="$ANDROID_HOME/platform-tools/adb"
  fi
  if [[ -n "$adb_bin" ]] && "$adb_bin" devices 2>/dev/null | awk 'NR>1 && $2=="device" {print $1}' | grep -qx "$DEVICE"; then
    echo android
    return
  fi
  if command -v xcrun >/dev/null 2>&1 && xcrun simctl list devices 2>/dev/null | grep -q "$DEVICE"; then
    echo ios
    return
  fi
  if command -v python3 >/dev/null 2>&1; then
    local p
    p="$(flutter devices --machine 2>/dev/null | python3 -c "
import json,sys
target=sys.argv[1]
for d in json.load(sys.stdin):
  if d.get('id')==target:
    t=(d.get('targetPlatform') or '')
    print('android' if 'android' in t else ('ios' if 'ios' in t else ''))
    break
" "$DEVICE" || true)"
    if [[ "$p" == android || "$p" == ios ]]; then
      echo "$p"
      return
    fi
  fi
  echo "Could not detect platform for device id: $DEVICE" >&2
  exit 1
}

PLATFORM="$(detect_platform)"

resolve_adb() {
  if command -v adb >/dev/null 2>&1; then
    command -v adb
    return
  fi
  local c
  for c in \
    "${ANDROID_HOME:+$ANDROID_HOME/platform-tools/adb}" \
    "${ANDROID_SDK_ROOT:+$ANDROID_SDK_ROOT/platform-tools/adb}" \
    "$HOME/Library/Android/sdk/platform-tools/adb" \
    /opt/homebrew/bin/adb \
    /usr/local/bin/adb
  do
    if [[ -n "$c" && -x "$c" ]]; then
      echo "$c"
      return
    fi
  done
  echo "adb not found (install platform-tools or set ANDROID_HOME)." >&2
  exit 1
}

open_link() {
  case "$PLATFORM" in
    android)
      local adb_bin
      adb_bin="$(resolve_adb)"
      "$adb_bin" -s "$DEVICE" shell am start -a android.intent.action.VIEW -d "$URI"
      ;;
    ios)
      # Simulator UDID. Physical iOS devices are not supported by this script.
      xcrun simctl openurl "$DEVICE" "$URI"
      ;;
  esac
}

DART_DEFINES=(
  --dart-define=RIVERPOD_PAGES=true
)

echo "Device:        $DEVICE ($PLATFORM)"
echo "Flavor:        $FLAVOR"
echo "DART_DEFINES: ${DART_DEFINES[@]}"
echo "URI:          $URI"
echo "Waiting for marker: $MARKER"


: >"$LOG"
flutter test "${DART_DEFINES[@]}" integration_test/deep_link_warm_test.dart \
  -d "$DEVICE" \
  --flavor "$FLAVOR" \
  --dart-define=DEEP_LINK_FROM_HOST=true \
  >"$LOG" 2>&1 &
TEST_PID=$!

tail -n +1 -f "$LOG" &
TAIL_PID=$!

deadline=$((SECONDS + 600))
while ! grep -qF "$MARKER" "$LOG" 2>/dev/null; do
  if ! kill -0 "$TEST_PID" 2>/dev/null; then
    wait "$TEST_PID" || true
    echo "Flutter test exited before ready marker. Log:" >&2
    cat "$LOG" >&2 || true
    exit 1
  fi
  if (( SECONDS >= deadline )); then
    kill "$TEST_PID" 2>/dev/null || true
    wait "$TEST_PID" 2>/dev/null || true
    echo "Timed out waiting for $MARKER (10m)." >&2
    exit 1
  fi
  sleep 0.5
done

echo "Opening deep link from host…"
open_link

set +e
wait "$TEST_PID"
STATUS=$?
set -e
exit "$STATUS"
