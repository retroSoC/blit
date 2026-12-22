---
name: blit-pr
description: Prepare, review or deliver a focused Blit branch and pull request. Apply for Git status, branch handoff, authorized PR creation, merge verification and safe cleanup.
---

# Deliver a focused change

Inspect the worktree, index, branch, remote and current authorization. Keep
unrelated edits intact. Start a short dev/ branch from the verified main tip.
For a review-only request return the findings without mutating Git or GitHub.

Use English `type: summary` commit subjects, PR titles and squash messages.
Choose `feat`, `fix`, `chore` or another type listed in CONTRIBUTING.md.

Use the verification workflow. Review the explicit diff, exclusions and
current base. Stage only scoped files. On authorization commit, push without
force, check for an existing PR and create a draft using the repository
template. Include the actual checks, review scope and material limitations.
Publish no private paths or proof assets. Use the local GitHub CLI (`gh`)
for every GitHub read and write. Do not use the GitHub plugin or connector.
Check the exact head with `gh pr list` before `gh pr create --draft`.
If a call fails, check `gh auth status` and re-read the remote state with
`gh` before retrying. Use `gh pr checks`, `gh run view` and `gh api` to
verify CI and review threads.

Before any authorized merge re-read the PR head, base, full file list, required
jobs and reviews. Stop on changes, unresolved concerns or missing checks.
Use `gh pr merge --squash --match-head-commit <sha>` with the verified
head. Never bypass rules. Verify the resulting
tree, fast-forward a clean main and rebuild. GitHub deletes eligible merged
heads. Run `git fetch --prune origin` and `python scripts/git_policy.py cleanup`
to remove verified local dev branches. Report retained heads with new commits
or active worktrees. Do not force-delete unverified refs or publish a release.
