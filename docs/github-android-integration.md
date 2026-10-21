# Android integration tests

Human runbook for on-device Flutter integration tests on an Android emulator.

Index of all GitHub docs: [GitHub workflows](./github-workflow.md).

Workflow: [`.github/workflows/android-integration.yml`](../.github/workflows/android-integration.yml)

Manual only. The job boots an emulator, so it does not run on pull requests or pushes.

## Run

**Actions → Android integration → Run workflow**, or:

```bash
gh workflow run "Android integration" -f suite=all
gh workflow run "Android integration" -f suite=deep_link_warm
```

`suite` is `all` or a name from [`mobile/app/integration_runners/suites.list`](../mobile/app/integration_runners/suites.list).

The job uses `ubuntu-latest` (KVM) and an API 34 `google_apis` / `x86_64` emulator (Nexus 4). Flavor is `dev`. No backend: the current smoke uses test fakes. Debug builds use the SDK debug keystore, so this workflow does not need Android signing secrets. The debug APK is compiled before the emulator starts, so the NDK download does not run on the same CPUs as QEMU.

A self-hosted alternative runs the same `integration_runners/run_suites.sh` on this Mac, against the Android Studio emulator: [External Android runner](./github-external-runner.md).

## Suites

| Kind | How to add it |
|---|---|
| Plain `integration_test` | One line in `suites.list`: `my_flow  integration_test/my_flow_test.dart` |
| Host opens a link (or similar) after the app is ready | A short script under `integration_runners/suites/` that sources `integration_lib.sh`, plus a `suites.list` line pointing at that script. Copy `suites/deep_link_warm.sh`. |

Shared helpers (device platform, `adb` / `simctl`, background `flutter test`, ready-marker wait) live in `integration_runners/integration_lib.sh`. Every suite gets `--dart-define=RIVERPOD_PAGES=true` and `--flavor` (`FLAVOR`, default `dev`).

Locally, from `mobile/app`:

```bash
flutter devices
integration_runners/run_suites.sh <device-id>              # all suites
integration_runners/run_suites.sh <device-id> deep_link_warm
integration_runners/suites/deep_link_warm.sh <device-id>   # same warm deep-link smoke
integration_runners/run_suites.sh --list
```

`deep_link_warm` starts the on-device test, waits for `DEEP_LINK_WARM_TEST_READY`, then opens `mk-app://posts/12/comments`. See [Navigation](../mobile/app/docs/navigation.md).

## Troubleshooting

- **Not enough space to create userdata partition** — the runner disk filled up before the emulator could allocate the AVD. The workflow deletes unused preinstalled toolchains and sets `disk-size: 2048M`. The Quickboot warning above that fatal line is unrelated.
- **detected a hanging thread QEMU2** — the emulator was up while Gradle unzipped the NDK and compiled native code, and the software GPU stopped getting CPU. The debug APK is compiled before the emulator boots, on a Nexus 4 (not Pixel 6) with 2 GB RAM.
- **Unknown suite** — the validate step lists `suites.list` before the emulator boots. Fix the name and re-run.
- **Emulator did not boot / GPU flag** — the workflow passes `-gpu swangle_indirect` because current emulator builds removed `swiftshader_indirect`. If a newer emulator rejects that flag, switch the option to `-gpu auto`.
- **Flutter test exited before ready marker / did not complete** — the on-device `print` is in logcat, not in `flutter test` stdout. The runner tails `adb logcat` for `DEEP_LINK_WARM_TEST_READY`, then opens the link. `DEEP_LINK_WARM_TEST_PUMPING` with no ready marker means the first frame never arrived. Hosted CI sets `INTEGRATION_DISABLE_IMPELLER=true` because Impeller on `swangle_indirect` stalls that frame. The `adb emu kill` "connection refused" line after a failed script is the emulator already being gone.
- **Ready marker timeout** — CI sets `INTEGRATION_READY_TIMEOUT=2400` (cold Gradle). Locally the default is 600 seconds.
- **`mk_kit` clone fails** — same as the [PR workflow](./github-pr.md): private git dependency needs `GH_PAT` or a public URL.
