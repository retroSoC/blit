# Issue 000 · inaugural special cover proof

Local editorial proof against [08358a2](https://github.com/retroSoC/blit/commit/08358a2d6f430dfb347d7352a45ab777732b684a).
The cover announces the editorial direction for Issue 000. The issue status,
publication date, interior prototype identity and release gate remain unchanged.

## Artwork and credit

The [ECOS layout](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.0)
is the only raster on the new cover. Typst places it at its native aspect
ratio twice. The circular detail magnifies the same lower-right corner by
2.05×. The four labels follow the editor's identification. Their positions
were inspected at 300 PPI. Confirm the functions against the physical
design records before publication. The project contains the rendered layout
image only.

The [robot](../../issues/000/assets/cover/robot-outline.svg) is an editable
line study after the [ECOS photograph](https://github.com/retroSoC/blit-assets/releases/download/issue-000-assets-v1.0.0/ecos-robot-794578ef2f2e7d15.png).
The original photograph and watermark are unchanged. Its reference URL
and digest remain in the [credits](../../issues/000/credits.json).
The new linework is subject to ECOS rights. The original board, robot
photograph and pixel illustration remain available for historical builds.
They are no longer active downloads.

## Inspection

- Compared the front and back covers with the approved 72-page edition.
  The source mark uses the same 352 × 114 geometry. Both PDFs place it
  at 91.8261 × 29.7391 mm. Only the front instance changes color.
- Checked the one-line header and headline, full die, four arrow tips,
  lens, robot and rights notes. The headline and deck open page 6, the
  R1 teaser opens page 10, and the robot and its caption open page 66.
- Strict public and local source builds each produced 72 pages with zero
  warnings. Both produced the same first-page PNG. The public proof uses
  49 cached downloads and no private inputs.
- Normalized comparison with the baseline reported only pages 1 and 72
  changed. Pages 2–71 and all 35 facing pairs matched. The public staging
  check retained the 110-file allowlist. No review extras enter that set.
- All 81 tests passed with `python -B -m unittest discover -s tests`.
  The cover regression checks the three internal destinations, both source
  credits and exclusion of the retired cover photographs.
- `python scripts/compare.py 000 --base 08358a2 --json` returned 4 for
  the intended cover and colophon changes. No global change was reported.

The [previous cover review](ECOS-cover.md) documents the earlier design.
The editor approved the cover on 18 December 2026 for integration into main.
The magazine remains an unreleased prototype.
