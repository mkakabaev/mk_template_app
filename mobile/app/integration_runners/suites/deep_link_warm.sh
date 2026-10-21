#!/usr/bin/env bash
# Warm deep-link integration smoke: runs the on-device test, waits for a ready
# marker, then opens mk-app:// from the host (adb or simctl). No MethodChannel.
#
# Usage:
#   integration_runners/suites/deep_link_warm.sh <device-id>
#
# Env:
#   FLAVOR                     default: dev
#   DEEP_LINK_URI              default: mk-app://posts/12/comments
#   INTEGRATION_READY_TIMEOUT  seconds to wait for the ready marker (default 600)
#
# Examples:
#   flutter devices
#   integration_runners/suites/deep_link_warm.sh 52002401ead0758f
#   integration_runners/suites/deep_link_warm.sh CA1A61BC-FFEC-43B9-B2DE-08292CA0B62F
set -euo pipefail

RUNNERS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../integration_lib.sh
source "$RUNNERS/integration_lib.sh"

DEVICE="${1:-}"
integration_require_device "$DEVICE"
integration_cd_app

FLAVOR="${FLAVOR:-dev}"
URI="${DEEP_LINK_URI:-mk-app://posts/12/comments}"
MARKER="DEEP_LINK_WARM_TEST_READY"
PLATFORM="$(integration_detect_platform "$DEVICE")"

echo "Device: $DEVICE ($PLATFORM)"
echo "Flavor: $FLAVOR"
echo "URI:    $URI"

trap integration_cleanup EXIT

integration_start_flutter_test "$DEVICE" "$FLAVOR" deep_link_warm \
  --dart-define=DEEP_LINK_FROM_HOST=true \
  integration_test/deep_link_warm_test.dart

integration_wait_for_marker "$MARKER"

echo "Opening deep link from host…"
integration_open_url "$PLATFORM" "$DEVICE" "$URI"

integration_finish
