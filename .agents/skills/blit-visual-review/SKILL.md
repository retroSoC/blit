---
name: blit-visual-review
description: Compare Blit layouts and PDF links with the local review report, or arrange human review when Poppler is unavailable.
---

# Review rendered pages

If Poppler is unavailable, withhold equivalence. Explicitly refer the PDF,
spreads and fine labels to a human reviewer. Name the missing checks.
Typst previews and structural verification alone cannot close this review.

## Collect evidence once

Check Git state, revision pair and relevant diff together. For read-only
comparison go straight to the command below. Consult section 5 of
`docs/PRODUCTION.md` and the relevant design rules for specific questions.
Avoid directory dumps, broad document searches and repeated tool discovery.
Keep Python package paths intact. For independent review use a separate
read-only source snapshot, isolated output and no write credentials.

`python scripts/compare.py 000 --base origin/main --review --offline --json`

Use the intended issue and base. The offline flag restores historical inputs
from the local pinned cache. If inputs are missing, follow blit-build.
Wait for completion without polling partial files. Preserve the exit code.

- **0 or 4** completes the comparison. Use this receipt once. Exit 0 means
  equivalent, 4 means inspect the reported differences. Do not repeat a
  completed render to recover paths or recheck unchanged inputs.
- **1** means failure. Poppler can take over two minutes. For a stall or
  timeout record the error and retry under lighter load with `--jobs 1`.
  Keep all checks and time limits. Withhold equivalence and refer incomplete
  reviews to a human. Never use partial files as evidence.

## Inspect the result

Check base, head, tested SHA and dirty state. Paths for images are relative
to the report directory. Use the summary, opening `review.json` for omitted
details. Keep the full `report.json` on disk for hash verification.

- For **template changes**, open every numbered overview, including covers and
  single leaves. Inspect dense diagrams, code and fine labels at reading
  size using the original candidate PNGs. Cover at least four representative
  technical spreads when available, plus all affected pages.
- For **links**, run the comparison even on identical-looking pages. Check
  `pixels_equal` separately from the before/after PDF annotations. Trace the
  exact destinations and inspect the affected pages and spreads at full size.
- For any change, inspect both sides, relevant neighbors, difference images
  and detail crops. Use the facing layout for reading and the reported
  physical pairs for comparison. Batch related images without skipping pages.

Report appearance and structure separately, actual visual coverage, limitations,
revision tuple, digest, verdict and CI run/attempt if available. Refer unresolved
changes or missing evidence to a human. Never self-approve, grant access,
merge or publish comparison artifacts.
