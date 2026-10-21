# GitHub workflows

Human runbooks for GitHub Actions and day-to-day GitHub usage (not agent guidance — that lives in `AGENTS.md` files).

| Topic | Doc | Workflow |
|---|---|---|
| Pull requests → `main` (analyze/test gate for `core`, `image_processor`, `app`; branch protection) | [Pull requests](./github-pr.md) | [`.github/workflows/pr.yml`](../.github/workflows/pr.yml) |
| Android → Firebase App Distribution (signed APKs) | [Distribute Android](./github-distribute-android.md) | [`.github/workflows/distribute-android.yml`](../.github/workflows/distribute-android.yml) |
| Android emulator integration tests (manual) | [Android integration](./github-android-integration.md) | [`.github/workflows/android-integration.yml`](../.github/workflows/android-integration.yml) |
| Self-hosted Android runner on your Mac (manual, foreground) | [External Android runner](./github-external-runner.md) | [`.github/workflows/android-integration-external.yml`](../.github/workflows/android-integration-external.yml) |

Shared tooling: `gh` CLI (`brew install gh && gh auth login`), Flutter version from `mobile/.fvmrc`.

Goldens (e.g. Sign In in `packages/features/auth`): committed PNGs are Linux-generated. Refresh with `./mobile/scripts/linux_goldens.sh update packages/features/auth` (Docker); check locally with `./mobile/scripts/linux_goldens.sh verify packages/features/auth`. See [Pull requests](./github-pr.md#local-checks-same-as-ci).
