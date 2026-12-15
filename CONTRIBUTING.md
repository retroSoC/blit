# Contributing to Blit

Blit welcomes clear explanations, reproducible projects, original photographs,
technical diagrams, editorial improvements, and publishing-tool improvements.

## Workflow

1. Check the working tree, index, worktrees and upstream. Start a short
   `dev/<task>` branch from verified main. Aim for a reviewable change in
   one or two working days. Split unrelated changes into separate PRs.
2. Keep one integrator responsible for the theme, issue entry point and
   delivery. For parallel tasks hand off the objective, exclusions, base SHA,
   allowed files, owner, output directory, authorization, checks and stop
   conditions. Give each writer a separate worktree and proof directory.
   Independent reviewers receive read-only inputs and no write credentials.
3. Run the relevant commands in [PRODUCTION](docs/PRODUCTION.md). Return a
   concise handoff with the resulting diff, report digest, reviewed pages,
   failures and remaining questions. Recheck the integrated tree.
4. With authorization, push a focused branch and open a draft PR. Use the
   template to report real evidence and exclusions. Include links to public
   proof artifacts where available. Mark ready when the review scope is clear.
5. Prefer squash merging with the verified head SHA. Check the resulting
   tree and status, fast-forward a clean local main and rerun verification.
   Fetch with pruning and check local cleanup as described below.

## Commit titles and branch cleanup

Use `type: short English summary` for commits, PR titles and squash subjects.
Use `feat` for a feature, `fix` for a correction and `chore` for upkeep.
Other allowed types are `docs`, `refactor`, `test`, `ci`, `build`, `perf`,
`style` and `revert`. A scope is optional, as in `fix(build): preserve a locked PDF`.
CI checks the PR title and new non-merge commit subjects. GitHub uses the PR
title for the squash by default. Preserve its prefix if editing the subject.

After reviewing the script, run `python scripts/git_policy.py install` once per
clone and again after hook changes. This installs a snapshot in the common
Git hooks directory, preserves unrelated hooks and enables pruning for origin.
GitHub automatically deletes eligible PR heads on merge. Keep main protected.

Switching to main or updating main or origin/main triggers local cleanup.
Only an unused `dev/*` branch tracking the matching origin branch qualifies.
The branch tip must match a merged PR in this repository, the remote head must
be gone, and the squash must be reachable from the synced main tip. Open PRs
using that branch also prevent cleanup. Incomplete evidence, a detached worktree
or a GitHub CLI error leaves the branch in place. The hook examines the 100
most recently updated merged PRs. For a retry after reconnecting, run
`git fetch --prune origin`, then `python scripts/git_policy.py list` to preview
or `python scripts/git_policy.py cleanup` to apply verified deletions.

Authors retain copyright and contribute under the applicable scope-specific
license in `LICENSING.md`. Identify third-party material and its terms.

## Editorial quality

- Write for a curious student or individual maker; explain prerequisites.
- Distinguish facts, estimates, demonstrations, and measured results.
- Attach reliable sources for factual claims and show how experiments were run.
- Keep technical instructions and code consistent. Report untested steps.
- Keep original executable examples separately reusable under MIT.

## Files and generated output

Commit source, licensed input assets, attribution records, and reproducibility
inputs. Keep generated PDF/PNG output under `build/` and distribute it through
review artifacts or Releases. Small curated README previews can be committed
deliberately outside `build/` when useful.

Never commit credentials, private authorization messages, or reference
publication files without redistribution rights. Git ignore rules do not
remove a file that has already been tracked; inspect staged changes before
committing.
