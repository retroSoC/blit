# Issue 000 · Local review, 2026-12-15

This is a prototype review on Windows, using the uncommitted working tree on
`dev/issue-000`. No commit existed at review time. The input digests in each
local build report identify this snapshot. The review predates the first
source push. It records a local proof and confers no release approval.

## Reproduction

Python 3.13.5, Typst 0.15.1 (9dfd3a08), pypdf 6.21.4 and Pillow 12.3.0.
The recorded clock source was the prototype epoch, 2026-12-15 00:00 UTC.
The publication date remains unset.

```sh
python scripts/build.py 000 --draft
python scripts/build.py 000 --private-cover --draft
python scripts/build.py 000
python scripts/build.py 000 --private-cover
```

The single-page language and type specimen and three-page cover/lab sample
were reviewed as drafts. Both final strict builds produced eight 168 × 252 mm
pages with no compiler warnings. Six font faces are embedded. The PDF and
PNG inputs matched within each build. The default proof used zero private
dependencies. The restricted proof used four.

| Edition | PDF bytes | SHA-256 of this local PDF |
| --- | ---: | --- |
| Default | 240405 | `baadfe1ebd389234c5e1d629b28785b65c2d346d4bd60cc08121c837b8cebb9d` |
| Private review only | 15131445 | `7ac10664350c94e7dc5d4bcd63c93de7d3cdd54da442e18fe88d0a34d9654522` |

Two runs matched for both PDFs, 16 page PNGs, six spreads and two overviews.
Reports retain run-specific staging paths. This comparison covers the same
machine, inputs and toolchain. A different Git state can change both the
colophon and the timestamp. No cross-platform byte comparison was run.

## Reading and source checks

- Independently rendered the PDFs with Poppler at 120 PPI. Inspected pages
  1–8, both covers and colophons, and spreads 2–3, 4–5 and 6–7. Pages 2–7
  matched pixel for pixel between editions in both rendering paths.
- Verified the pairs against their full-size page halves. Rechecked the page 4
  enlargement and compared the two layer crossings at 220 PPI. Inspected
  LED polarity, resistor, ground, counter states and sampled waveforms at
  240 PPI and the complete Verilog listing at 200 PPI.
- Moved the LED away from the headline, fitted the complete listing without
  wrapped statements and kept the last timing-table row with its heading.
  No visible clipping, accidental blank pages, collisions or duplicated
  pages remained. Extracted character boxes stayed within the page trim.
- Checked title locations, text endings, full RTL against the source ignoring
  whitespace, the five contents destinations (4, 3, 4, 6, 8) and the ten
  URI annotations against eight distinct targets. The six technical links
  are recorded in [issue.json](issue.json). Page 1 retains mock cover lines.
- Verified the display names, font versions, redistribution notices and file
  hashes. Original cover PNG creators and public rights remain unconfirmed.
  The supplied PNGs stay outside the distributable source and default build.

## Technical checks and limits

Icarus Verilog 13.0 and vvp ran under WSL Ubuntu. The [lab commands](../../examples/blink/README.md)
passed for HALF values 1, 4 and 7, including synchronous reset and restart.
The results gave periods of 2, 8 and 14 clocks. The default CSV matched the
figure input byte for byte. The first ten sampled states are shown on page 7.

A disposable copy without private inputs built eight pages. It rejected the
private build, a version mismatch, missing and corrupted fonts, a modified
license, missing artwork, a missing article, invalid Typst, an unavailable
font family and a private dependency in the default edition. A one-page
source failed strict mode and passed draft mode with the expected warning.
Stale previews were removed. The restored copy built eight pages again.
The explicit SOURCE_DATE_EPOCH override was also checked.

The EDA tool guide is based on upstream documentation. No RTL-to-GDS flow,
physical verification, fabrication, FPGA deployment, electrical measurement,
CI or human publication approval was performed. The layout and circuit
drawings are teaching examples.
