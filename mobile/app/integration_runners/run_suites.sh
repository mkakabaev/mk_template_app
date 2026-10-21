#!/usr/bin/env bash
# Run one integration suite, or every suite in integration_runners/suites.list.
#
# Usage:
#   integration_runners/run_suites.sh --list
#   integration_runners/run_suites.sh --check <suite|all>
#   integration_runners/run_suites.sh <device-id> [suite|all]
#
# suite defaults to all.
#   integration_runners/run_suites.sh emulator-5554
#   integration_runners/run_suites.sh emulator-5554 deep_link_warm
#   FLAVOR=dev integration_runners/run_suites.sh <device-id> all
set -euo pipefail

RUNNERS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=integration_lib.sh
source "$RUNNERS/integration_lib.sh"

usage() {
  cat <<EOF
Usage:
  $(basename "$0") --list
  $(basename "$0") --check <suite|all>
  $(basename "$0") <device-id> [suite|all]

suite defaults to all. Names are listed in integration_runners/suites.list.
An integration_test/*.dart target runs with the shared Flutter defines.
A *.sh target is a host-assisted runner (see suites/deep_link_warm.sh).
EOF
}

run_suite() {
  local device="$1"
  local name="$2"
  local target
  target="$(integration_suite_target "$name")" || return 1
  echo "==> $name ($target)"
  case "$target" in
    *.sh)
      "$INTEGRATION_RUNNERS/$target" "$device"
      ;;
    *.dart)
      integration_run_flutter_test "$device" "${FLAVOR:-dev}" "$target"
      ;;
    *)
      echo "Unsupported suite target: $target" >&2
      return 1
      ;;
  esac
}

case "${1:-}" in
  -h | --help | help)
    usage
    exit 0
    ;;
  --list)
    integration_print_suite_names
    exit 0
    ;;
  --check)
    if [[ -z "${2:-}" ]]; then
      usage >&2
      exit 1
    fi
    integration_check_suite "$2"
    exit 0
    ;;
  "")
    usage >&2
    exit 1
    ;;
  -*)
    echo "Unknown option: $1" >&2
    usage >&2
    exit 1
    ;;
esac

DEVICE="$1"
SUITE="${2:-all}"
integration_check_suite "$SUITE" >/dev/null
integration_require_device "$DEVICE"

if [[ "$SUITE" == all ]]; then
  loaded="$(integration_load_suites)" || exit 1
  ran=0
  while IFS=$'\t' read -r name _; do
    [[ -z "$name" ]] && continue
    run_suite "$DEVICE" "$name"
    ran=1
  done <<<"$loaded"
  if [[ "$ran" -eq 0 ]]; then
    echo "No suites in integration_runners/suites.list" >&2
    exit 1
  fi
else
  run_suite "$DEVICE" "$SUITE"
fi
