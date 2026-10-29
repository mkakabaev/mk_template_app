---
name: commit-and-pr
description: >-
  Commit current local changes and open a GitHub pull request with gh.
  Use when the user asks to commit and make/create a PR, ship changes,
  or commit-and-PR the current work in one go.
---

# Commit and PR

Invoking this skill is an explicit request to **commit** current changes and **open a PR**. Do both unless the user narrows the scope.

Use the `gh` CLI for all GitHub work. Never update git config. Never force-push to main/master. Never use `git` `-i` flags. Never skip hooks unless the user asks.

## 1. Inspect

Run in parallel:

```bash
git status
git diff && git diff --staged
git branch -vv
git log --oneline -10
git rev-parse --abbrev-ref HEAD
```

If there is nothing to commit and nothing unpushed that belongs in a new PR, stop and say so.

Warn and exclude secrets (`.env`, credentials, keys). Do not commit them.

## 2. Branch

If HEAD is `main`/`master` (or the repo default) and there are commits or changes to ship:

1. Create a descriptive branch from current HEAD.
2. Continue on that branch.

If already on a feature branch, keep it.

## 3. Commit

1. Stage relevant files (not secrets). Prefer explicit paths over blanket adds when the tree is mixed.
2. Draft a concise 1–2 sentence message focused on **why**, matching recent `git log` style.
3. Commit with a HEREDOC:

```bash
git commit -m "$(cat <<'EOF'
Message here.

EOF
)"
```

4. If a hook auto-modifies files and the commit succeeds, amend **only** when all amend safety conditions hold (see below). If the commit fails/is rejected by a hook, fix and create a **new** commit — never amend a failed commit.
5. `git status` after commit.

### Amend only when all are true

- User explicitly asked to amend, **or** a hook auto-modified files that must be included in the commit that just succeeded
- HEAD commit was created by you in this conversation
- Commit has **not** been pushed

Otherwise create a new commit.

## 4. Push and open PR

Run in parallel first if not already done for this step:

```bash
git status
git diff [base]...HEAD
git log [base]...HEAD --oneline
```

Use the repo default branch as `[base]` (usually `main`).

Then sequentially:

```bash
git push -u origin HEAD
gh pr create --title "PR title" --body "$(cat <<'EOF'
## Summary
- bullet

## Test plan
- [ ] checklist item

EOF
)"
```

- Title and summary must cover **all** commits on the branch, not only the latest.
- Push with `-u` when the branch has no upstream.
- Return the PR URL when done. Do not push unless this skill (or the user) requested it — here it is requested.

## 5. Report

Reply with the PR URL and a one-line note of what was committed/pushed. Keep it short.
