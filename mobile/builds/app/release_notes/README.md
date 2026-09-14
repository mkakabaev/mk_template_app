# FAD release notes

Optional curated “What’s new” text for Firebase App Distribution.

- Filename = marketing version only: `1.2.0.txt` (not `1.2.0+47`)
- Used by [`.github/workflows/distribute-android.yml`](../../../../.github/workflows/distribute-android.yml) when:
  1. Manual `notes` input is empty, and
  2. This file exists and is **non-empty**
- Otherwise CI uses the GitHub Release body for that tag, if a Release exists (a tag alone is not enough), or `git log`

Always leave files empty or omit them if you want auto-generated notes.
