---
name: blit-pr
description: Review or deliver a Blit PR through verified merge and scoped cleanup.
---

# Deliver one task

Check Git state, scope, diff and PR template. Review only means no writes.
Use local `gh` only for GitHub. Never bypass rules or publish.

Set `BLIT_TASK_BRANCH` to the exact `dev/<task>` for each task Git process.
Before checkout or fetch run `python scripts/git_policy.py check-hooks`.
Review stale managed hooks before authorized reinstall. Preserve custom hooks.
Start at verified main. Use English `type: summary` subjects.

Follow `blit-verify`. Stage only scoped files. With authorization commit and
push without force. Check `gh pr list --head <branch> --state all` for the
exact head and base. Reuse a matching open PR. If none exists use `gh pr create --draft`
with known checks, review scope and omissions. Exclude private data.
Edits can restart CI. Keep live status in Actions.

Match Blit CI to the PR head. Suppress refresh output locally from
`gh run watch <id> --compact --exit-status --interval 30`. Keep errors and exit
code. Return changes, failures and a final summary via
`gh run view <id> --json databaseId,attempt,headSha,status,conclusion,url`.
Repair in-scope failures. Refresh checks after cancellation or revision changes.
After uncertain writes check `gh auth status` and read back remote state
before retrying. Never repeat a confirmed write.

Mark ready when scope is clear. Before authorized merge recheck base, head,
all files, `gh pr checks --required`, reviews and threads via `gh api`.
Stop on drift, missing checks or unresolved concerns. Use
`gh pr merge --squash --match-head-commit <sha>` with the verified head.

Check the merged tree, `git fetch --prune origin`, fast-forward clean main,
rebuild and verify. GitHub removes eligible remote heads. Use the original PR head.

- `python scripts/git_policy.py list --branch <branch> --head <sha>`
- `python scripts/git_policy.py cleanup --branch <branch> --head <sha>`

Read back refs. Report retained work.
