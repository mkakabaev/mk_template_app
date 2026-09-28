#!/bin/zsh
# cSpell: ignore unattended
#
# Foreground GitHub Actions runner on this Mac. No Docker.
# Boot an Android Studio emulator first (adb should show emulator-5554), then
# from mobile/app, in a terminal where `flutter` and `adb` already work:
#
#   test_runners/external_runner.zsh
#
# Ctrl-C stops the listener and removes the GitHub registration.
# The one-hour token is used only the first time config.sh runs.
# See docs/github-external-runner.md.

set -e
source "${0:A:h}/../../../scripts/script_lib.zsh"

typeset -r runner_version="2.337.0"
typeset -r runner_dir="${0:A:h}/.github-runner"
typeset -r script_name="${0:t}"
typeset -r expected_device="emulator-5554"

print_usage() {
    print_bold "Usage: ${script_name} [run|remove] [--name=mk-android-mac] [--repo=owner/name]"
    print_bold ""
    print_bold "  run      Download the runner if needed, register, and listen (default)."
    print_bold "  remove   Delete this machine's registration from GitHub."
    print_bold ""
    print_bold "Start this from a terminal where flutter and adb are on PATH."
    print_bold "The listener stays in the foreground. Jobs use that same PATH."
}

typeset -A OPTS
cmd="${1:-run}"
if [[ $# -gt 0 ]]; then
    shift
fi
while [[ $# -gt 0 ]]; do
    case "$1" in
        --*=*)
            key="${1%%=*}"
            key="${key#--}"
            OPTS[$key]="${1#*=}"
            shift
            ;;
        -h|--help|help)
            print_usage
            exit 0
            ;;
        *)
            die "Unexpected argument: $1"
            ;;
    esac
done

require_cmd() {
    local name="$1"
    if ! command -v "$name" >/dev/null 2>&1; then
        die "Missing '$name' on PATH."
    fi
}

runner_arch() {
    case "$(uname -m)" in
        arm64) print -r -- "osx-arm64" ;;
        x86_64) print -r -- "osx-x64" ;;
        *) die "Unsupported CPU: $(uname -m). This script is for macOS." ;;
    esac
}

current_repo() {
    if [[ -n "${OPTS[repo]:-}" ]]; then
        print -r -- "${OPTS[repo]}"
        return
    fi
    require_cmd gh
    gh repo view --json nameWithOwner --jq .nameWithOwner
}

ensure_runner_downloaded() {
    if [[ -x "${runner_dir}/config.sh" && -x "${runner_dir}/run.sh" ]]; then
        return
    fi
    require_cmd curl
    local arch url
    arch="$(runner_arch)"
    url="https://github.com/actions/runner/releases/download/v${runner_version}/actions-runner-${arch}-${runner_version}.tar.gz"
    print_header "Downloading Actions runner ${runner_version} (${arch})"
    mkdir -p "$runner_dir"
    curl -fL --retry 3 -o "${runner_dir}/runner.tgz" "$url"
    tar -xzf "${runner_dir}/runner.tgz" -C "$runner_dir"
    rm -f "${runner_dir}/runner.tgz"
}

configure_if_needed() {
    if [[ -f "${runner_dir}/.runner" ]]; then
        print_bold "Already registered. Starting the listener."
        return
    fi
    local repo token name
    repo="$(current_repo)"
    name="${OPTS[name]:-mk-android-mac}"
    print_header "Requesting a one-hour registration token for ${repo}."
    token="$(gh api -X POST "repos/${repo}/actions/runners/registration-token" --jq .token)"
    if [[ -z "$token" ]]; then
        die "GitHub did not return a registration token. Check 'gh auth status' (repo scope)."
    fi
    (
        cd "$runner_dir"
        ./config.sh --unattended --replace \
            --url "https://github.com/${repo}" \
            --token "$token" \
            --name "$name" \
            --labels android \
            --work _work
    )
}

remove_registration() {
    if [[ ! -f "${runner_dir}/.runner" ]]; then
        print_bold "This runner is not registered."
        return 0
    fi
    require_cmd gh
    local repo token
    repo="$(current_repo)"
    print_header "Removing GitHub registration for ${repo}."
    if ! token="$(gh api -X POST "repos/${repo}/actions/runners/remove-token" --jq .token)" || [[ -z "$token" ]]; then
        print_bold "Could not request a remove token. Delete the offline runner under Settings → Actions → Runners."
        return 0
    fi
    if ! (cd "$runner_dir" && ./config.sh remove --unattended --token "$token"); then
        print_bold "Remove failed. Delete the offline runner under Settings → Actions → Runners."
    fi
}

warn_if_emulator_missing() {
    local online
    online="$(adb devices | awk 'NR>1 && $2=="device" {print $1}')"
    if print -r -- "$online" | grep -qx "$expected_device"; then
        print_bold "Device ${expected_device} is online."
        return
    fi
    print_bold "No ${expected_device} yet. Boot an emulator in Android Studio before dispatching a job."
    adb devices || true
}

run_listener() {
    if [[ "$system_name" != "Darwin" ]]; then
        die "This listener is for macOS. system reports ${system_name}."
    fi
    require_cmd gh
    require_cmd flutter
    require_cmd adb
    print_bold "flutter: $(command -v flutter)"
    print_bold "adb:     $(command -v adb)"
    ensure_runner_downloaded
    configure_if_needed
    warn_if_emulator_missing
    print_header "Listening. Leave this terminal open, then from another terminal:"
    print_bold "  gh workflow run \"Android integration (external)\" -f suite=deep_link_warm"
    print_bold "Ctrl-C stops the listener and removes the GitHub registration."

    local pid status
    (
        cd "$runner_dir"
        ./run.sh
    ) &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; remove_registration; exit 0' INT TERM
    set +e
    wait "$pid"
    status=$?
    set -e
    remove_registration
    exit "$status"
}

case "$cmd" in
    run)
        run_listener
        ;;
    remove)
        remove_registration
        ;;
    -h|--help|help)
        print_usage
        ;;
    *)
        print_usage >&2
        die "Unknown command: $cmd"
        ;;
esac
