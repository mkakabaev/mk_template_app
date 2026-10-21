# External Android runner

Learning path for a self-hosted GitHub Actions runner on your Mac. Android Studio's emulator is already the device. The listener is a foreground terminal script. Jobs then check out the repo and run `test_runners/run.sh`.

Index of all GitHub docs: [GitHub workflows](./github-workflow.md).

| Piece | Where |
|---|---|
| Listener | [`mobile/app/test_runners/external_runner.zsh`](../mobile/app/test_runners/external_runner.zsh) |
| Workflow | [`.github/workflows/android-integration-external.yml`](../.github/workflows/android-integration-external.yml) |

The GitHub-hosted workflow still boots an emulator on `ubuntu-latest`. This one uses the emulator you already started locally.

## Run

Boot an emulator in Android Studio. From `mobile/app`:

```bash
test_runners/external_runner.zsh
```

The first start downloads the macOS Actions runner into `test_runners/.github-runner/` (gitignored; it holds credentials) and registers this machine with the label `android`. That registration uses a token that expires after about an hour. The token is only for `config.sh`. The listener after that is `./run.sh`, and it stays in this terminal.

From another terminal:

```bash
gh workflow run "Android integration (external)" -f suite=deep_link_warm
```

The workflow must be on `main` before GitHub shows it. `gh` needs permission to administer this repo's Actions runners (`gh auth status`).

Ctrl-C stops the listener and removes the registration. If removal fails, delete the offline runner under **Settings → Actions → Runners**.

```bash
test_runners/external_runner.zsh remove
```

The script uses `fvm` and the Flutter version in `mobile/.fvmrc`, and `~/Library/Android/sdk/platform-tools/adb`. It puts both on the runner `PATH` (via the runner `.env`) so the job's `flutter` and `adb` commands hit those binaries. The workflow always targets `emulator-5554`.

The Actions runner bundle version is pinned in `external_runner.zsh`. If that pin moves while this machine is still registered, run `test_runners/external_runner.zsh remove`, then start again so the new tarball can replace `test_runners/.github-runner/`.

This workflow is `workflow_dispatch` only. Do not point `pull_request` from a public repo at this runner: a fork would execute code on this Mac.
