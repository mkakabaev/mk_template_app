# Shared helpers for on-device integration runners.
# Source from a script under integration_runners/ (bash 3.2+). Caller sets -euo pipefail.
#
# Plain suite (no host step): add one line to integration_runners/suites.list
#   my_flow  integration_test/my_flow_test.dart
#
# Host-assisted suite (wait for a log marker, then adb/simctl): a short script
# under suites/ that sources this file, then one line in suites.list pointing
# at that script. See suites/deep_link_warm.sh.
#
#   source "$RUNNERS/integration_lib.sh"
#   integration_require_device "$DEVICE"
#   integration_cd_app
#   PLATFORM="$(integration_detect_platform "$DEVICE")"
#   trap integration_cleanup EXIT
#   integration_start_flutter_test "$DEVICE" "${FLAVOR:-dev}" my_flow \
#     --dart-define=SOME_FLAG=true \
#     integration_test/my_flow_test.dart
#   integration_wait_for_marker MY_FLOW_READY
#   integration_open_url "$PLATFORM" "$DEVICE" "$URI"
#   integration_finish

INTEGRATION_RUNNERS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INTEGRATION_APP="$(cd "$INTEGRATION_RUNNERS/.." && pwd)"

INTEGRATION_TEST_PID=""
INTEGRATION_TAIL_PID=""
INTEGRATION_LOGCAT_PID=""
INTEGRATION_LOG=""

integration_cd_app() {
  cd "$INTEGRATION_APP"
}

integration_require_device() {
  local device="${1:-}"
  if [[ -z "$device" ]]; then
    echo "Device id is required." >&2
    echo "  integration_runners/suites/deep_link_warm.sh <device-id>" >&2
    echo "  integration_runners/run_suites.sh <device-id> [suite|all]" >&2
    echo >&2
    (cd "$INTEGRATION_APP" && flutter devices >&2) || true
    exit 1
  fi
}

integration_resolve_adb() {
  if command -v adb >/dev/null 2>&1; then
    command -v adb
    return
  fi
  local candidate
  for candidate in \
    "${ANDROID_HOME:+$ANDROID_HOME/platform-tools/adb}" \
    "${ANDROID_SDK_ROOT:+$ANDROID_SDK_ROOT/platform-tools/adb}" \
    "$HOME/Library/Android/sdk/platform-tools/adb" \
    /opt/homebrew/bin/adb \
    /usr/local/bin/adb
  do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
      echo "$candidate"
      return
    fi
  done
  echo "adb not found (install platform-tools or set ANDROID_HOME)." >&2
  return 1
}

# Echoes android or ios. Exits on failure.
integration_detect_platform() {
  local device="$1"
  local adb_bin=""
  if adb_bin="$(integration_resolve_adb 2>/dev/null)"; then
    if "$adb_bin" devices 2>/dev/null | awk 'NR>1 && $2=="device" {print $1}' | grep -qx "$device"; then
      echo android
      return
    fi
  fi
  if command -v xcrun >/dev/null 2>&1 && xcrun simctl list devices 2>/dev/null | grep -q "$device"; then
    echo ios
    return
  fi
  if command -v python3 >/dev/null 2>&1 && command -v flutter >/dev/null 2>&1; then
    local detected
    detected="$(
      cd "$INTEGRATION_APP"
      flutter devices --machine 2>/dev/null | python3 -c "
import json,sys
target=sys.argv[1]
for d in json.load(sys.stdin):
  if d.get('id')==target:
    t=(d.get('targetPlatform') or '')
    print('android' if 'android' in t else ('ios' if 'ios' in t else ''))
    break
" "$device" || true
    )"
    if [[ "$detected" == android || "$detected" == ios ]]; then
      echo "$detected"
      return
    fi
  fi
  echo "Could not detect platform for device id: $device" >&2
  exit 1
}

integration_open_url() {
  local platform="$1"
  local device="$2"
  local uri="$3"
  case "$platform" in
    android)
      local adb_bin
      adb_bin="$(integration_resolve_adb)" || return 1
      "$adb_bin" -s "$device" shell am start -a android.intent.action.VIEW -d "$uri"
      ;;
    ios)
      # Simulator UDID. Physical iOS devices are not supported.
      xcrun simctl openurl "$device" "$uri"
      ;;
    *)
      echo "Unknown platform: $platform" >&2
      return 1
      ;;
  esac
}

