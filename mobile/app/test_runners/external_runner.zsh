#!/bin/zsh
# cSpell: ignore unattended
#
# Foreground GitHub Actions runner on this Mac. No Docker.
# Boot an Android Studio emulator first (adb should show emulator-5554), then
# from mobile/app:
#
#   test_runners/external_runner.zsh
#
# Flutter comes from fvm, using mobile/.fvmrc.
# adb is ~/Library/Android/sdk/platform-tools/adb.
# Ctrl-C stops the listener and removes the GitHub registration.
# The one-hour token is used only the first time config.sh runs.
# See docs/github-external-runner.md.

set -e
source "${0:A:h}/../../../scripts/script_lib.zsh"

typeset -r runner_version="2.338.0"
typeset -r runner_dir="${0:A:h}/.github-runner"
typeset -r runner_bundle_stamp="${runner_dir}/.runner_bundle_version"
typeset -r script_name="${0:t}"
typeset -r expected_device="emulator-5554"
typeset -r android_sdk="${HOME}/Library/Android/sdk"
typeset -r adb_bin="${android_sdk}/platform-tools/adb"

print_usage() {
    print_bold "Usage: ${script_name} [run|remove] [--name=mk-android-mac] [--repo=owner/name]"
    print_bold ""
    print_bold "  run      Download the runner if needed, register, and listen (default)."
    print_bold "  remove   Delete this machine's registration from GitHub."
    print_bold ""
    print_bold "Uses fvm (mobile/.fvmrc) and ~/Library/Android/sdk/platform-tools/adb."
    print_bold "The listener stays in the foreground."
    print_bold "Pinned Actions runner: ${runner_version}."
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
    github_repo
}

installed_runner_version() {
    if [[ -f "$runner_bundle_stamp" ]]; then
        print -r -- "$(<"$runner_bundle_stamp")"
        return
    fi
    print -r -- ""
}

ensure_runner_downloaded() {
    local have
    have="$(installed_runner_version)"
    if [[ -x "${runner_dir}/config.sh" && -x "${runner_dir}/run.sh" && "$have" == "$runner_version" ]]; then
        return
    fi

    if [[ -f "${runner_dir}/.runner" ]]; then
        if [[ ! -x "${runner_dir}/config.sh" || ! -x "${runner_dir}/run.sh" ]]; then
            die "Registration exists but runner binaries are missing under ${runner_dir}. Delete the offline runner under Settings → Actions → Runners, remove that directory, and run again."
        fi
        if [[ "$have" != "$runner_version" ]]; then
            print_bold "Registered runner bundle is ${have:-unknown}; this script pins ${runner_version}."
            print_bold "Run '${script_name} remove', then start again to upgrade."
        fi
        return
    fi

    require_cmd curl
    local arch url
    arch="$(runner_arch)"
    url="https://github.com/actions/runner/releases/download/v${runner_version}/actions-runner-${arch}-${runner_version}.tar.gz"
    if [[ -d "$runner_dir" ]]; then
        print_header "Replacing Actions runner bundle (${have:-none} → ${runner_version})"
        rm -rf "$runner_dir"
    else
        print_header "Downloading Actions runner ${runner_version} (${arch})"
    fi
    mkdir -p "$runner_dir"
    curl -fL --retry 3 -o "${runner_dir}/runner.tgz" "$url"
    tar -xzf "${runner_dir}/runner.tgz" -C "$runner_dir"
    rm -f "${runner_dir}/runner.tgz"
    print -r -- "$runner_version" >"$runner_bundle_stamp"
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
    ensure_runner_downloaded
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
    if [[ ! -x "$adb_bin" ]]; then
        print_bold "adb not found at ${adb_bin}. Boot an emulator after installing the Android SDK."
        return
    fi
    online="$("$adb_bin" devices | awk 'NR>1 && $2=="device" {print $1}')"
    if print -r -- "$online" | grep -qx "$expected_device"; then
        print_bold "Device ${expected_device} is online."
        return
    fi
    print_bold "No ${expected_device} yet. Boot an emulator in Android Studio before dispatching a job."
    "$adb_bin" devices || true
}

# Jobs call `flutter` and `adb`. Put the .fvmrc SDK and Android platform-tools
# on PATH, and persist that in the runner .env so the job worker sees them.
prepare_toolchain() {
    require_cmd fvm
    if [[ ! -x "$adb_bin" ]]; then
        die "adb not found at ${adb_bin}"
    fi
    local flutter_sdk
    print_header "Installing Flutter from mobile/.fvmrc"
    (cd "$mobile_directory" && fvm install)
    local flutter_bin
    flutter_bin="$(cd "$mobile_directory" && fvm exec which flutter)"
    flutter_sdk="${flutter_bin:h:h}"
    if [[ ! -x "$flutter_bin" ]]; then
        die "fvm did not provide Flutter at ${flutter_bin}"
    fi
    export ANDROID_HOME="$android_sdk"
    export ANDROID_SDK_ROOT="$android_sdk"
    export PATH="${flutter_sdk}/bin:${android_sdk}/platform-tools:${android_sdk}/emulator:${PATH}"
    cat > "${runner_dir}/.env" <<EOF
ANDROID_HOME=${ANDROID_HOME}
ANDROID_SDK_ROOT=${ANDROID_SDK_ROOT}
PATH=${PATH}
EOF
    print_bold "flutter: ${flutter_sdk}/bin/flutter"
    print_bold "adb:     ${adb_bin}"
}

run_listener() {
    if [[ "$system_name" != "Darwin" ]]; then
        die "This listener is for macOS. system reports ${system_name}."
    fi
    require_cmd gh
    require_cmd fvm
    ensure_runner_downloaded
    prepare_toolchain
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
