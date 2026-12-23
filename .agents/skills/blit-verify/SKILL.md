---
name: blit-verify
description: Check an existing Blit PDF, its current source and asset records, links, previews, example output or pre-commit evidence. Use after changing the publishing pipeline.
---

# Verify a Blit build

Run `python scripts/verify.py 000 --json` with the selected build's
`--out-dir` and edition flags. If stale, rebuild from the intended source
first. Never promote a draft, relabel a private proof or waive a failed check.
If Poppler is unavailable, apply the `blit-visual-review` handoff. Give the
human reviewer the PDF location and the checks still needed.

Run `python -m unittest discover -s tests` for engineering changes.
If lab inputs changed, run `python scripts/check_examples.py 000` with
Icarus Verilog and vvp. Review any trace difference before replacing data.
Report missing tools and unrun checks explicitly.

For web photos and other public third-party assets, check the visible source
link on each page of use, including covers and thumbnails. Confirm that the
download script retrieves the files and that no commit in the change adds
the assets or copies to Git history.

Check first-party releases against their fixed tag, exact filename, creator
and digest. Run `python scripts/check_asset_policy.py --staged` before commit
and `python scripts/check_asset_policy.py --base origin/main` before push.
Verify recovery with `python scripts/asset_trial.py --json`. Claim a hosted
trial only after a successful public run against both approved 998 releases.

For layout changes inspect the actual PDF, affected pages, neighboring
even/odd spreads and small labels. Record evidence, failure locations and
questions for the editor. Machine checks do not grant editorial or release
approval. Keep public reports free of private images and local paths.
