# Blit Prototype 0 · 排版样刊

An English teaching prototype for students and individual makers. No release
date has been assigned. The mock “Issue 001” and ECOS team line on page 1 are
cover copy only. This issue contains no news, named interview or benchmark.

## Editing

Build from the repository root using [the setup instructions](../../README.md).
[issue.json](issue.json) supplies titles, order, start pages, article paths,
example paths and technical links. [main.typ](main.typ) assembles the articles.
[layout.typ](layout.typ) connects issue data to the shared styles.

| PDF | Article | What to edit |
| --- | --- | --- |
| 1 | [Inside the Chip](articles/cover.typ) | Cover lines, picture slots, optical sizing |
| 2 | [Contents](articles/contents.typ) | Editor's note and linked index |
| 3 | [Three Tools, One Chip](articles/tools.typ) | Resource guide and evidence |
| 4–5 | [How to Read a Chip Layout](articles/layout.typ) | Feature, map details, layer exercise |
| 6–7 | [Make an LED Blink in Verilog](articles/blink.typ) | Lab instructions, diagram and trace |
| 8 | [Join the Workbench](articles/community.typ) | Contributor invitation, colophon and credits |

The lab reads the [actual examples](../../examples/blink/README.md).
The chart uses [a captured simulation](assets/trace.csv). The diagram
and sample clock values describe a teaching circuit. They make no claim
about a particular device. [REVIEW.md](REVIEW.md) records the checks.

## Cover editions

`python scripts/build.py 000` uses the original robot, chip, board and pixel
illustrations in this directory. The page 4 map is deliberately conceptual
in both editions. The repeated cell detail is a zoom of the same vector.

`python scripts/build.py 000 --private-cover` expects the four original
review PNGs as `robot.png`, `die.png`, `board.png` and `pixels.png` in
`references/private/000/`. Checksums, attachment numbers and known provenance
are in [credits.json](credits.json). Those images are excluded from publication.
The source images retain their watermarks. A visible watermark alone does
not establish authorship. Keep both inputs and the entire private output local.

## Terms

Use [CC BY 4.0](../../LICENSES/CC-BY-4.0.txt) for original editorial text,
captions and original art. [MIT](../../LICENSE) covers the issue assembly,
shared layout functions, build tools and executable examples. Fonts and
third-party assets retain their own terms. See [LICENSING.md](../../LICENSING.md).
