# Distribute Android (Firebase App Distribution)

Human runbook for building signed Android APKs and uploading them to Firebase App Distribution.

Index of all GitHub docs: [GitHub workflows](./github-workflow.md).

Workflow: [`.github/workflows/distribute-android.yml`](../.github/workflows/distribute-android.yml)

Builds signed **release APKs** per Flutter flavor and uploads them to Firebase App Distribution. Also attaches the APK + `build-info.json` as a GitHub Actions artifact. No Fastlane. Keep this workflow file name when adding iOS later (`distribute-ios.yml`); `github.run_number` is per workflow file and must stay monotonic for Android `versionCode`.

## Triggers

| Trigger                                         | Flavors                                  |
| ----------------------------------------------- | ---------------------------------------- |
| **Actions → Distribute Android → Run workflow** | `all` / `dev` / `stage` / `prod` (input) |
| **Push to `main`**                              | `stage` only                             |
| **Tag `v*`** (e.g. `v1.2.0`)                    | `prod` only                              |

Manual inputs:

- `flavor` — which app(s) to ship
- `build_name` — optional marketing version override (rebuild prod as `1.2.0` without moving the tag)
- `notes` — optional FAD “What’s new” override

## Versioning

- `--build-number` = `github.run_number` for this workflow (not committed; increases every run / re-run)
- `--build-name` = dispatch override, or tag without `v`, or left side of `mobile/app/pubspec.yaml` `version:`

| Field                    | Meaning                   | Same-version rebuild  |
| ------------------------ | ------------------------- | --------------------- |
| **Build name** (`1.2.0`) | Marketing / `versionName` | **May stay the same** |
| **Build number** (`47`)  | Android `versionCode`     | **Must increase**     |

## One-time GitHub configuration

Repo → **Settings → Secrets and variables → Actions**.

Credentials go under **Secrets**. Non-sensitive ids go under **Variables** (same settings page, Variables tab). Do not use GitHub Environments for these unless you later want approval gates.

### Secrets — signing

Per flavor; paths match `mobile/other/secrets/android/keystores/` used by Gradle:

| Secret                              | Contents                                 |
| ----------------------------------- | ---------------------------------------- |
| `ANDROID_KEYSTORE_DEV`              | Base64 of `dev.keystore`                 |
| `ANDROID_KEYSTORE_STAGE`            | Base64 of `stage.keystore`               |
| `ANDROID_KEYSTORE_PROD`             | Base64 of `prod.keystore`                |
| `ANDROID_KEYSTORE_PROPERTIES_DEV`   | Full text of `dev.keystore.properties`   |
| `ANDROID_KEYSTORE_PROPERTIES_STAGE` | Full text of `stage.keystore.properties` |
| `ANDROID_KEYSTORE_PROPERTIES_PROD`  | Full text of `prod.keystore.properties`  |

Encode a keystore (from a machine that already has local secrets):

```bash
base64 -i mobile/other/secrets/android/keystores/dev.keystore | pbcopy
# paste into ANDROID_KEYSTORE_DEV

# properties: paste file contents as-is (must include storeFile=dev.keystore etc.)
cat mobile/other/secrets/android/keystores/dev.keystore.properties
```

Generate local keystores if needed: `mobile/other/secrets/android/generate_keystore.zsh --flavor=dev` (and stage/prod). See also `mobile/other/secrets/android/android_secrets.md`.

### Secrets — Firebase service accounts (three projects)

Each flavor has its own Firebase/GCP project. Create a dedicated service account per project with **Firebase App Distribution Admin**, download the JSON key, paste the full JSON into the matching secret:

| Secret                           | Contents                                  |
| -------------------------------- | ----------------------------------------- |
| `FIREBASE_SERVICE_ACCOUNT_DEV`   | JSON key for the **dev** Firebase project |
| `FIREBASE_SERVICE_ACCOUNT_STAGE` | Same for **stage**                        |
| `FIREBASE_SERVICE_ACCOUNT_PROD`  | Same for **prod**                         |

### Variables — Firebase app ids and tester groups

Not credentials — use **Variables**, not Secrets. Group aliases can be the same string in each project (e.g. all `testers`) or different.

| Variable                       | Contents                                                               |
| ------------------------------ | ---------------------------------------------------------------------- |
| `FIREBASE_APP_ID_DEV`          | Android app id in the dev project (`com.kakabaev.mk_template_app.dev`) |
| `FIREBASE_APP_ID_STAGE`        | Android app id in the stage project                                    |
| `FIREBASE_APP_ID_PROD`         | Android app id in the prod project                                     |
| `FIREBASE_TESTER_GROUPS_DEV`   | Comma-separated group aliases in the **dev** project (e.g. `testers`)  |
| `FIREBASE_TESTER_GROUPS_STAGE` | Same for stage                                                         |
| `FIREBASE_TESTER_GROUPS_PROD`  | Same for prod                                                          |

App ids look like `1:1234567890:android:abcdef` (project number differs per Firebase project).

Per project: Firebase project → register one Android app → FAD tester group → service account → put app id / groups in Variables and the SA JSON in Secrets.

## Release notes (“What’s new”)

Priority:

1. Manual `notes` input (dispatch only)
2. Non-empty [`mobile/builds/release_notes/<build_name>.txt`](../mobile/builds/release_notes/) (e.g. `1.2.0.txt`)
3. GitHub Release body for that tag, if a Release exists (a `v*` tag alone is not a Release)
4. Else `git log` since previous `v*` tag (or last 20 commits)

CI always appends a provenance footer:

`1.2.0 (47) · abc1234 · https://github.com/<org>/<repo>/actions/runs/<run_id>`

## Provenance (which commit was build 47?)

`run_number` is only a counter. The snapshot id is the git SHA for that Actions run.

1. Open **Actions → Distribute Android → run #47** (same number as FAD / `versionCode`)
2. Or read FAD notes footer / artifact `build-info.json` (`git_sha`, `run_url`)

Artifact name shape: `android-<flavor>-b<run_number>-<sha7>`.

## Manual run / same-version prod rebuild

```bash
gh workflow run "Distribute Android" \
  -f flavor=prod \
  -f build_name=1.2.0 \
  -f notes='Crash fix for login'
```

Or **Re-run jobs** on a previous run (new `run_number`, same commit if you do not change the ref). Do not delete or move an existing `v1.2.0` tag.

## Download binaries

Workflow run → **Artifacts**, or Firebase App Distribution install link for testers.

## Troubleshooting

- **Missing keystore secrets** — add `ANDROID_KEYSTORE_*` / `ANDROID_KEYSTORE_PROPERTIES_*` for the flavors you build. Gradle only requires the keystore for **release** tasks of that flavor (e.g. `assembleStageRelease` → `stage`). Debug and profile use the SDK debug keystore.
- **Firebase upload fails** — check `FIREBASE_SERVICE_ACCOUNT_*` (Secrets) and `FIREBASE_APP_ID_*` / `FIREBASE_TESTER_GROUPS_*` (Variables) for that flavor’s project.
- **CI cannot find Flutter 3.x** — confirm `mobile/app/.fvmrc` matches a published Flutter release.
- **`mk_kit` clone fails on CI** — repo is private or URL wrong; add `GH_PAT` or make the dependency reachable (same as the [PR workflow](./github-pr.md)).
