---
name: blit-build
description: Diagnose a Blit toolchain or build a public prototype, draft or local proof. Use for missing inputs, font errors, locked PDFs and isolated previews.
---

# Build a Blit proof

Read the issue ID from the task. Use the repository root and run
`python scripts/doctor.py --json` if the environment is new or a build failed.
Use the pinned Typst binary and Python requirements. A missing simulator does
not prevent a PDF build. If Poppler is missing, follow the human review
handoff in `blit-visual-review` even when the public build succeeds.

Run `python scripts/fetch_assets.py 000 --json` on first use or missing
web inputs. Keep web photos and all other public third-party editorial
assets in the ignored cache. Never stage originals or derived copies.
Confirm the download hashes and exclude the cache from the proof package.
If an input differs, preserve it and recheck the source and license.

Use `python scripts/fetch_assets.py 000 --check --json` to audit the cache
without writes. Use `--offline --cache <archive-root>` to restore pinned
files from an independent backup. Follow docs/ASSETS.md for first-party
releases. Keep first-party and upstream caches separate.

Run `python scripts/build.py 000 --json` for the prototype. Use
`--out-dir build/000/runs/<task>` for concurrent jobs. Read the result's
`output` and `warnings`. On exit 3 the requested folder still has the old
proof. Verify the alternative directory reported by the command.
Never modify expected page counts, font hashes or credit status to pass a check.

Use `--draft` only for intentionally incomplete work. It never qualifies as a
verified proof. Only use `--private-cover` for requested local review with
the matching ECOS layout PNG. Keep that output under the private root.
A missing local layout blocks that edition only. Do not upload them or the parent tree.

Return the edition, path, revision state, page count and any unresolved input.
Use the verification workflow for acceptance. See docs/PRODUCTION.md.
