# Pull requests → main

Human runbook for GitHub branch protection and day-to-day PR flow.

Index of all GitHub docs: [GitHub workflows](./github-workflow.md).

This repo prefers **pull requests only** into `main`. On plans that support it, direct pushes are blocked by branch protection/rulesets and every PR should pass the **PR** GitHub Actions workflow (`packages/core` + `packages/image_processor` + `app` analyze/test) before merge. On **GitHub Free + private repo**, that enforcement is usually unavailable — see [Protect `main`](#3-protect-main-if-your-plan-allows-it).

## One-time setup

### 1. Push the workflow to GitHub

From a feature branch (not `main` once protection is on):

```bash
git checkout -b ci/pr-gate
git add .github/workflows/pr.yml docs/github-pr.md docs/github-workflow.md
git commit -m "$(cat <<'EOF'
Add PR CI gate for app and packages/core.

EOF
)"
git push -u origin HEAD
```

Open a PR into `main`, merge it (or push once to `main` **before** enabling protection if this is the first workflow commit).

### 2. Install GitHub CLI (optional but useful)

```bash
brew install gh
gh auth login
```

### 3. Protect `main` (if your plan allows it)

**Private repos on GitHub Free** generally do **not** get repository rulesets (or classic protected-branch enforcement). Without Team/Enterprise you usually **cannot** make GitHub reject direct pushes to `main` or block merges when CI is red. Workflows still *run*; they just are not a hard merge gate.

If the repo is **public**, or you later move to **Team**, use either:

- **Rulesets**: Settings → Rules → New branch ruleset (see below), or  
- **Classic branch protection**: Settings → Branches → Add branch protection rule for `main`

#### Ruleset settings (Team / public, when available)

1. Open **https://github.com/mkakabaev/mk_template_app/settings/rules**
2. **New ruleset** → **New branch ruleset**
3. Name: `Protect main`
4. **Enforcement status**: Active
5. **Target branches**: Include by pattern → `main`
6. Under **Rules**, enable:
   - **Restrict deletions**
   - **Block force pushes**
   - **Require a pull request before merging**
     - Required approvals: **0** (solo: you merge your own PR after CI is green; GitHub does not allow approving your own review as the required approval)
     - Optionally enable **Dismiss stale pull request approvals when new commits are pushed** later if you add reviewers
   - **Require status checks to pass**
     - Enable **Require branches to be up to date before merging** (optional but nice)
     - Add checks (names must match the job `name:` in `.github/workflows/pr.yml`):
       - `format`
       - `packages/core`
       - `packages/image_processor`
       - `app`
     - If the checks do not appear in the dropdown yet, merge a PR that runs the workflow once, then edit the ruleset and add them
7. **Do not** add yourself to “Bypass list” unless you intentionally want an escape hatch
8. Save

#### Classic branch protection (same idea, older UI)

Settings → Branches → rule for `main`: require a pull request; require status checks `format`, `packages/core`, `packages/image_processor`, and `app`; disallow force pushes.

#### `gh` ruleset create (only if the API accepts it on your plan)

```bash
gh api repos/mkakabaev/mk_template_app/rulesets \
  --method POST \
  --input - <<'EOF'
{
  "name": "Protect main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["refs/heads/main"],
      "exclude": []
    }
  },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews": true,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict": true,
        "do_not_enforce_on_create": false,
        "required_status_checks": [
          { "context": "format" },
          { "context": "packages/core" },
          { "context": "packages/image_processor" },
          { "context": "app" }
        ]
      }
    }
  ]
}
EOF
```

**Without enforcement:** treat PRs + `./scripts/pr_checks.sh` + green Actions checks as a **discipline**, not a server-side lock. You can still push to `main` by mistake.

### 4. Default PR merge style (optional)

**Settings → General → Pull Requests**: prefer **Squash and merge** for a linear `main` history. Disable merge commits if you want that strictly.

## Day-to-day workflow

```bash
# Always start from up-to-date main
git checkout main
git pull origin main

# Feature branch — never commit on main
git checkout -b feat/short-description

# ... edit, then locally before push:
./scripts/pr_checks.sh

git add -A
git commit -m "Describe why, not only what."
git push -u origin HEAD

# Open PR targeting main
gh pr create --fill
# or open the compare URL Git prints

# Wait for checks (packages/core + packages/image_processor + app) to go green, then merge
gh pr merge --squash --delete-branch

git checkout main
git pull origin main
```

### What is blocked

| Action | Result |
|---|---|
| `git push origin main` | Rejected by ruleset |
| Merge PR while CI is red | Blocked |
| Force-push / delete `main` | Blocked |
| Work only on branches + PR | Allowed |

### Self-merge (solo)

With **0 required approvals**, “self-approve” means: open PR → CI green → **Merge**. You do not need a second account. If you later set approvals to 1, you would need either a teammate or a bypass list entry for yourself (weaker protection).

## Local checks (same as CI)

```bash
./scripts/pr_checks.sh
```

Runs `zsh mobile/scripts/format.zsh --check`, then `dart analyze` / `dart test` in `mobile/packages/core` and `mobile/packages/image_processor` (initializes the stb submodule for FFI), plus `flutter analyze` / `flutter test` in `mobile/app` (via FVM).

Sign In **golden** tests live in `mobile/packages/features/auth` (PR job `packages/features` / matrix `auth`). Committed PNGs are generated on **Linux** to match CI. On macOS the golden tests still pump the UI but skip the pixel compare unless you pass `--update-goldens`.

To refresh goldens after a deliberate UI change:

```bash
./mobile/scripts/linux_goldens.sh update packages/features/auth
```

To verify committed Linux PNGs from macOS (Docker):

```bash
./mobile/scripts/linux_goldens.sh verify packages/features/auth
```

Requires Docker. After `update`, commit the PNG(s) under the package’s `goldens/` dirs with the test/UI change.

### Local `mk_kit` override

The mobile tree is a [pub workspace](https://dart.dev/tools/pub/workspaces) (`mobile/pubspec.yaml`). Workspace members declare `mk_kit: any`; the **root** pins the git source once via `dependency_overrides`.

For local path development, copy `mobile/pubspec_overrides.yaml.example` to a **gitignored** `mobile/pubspec_overrides.yaml` (paths relative to `mobile/`):

```yaml
dependency_overrides:
  analyzer: 13.3.0
  mk_kit:
    path: ../../mk_kit
  mk_kit_storage:
    path: ../../mk_kit/storage
```

Do not put path overrides in committed pubspecs — CI has no sibling `mk_kit` checkout.

`./scripts/pr_checks.sh` parks the overrides file while resolving so `mobile/pubspec.lock` stays on the git dependency. After that, run `cd mobile && fvm dart pub get` if you need the path override active again in the IDE.

If `mk_kit` is a **private** GitHub repo, add a PAT with `contents:read` as secret `GH_PAT` and enable the commented `git config` lines in `.github/workflows/pr.yml`. Public `mk_kit` needs nothing extra.

## CI details

Workflow: [`.github/workflows/pr.yml`](../.github/workflows/pr.yml)

- Triggers on every PR into `main`
- Flutter version comes from `mobile/.fvmrc` (keep that file accurate)
- Job names `format`, `packages/core`, `packages/image_processor`, and `app` are the status-check names used by the ruleset
- Job `format` runs `dart pub get` in `mobile/`, then `zsh mobile/scripts/format.zsh --check` (hand-written Dart under `mobile/`; pub get so `package:analysis_options` formatter width resolves). Add `format` to the ruleset status checks if you enforce them.
- Job `generated` runs `dart run build_runner build --workspace --delete-conflicting-outputs` from `mobile/packages/local_store` and fails if `mobile/app`, `mobile/packages`, or a stray `mobile/lib` changes. That directory is required: Hive CE writes its registrar and schema next to the process working directory, while `--workspace` still regenerates every workspace member. Add `generated` to the ruleset status checks alongside the other job names.
- `packages/image_processor` checks out git submodules (stb) and runs host build hooks during `dart test`

## Troubleshooting

- **Status checks missing in ruleset UI** — run the workflow once on a PR, then re-add the checks.
- **CI cannot find Flutter 3.x** — confirm `mobile/.fvmrc` matches a published Flutter release; Actions uses `subosito/flutter-action` with that file.
- **`mk_kit` clone fails on CI** — repo is private or URL wrong; add `GH_PAT` or make the dependency reachable.
- **Golden test failed on CI** — UI changed, or PNG was regenerated on macOS. Run `./mobile/scripts/linux_goldens.sh update packages/features/auth` (Docker/Linux), confirm with `verify`, and commit the PNG under that package.
- **Need an emergency fix on main** — temporarily add yourself to the ruleset bypass list, push, then remove bypass. Prefer a hot-fix PR when possible.

## Current repo note

You already have local commits on `main` that are not on `origin`. **Before** enabling the ruleset, either:

1. Push this last batch to `main` (one final direct push), then turn protection on, or  
2. Move the work to a branch now: `git branch feat/wip`, reset `main` to `origin/main`, push the branch, open a PR.
