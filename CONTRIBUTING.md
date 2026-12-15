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
   Before authorized cleanup, confirm the PR was merged, the branch SHA is
   still the reviewed head, no dependent PR remains and no worktree uses it.
   Squash history alone cannot establish that the branch is disposable.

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
