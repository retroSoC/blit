# Section design review · 16 December 2026

## Status and approach

The project owner approved the complete 32-page Issue 000 proof on
16 December 2026. [PR #22](https://github.com/retroSoC/blit/pull/22)
merged as [febc593](https://github.com/retroSoC/blit/commit/febc5932f98b7f2cdb42a0b9b467c747fd529646) with the same source tree.
This closes M3.5 and establishes the editorial and layout baseline.

| Accepted input | Identifier |
| --- | --- |
| Reviewed revision | [ac919e998dafeaaa9110929d931031969b64dcdf](https://github.com/retroSoC/blit/commit/ac919e998dafeaaa9110929d931031969b64dcdf) |
| Public PDF SHA-256 | `541c4842ccdb0c14f9fe13ee63f28b984b8e8c9ac73daa34c6f92680da4a2daa` |
| Verification | [PR checks](https://github.com/retroSoC/blit/actions/runs/49734518242) |

The proof retains its pre-review wording on pages 3 and 32. This record
documents the subsequent decision. A fresh build prints its own source
revision on page 32. The normalized comparison after the merge matched
all pages and PDF structure.

The [historical sign-off](M3-closeout.md) applies to the
previous eight-page edition and its local experiment. The new edition
preserves the purple cover, the Blit mark, the core reading grid and
the source examples. It changes the contents, page plan and visual treatments.

We inspected a local reference contact sheet covering all 144 physical pages
of Make 99 and enlarged representative spreads. The spread index, full-photo
feature openings, lesson sequences, contrasting tools and materials panels,
numbered board keys and project gallery informed this edition. No reference
page, photograph, font or article was imported from that magazine.

## Physical inspection

| Pages | Observed and corrected |
| --- | --- |
| 01, 32 | Real teasers and issue ID, full map boundary, photo credits and a link to the source. Reframed the robot thumbnail to include the head. |
| 02–03 | Cover-story hero plus eight linked rows, four on each page. Checked actual targets and printed numbers. |
| 04–05 | Six dated dispatches with individual links. Replaced the repeated wafer photograph with an original explanatory illustration. |
| 06–07, 08–09 | Real wafer photographs beside a concept drawing. Examined both magnified areas and the M1, M2 and V1 labels. |
| 10–11, 12–13 | Four intermediate search states, result path and legible costs. Corrected the Python excerpt to start at the neighbor loop. |
| 14–15, 16–17 | Followed the input and output names, generic cell counts, modeled detour and actual two-crossing KLayout view. |
| 18–19, 20–21 | Checked the loop, three simulation failures and labeled prediction after the first error. No language model run is implied. |
| 22–23, 24–25 | Checked the active-high circuit, edge labels, sampling order, entire RTL listing, command line and final timing row. Made room for the listing and its step. |
| 26–27, 28–29 | Checked component markers and labels in the full photograph, repositioned markers and reframed the GP0/GP1 detail. |
| 30–31 | Checked the full-body photograph, two conceptual robot sketches, project links and attribution. |

Review included the 15 adjacent even/odd spreads and independent 200 PPI
Poppler details. The private proof was checked separately. Its cover images
remain local. The five published photo sources and terms are recorded in
[the credits](../../issues/000/credits.json) and linked from page 32.
The 32-page layout uses nine pinned font files. It needs no live web access,
font service, model service or installed EDA suite.

## Checks and limits

- The public and private strict builds returned 32 pages. Public staging
  rejects the private directory. The published-file allowlist comprises
  a PDF, 32 single pages, 15 spreads, an overview and a sanitized report.
- In a disposable copy the alternative feature kept all four pages.
  Adding two continuation pages changed the later starts to 12, 16, 20,
  24, 28 and 32. The closing page moved to 34 and refers to the trace on 27.
  The checker compared 25 and 35 substantial paragraphs respectively.
- In synthetic stress cases, added text, long headings, portrait art,
  long captions and inserted pages still need editorial page planning.
  The diagnostics identify displaced starts and unpaired spreads.
  A long unbroken RTL line triggers a width warning and blocks staging.
  A clean image aspect test does not guarantee a meaningful crop.
- The Python search gives 17 moves. The four-neighbor breadth-first check
  agrees, including 13 moves with the specified opening. The recorded
  expansion counts are specific to this map and tie order.
- WSL runs used Icarus 13.0 for the three lab parameters and intentional
  failures, and Yosys 0.58 for the intermediate cell report. The stored JSON
  matched a second run. The optional KLayout Python export used 0.30.4.post1.
  OpenROAD figures are conceptual. No physical implementation, electrical
  measurement, board programming or agent benchmark was performed.
- The historical Git archive rebuilt without private inputs. A comparison
  against that revision reports intentional page, font, text and image
  changes. The project owner reviewed the changes together.

See [production](../PRODUCTION.md) for commands and [the section guide](../SECTIONS.md)
for handoff. Review the actual CI revision, run and artifact when accepting
the proof. This record does not authorize release.
