# Contributing to Blit

Blit welcomes clear explanations, reproducible projects, original photographs,
technical diagrams, editorial improvements, and publishing-tool improvements.

## Workflow

Use the local GitHub CLI (`gh`) for all GitHub operations in Blit and
blit-assets. Use `gh pr`, `gh run`, `gh release` and `gh api` as appropriate.
Do not use the GitHub plugin or connector. If access fails, run
`gh auth status` and check the selected repository and account.
Keep using Git for version control and the project downloader for anonymous
asset verification. The same approval rules apply to every write.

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

## Editing an existing issue

Use the metadata for the title, article start and source list. Keep the prose
in one article and the executable example in its own source file. Choose the
display break in the article. Use the [working components](docs/DESIGN.md#reuse-the-working-page-treatments)
for repeated treatments and keep artwork-specific framing beside the art.

Before proposing a replacement spread, try the [editing rehearsal](docs/PRODUCTION.md#editorial-rehearsal).
Review the map, both enlargements, neighboring spreads, final lines, printed
page references and link targets. If a longer article shifts the lab, allocate
whole spreads and update the planned starts together. Change `expected_pages` only with an approved change of scope. Keep
trial material in the isolated exercise. Follow the [editorial review stages](docs/PRODUCTION.md#editorial-records)
and preserve the original evidence for new technical claims.

In the PR, distinguish the strict public proof from local experiments. Record
the comparison base, actual visual coverage, unresolved observations and
whether the examples ran. Use [the review guide](docs/READER-REVIEW.md) for
human feedback. Keep reviewer identities and local trials out of the PR.

A template-only change and a navigation-only change can each be considered
for a [controlled trial](docs/CONTROLLED-MERGE.md) when authorized. Do not
split a change just to qualify it. Use ordinary reviewed delivery when the
required grant, independent identity or evidence is missing.

## Contributing a story

Send an English draft and a small example that readers can try. Tell us what
you expected, what you saw and how to reproduce it. Cite the sources and
permissions for each picture. Link to the photographs instead of committing
them to Git.

For a contributor profile, confirm your preferred public name, role and
organization in the submission PR. State whether Blit may preserve and
reproduce your GitHub avatar as it appeared at submission. The editor
records the agreed snapshot, PR, account ID, date and checksum separately.
If the original is unavailable, agree on a replacement with the contributor.
Keep consent correspondence private. No automatic profile collection runs.

## Editorial quality

- Write for a curious student or individual maker; explain prerequisites.
- Distinguish facts, estimates, demonstrations, and measured results.
- Attach reliable sources for factual claims and show how experiments were run.
- Keep technical instructions and code consistent. Report untested steps.
- Keep original executable examples separately reusable under MIT.

## Files and generated output

Read the [first-party asset guide](docs/ASSETS.md) before adding graphics.
Use versioned blit-assets attachments for cleared first-party photographs
and large binary exports. Keep unpublished masters in private storage.
Commit your manuscript, original diagrams and attribution records. Keep
photographs outside Git. For web photos and all other publicly available
third-party assets, follow the [asset rules](LICENSING.md#4-third-party-assets).

- Credit the original source with a visible link beside each use, including
  cover images, contents thumbnails and repeated details.
- Record the source, download URL, license, modifications, uses and SHA-256
  in the issue credits. Fetch the files separately with the
  [download script](docs/PRODUCTION.md#public-third-party-assets).
  Never stage the files or their derivatives, even in a temporary commit.

Keep generated PDF and PNG proofs under `build/` and distribute them through
review artifacts or approved releases.

Run `python scripts/check_asset_policy.py --staged` before committing and
`python scripts/check_asset_policy.py --base origin/main` before pushing. The
[asset policy](docs/ASSETS.md#git-checks) covers intermediate commits and
reviewed size exceptions.

Never commit credentials, private authorization messages, or reference
publication files without redistribution rights. Inspect `git diff --cached`
before committing. Ignore rules cannot remove a tracked file from history.