# Validates suites.list and prints "name<TAB>target" lines.
integration_load_suites() {
  local list="$INTEGRATION_RUNNERS/suites.list"
  local line name target seen=" "
  if [[ ! -f "$list" ]]; then
    echo "Missing $list" >&2
    return 1
  fi
  while IFS= read -r line || [[ -n "$line" ]]; do
    case "$line" in
      '' | '#'*) continue ;;
    esac
    read -r name target _ <<<"$line"
    if [[ -z "${name:-}" || -z "${target:-}" ]]; then
      echo "Invalid suite line (need name and target): $line" >&2
      return 1
    fi
    if [[ ! "$name" =~ ^[A-Za-z0-9_-]+$ ]]; then
      echo "Invalid suite name: $name" >&2
      return 1
    fi
    if [[ "$name" == all ]]; then
      echo "Suite name 'all' is reserved: $line" >&2
      return 1
    fi
    if [[ "$seen" == *" $name "* ]]; then
      echo "Duplicate suite: $name" >&2
      return 1
    fi
    seen="$seen$name "
    case "$target" in
      *.sh)
        if [[ "$target" == *..* || "$target" == /* ]]; then
          echo "Suite script must be a relative path under integration_runners: $target" >&2
          return 1
        fi
        if [[ ! -f "$INTEGRATION_RUNNERS/$target" ]]; then
          echo "Suite script not found: $target" >&2
          return 1
        fi
        ;;
      integration_test/*.dart)
        if [[ "$target" == *..* ]]; then
          echo "Suite test path must not contain ..: $target" >&2
          return 1
        fi
        if [[ ! -f "$INTEGRATION_APP/$target" ]]; then
          echo "Suite test not found: $target" >&2
          return 1
        fi
        ;;
      *)
        echo "Suite target must be *.sh or integration_test/*.dart: $target" >&2
        return 1
        ;;
    esac
    printf '%s\t%s\n' "$name" "$target"
  done <"$list"
}

integration_print_suite_names() {
  local loaded name target
  loaded="$(integration_load_suites)" || return 1
  echo "Suites (integration_runners/suites.list):"
  echo "  all"
  while IFS=$'\t' read -r name target; do
    [[ -z "$name" ]] && continue
    echo "  $name    $target"
  done <<<"$loaded"
}

integration_suite_target() {
  local want="$1"
  local loaded name target
  loaded="$(integration_load_suites)" || return 1
  while IFS=$'\t' read -r name target; do
    if [[ "$name" == "$want" ]]; then
      printf '%s\n' "$target"
      return 0
    fi
  done <<<"$loaded"
  echo "Unknown suite: $want" >&2
  integration_print_suite_names >&2
  return 1
}

# GitHub Actions makes package:test use its github reporter, which then exits
# "No tests were found" after an integration test. The expanded reporter does not.
# INTEGRATION_DISABLE_IMPELLER=true passes --no-enable-impeller (hosted Android CI).
# Call with the name of a non-empty array. bash 3.2 has no namerefs, and an
# empty "${array[@]}" under set -u is an error, so flags are appended in place.
integration_append_flutter_args() {
  local _name="$1"
  if [[ ! "$_name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
    echo "integration_append_flutter_args: bad array name: $_name" >&2
    return 1
  fi
  if [[ "${GITHUB_ACTIONS:-}" == true ]]; then
    eval "${_name}+=(-r expanded)"
  fi
  if [[ "${INTEGRATION_DISABLE_IMPELLER:-}" == true ]]; then
    eval "${_name}+=(--no-enable-impeller)"
  fi
}

integration_check_suite() {
  local suite="$1"
  local target
  if [[ ! "$suite" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "Invalid suite name: $suite" >&2
    return 1
  fi
  if [[ "$suite" == all ]]; then
    integration_print_suite_names
    return 0
  fi
  target="$(integration_suite_target "$suite")" || return 1
  echo "$suite -> $target"
}

# Foreground flutter test for a plain integration_test/*.dart suite.
# Always passes --dart-define=RIVERPOD_PAGES=true.
integration_run_flutter_test() {
  local device="$1"
  local flavor="$2"
  shift 2
  local platform
  integration_cd_app
  platform="$(integration_detect_platform "$device")"
  echo "Device: $device ($platform)"
  echo "Flavor: $flavor"
  echo "Test:   $*"
  local flutter_cmd=(
    flutter test
    --dart-define=RIVERPOD_PAGES=true
    -d "$device"
    --flavor "$flavor"
  )
  integration_append_flutter_args flutter_cmd
  flutter_cmd+=("$@")
  "${flutter_cmd[@]}"
}

# Starts flutter test in the background. Log is tailed to stdout.
# Sets INTEGRATION_TEST_PID, INTEGRATION_TAIL_PID, INTEGRATION_LOG.
# Always passes --dart-define=RIVERPOD_PAGES=true.
integration_start_flutter_test() {
  local device="$1"
  local flavor="$2"
  local log_prefix="$3"
  shift 3

  if [[ -z "$device" || -z "$flavor" || -z "$log_prefix" ]]; then
    echo "integration_start_flutter_test: device, flavor, and log prefix are required" >&2
    return 1
  fi

  integration_cd_app
  INTEGRATION_LOG="$(mktemp -t "${log_prefix}.XXXXXX")" || return 1
  : >"$INTEGRATION_LOG"

  # print() from the on-device test is not in `flutter test` stdout. On Android
  # it shows up in logcat, which is what the ready-marker wait has to see.
  integration_start_logcat "$device"

  local flutter_cmd=(flutter test --dart-define=RIVERPOD_PAGES=true -d "$device" --flavor "$flavor")
  integration_append_flutter_args flutter_cmd
  flutter_cmd+=("$@")
  if command -v stdbuf >/dev/null 2>&1; then
    flutter_cmd=(stdbuf -oL -eL "${flutter_cmd[@]}")
  fi
  # Append, same as logcat. A second `>` would truncate the logcat lines.
  "${flutter_cmd[@]}" >>"$INTEGRATION_LOG" 2>&1 &
  INTEGRATION_TEST_PID=$!

  tail -n +1 -f "$INTEGRATION_LOG" &
  INTEGRATION_TAIL_PID=$!
}

# Append Android flutter logs to INTEGRATION_LOG. No-op on iOS.
integration_start_logcat() {
  local device="$1"
  local platform adb_bin
  platform="$(integration_detect_platform "$device")"
  if [[ "$platform" != android ]]; then
    return 0
  fi
  adb_bin="$(integration_resolve_adb)" || return 0
  "$adb_bin" -s "$device" logcat -c >/dev/null 2>&1 || true
  # flutter:I carries the ready marker. The other tags are process death and
  # Java crashes; '*:S' would hide those and the next failure would look silent.
  "$adb_bin" -s "$device" logcat -v brief \
    'flutter:I' \
    'AndroidRuntime:E' \
    'ActivityManager:I' \
    'DEBUG:F' \
    '*:S' \
    >>"$INTEGRATION_LOG" 2>&1 &
  INTEGRATION_LOGCAT_PID=$!
}

# Blocks until marker appears in the flutter test log.
# INTEGRATION_READY_TIMEOUT (seconds, default 600) or pass a timeout as $2.
integration_wait_for_marker() {
  local marker="$1"
  local timeout="${2:-${INTEGRATION_READY_TIMEOUT:-600}}"
  local deadline=$((SECONDS + timeout))

  if [[ -z "${INTEGRATION_TEST_PID:-}" || -z "${INTEGRATION_LOG:-}" ]]; then
    echo "integration_wait_for_marker: test was not started" >&2
    return 1
  fi

  echo "Waiting for marker: $marker (${timeout}s)"

  while ! grep -qF "$marker" "$INTEGRATION_LOG" 2>/dev/null; do
    if ! kill -0 "$INTEGRATION_TEST_PID" 2>/dev/null; then
      set +e
      wait "$INTEGRATION_TEST_PID"
      set -e
      INTEGRATION_TEST_PID=""
      echo "Flutter test exited before ready marker. Log:" >&2
      cat "$INTEGRATION_LOG" >&2 || true
      exit 1
    fi
    if ((SECONDS >= deadline)); then
      kill "$INTEGRATION_TEST_PID" 2>/dev/null || true
      set +e
      wait "$INTEGRATION_TEST_PID"
      set -e
      INTEGRATION_TEST_PID=""
      echo "Timed out waiting for $marker (${timeout}s)." >&2
      exit 1
    fi
    sleep 0.5
  done
}

# Waits for the background flutter test and returns its status.
integration_finish() {
  local status=0
  if [[ -z "${INTEGRATION_TEST_PID:-}" ]]; then
    echo "integration_finish: test was not started" >&2
    return 1
  fi
  set +e
  wait "$INTEGRATION_TEST_PID"
  status=$?
  set -e
  INTEGRATION_TEST_PID=""
  return "$status"
}

# EXIT trap for host-assisted scripts. Preserves the status that entered the trap.
integration_cleanup() {
  local status=$?
  if [[ -n "${INTEGRATION_TEST_PID:-}" ]] && kill -0 "$INTEGRATION_TEST_PID" 2>/dev/null; then
    kill "$INTEGRATION_TEST_PID" 2>/dev/null || true
    wait "$INTEGRATION_TEST_PID" 2>/dev/null || true
  fi
  if [[ -n "${INTEGRATION_LOGCAT_PID:-}" ]] && kill -0 "$INTEGRATION_LOGCAT_PID" 2>/dev/null; then
    kill "$INTEGRATION_LOGCAT_PID" 2>/dev/null || true
    wait "$INTEGRATION_LOGCAT_PID" 2>/dev/null || true
  fi
  if [[ -n "${INTEGRATION_TAIL_PID:-}" ]] && kill -0 "$INTEGRATION_TAIL_PID" 2>/dev/null; then
    kill "$INTEGRATION_TAIL_PID" 2>/dev/null || true
    wait "$INTEGRATION_TAIL_PID" 2>/dev/null || true
  fi
  if [[ -n "${INTEGRATION_LOG:-}" ]]; then
    rm -f "$INTEGRATION_LOG"
  fi
  INTEGRATION_TEST_PID=""
  INTEGRATION_TAIL_PID=""
  INTEGRATION_LOGCAT_PID=""
  INTEGRATION_LOG=""
  exit "$status"
}
