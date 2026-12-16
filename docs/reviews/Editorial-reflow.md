# Editorial reflow review · 2026-12-16

## What changed

The [starting revision](https://github.com/retroSoC/blit/commit/09bc93eef0079a2be36a0d08c84bcc09b54a23f7)
already produced an eight-page public proof. The earlier
[synthetic trials](M3-acceptance.md) exposed stale navigation, sparse
continuations and a detail window that could miss the drawing.

The shared grid and components preserve the original typography and artwork.
The normal build records its actual source revision on the back cover.
For the comparison only, both sides used the same revision label and clock.
The eight pages matched in Poppler pixels, extracted text, links, dimensions
and embedded font names. No footer region was masked.

## What we checked locally

- Inspected the public cover, all spreads (2–3, 4–5, 6–7) and the back cover.
  Checked the layer crossing, LED circuit, RTL and trace in 210 PPI PDF crops.
- Built the strict rehearsal twice in disposable copies. Both copies produced
  the same PDF and page PNG hashes on the review machine. This statement
  covers the measured inputs and toolchain only.
- Checked the ten-page overview, printed index, two feature spreads and
  closing reference. The five index links go to 4, 3, 4, 8 and 10.
  The lab begins on 8 and the back cover directs readers to 9.
- The first page 5 crops showed a strip of the SVG and a blank area. Setting
  both dimensions of the scaled source restored the two 500 × 420 windows.
  The left center shows overlap alone. The right includes the V1 cut.
  Inspected both windows in an independent 210 PPI PDF render.
- The rehearsal checks 25 long prose paragraphs on their assigned pages.
  The diagrams and group predictions are teaching material. No extraction,
  chip fabrication or electrical measurements were performed.
- Ran `python3 scripts/check_examples.py 000 --json` under WSL with Icarus
  Verilog 13.0. HALF values 1, 4 and 7 passed and the default chart input
  matched the simulated trace.
- Repeated the eleven control and stress cases. The deliberately long
  caption now moves the step heading, listing and annotations together.
  It still requires another page and an editorial decision on allocation.
  Other synthetic perturbations still expose poor breaks, wrong starts or
  oversized code. Successful execution alone cannot approve those drafts.

The [rehearsal procedure](../PRODUCTION.md#editorial-rehearsal) records the
input and output boundaries. The route diagram and story use CC BY 4.0.
They draw on the [KLayout layer list](https://www.klayout.de/doc/manual/layer_views.html),
[hierarchy controls](https://www.klayout.de/doc/manual/hier.html) and
[connectivity guide](https://www.klayout.de/doc/manual/lvs_connect.html).
The article links to these references through the issue source records.

## Outstanding evidence

This is an engineering inspection. Reader and editor sessions require separate
[observations](../READER-REVIEW.md). No independent GitHub approval, controller
grant, release approval or human response is implied by this record.
