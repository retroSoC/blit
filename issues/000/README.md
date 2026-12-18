# Blit Prototype 0

The default [72-page proof](../../docs/reviews/2026-12-18-retrosoc.md)
retains the eight departments and adds one indexed Product Spotlight.
The initial [ECOS cover](../../docs/reviews/ECOS-cover.md) first appeared in the
[36-page edition](../../docs/reviews/Profiles-36.md).
Issue 000 is a prototype with no publication date.
The eight-page [accepted precursor](https://github.com/retroSoC/blit/tree/180f1f70b9a505c653d3572abc79a6ba4e44baa8)
and its [review](REVIEW.md) remain historical evidence. The earlier 32-page edition
has a separate [acceptance record](../../docs/reviews/Sections-32.md).

## Editing map

Build from the repository root following the [setup guide](../../README.md).
[issue.json](issue.json) supplies titles, subjects, order, allocations, author
and primary links. [main.typ](main.typ) assembles those files. [layout.typ](layout.typ)
connects the metadata to the [section templates](../../docs/SECTIONS.md).
Keep a single manuscript per entry.

| Pages | Manuscript | Editorial focus |
| --- | --- | --- |
| 01 | [Cover](articles/cover.typ) | Annotated ECOS layout, robot line art and three linked stories |
| 02–03 | [Contents](articles/contents.typ) | Nine rows, a hero link and the editor's note |
| 04–05 | [In Brief](articles/briefs.typ) | Six dated records with original links |
| 06–09 | [Cover Story](articles/layout.typ) | Wafer, illustrative die, enlarged details and connections |
| 10–45 | [Product Spotlight](articles/retrosoc/main.typ) | Six R1 designs, TINY and MINI, applications, packaging and a first build |
| 46–49 | [Classroom](articles/classroom.typ) | A* route, frontier and reproducible exercise |
| 50–53 | [Tool Bench](articles/tools.typ) | Synthesis statistics, routing illustrations and viewer export |
| 54–57 | [Deep Dive](articles/deep-dive.typ) | A conceptual agent loop and controlled failures |
| 58–61 | [Workshop](articles/blink.typ) | Imported RTL, lab commands and simulated timing |
| 62–65 | [Hardware Tour](articles/hardware.typ) | An annotated original Raspberry Pi Pico |
| 66–67 | [Community Builds](articles/community.typ) | Three public robot projects |
| 68–69 | [SpacemiT](articles/spacemit.typ) | K3 at the edge and V100 in servers |
| 70–71 | [XuanTie](articles/xuantie.typ) | C950 CPU IP, decode width and vector registers |
| 72 | [Back cover](articles/back-cover.typ) | Contact route, provenance and terms |

The [lab notes](../../examples/blink/README.md) explain how to reproduce the
simulation and mutation. The [production guide](../../docs/PRODUCTION.md)
describes the local rehearsal. The [credits](credits.json) identify the
sources, changes, rights and locations of artwork and data.

## R1 figure sources

The [figure index](articles/retrosoc/spotlight.json) records the upstream
document versions, drawing functions, inputs and page uses. Each figure
maps to a `retrosoc-` asset in [credits.json](credits.json). The
[approved SVG release](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.1)
contains 38 unmodified exports by retroSoC / ECOS Team. They retain the
upstream license, notices and applicable third-party terms. After a
verified default build, run `python scripts/spotlight_review.py --json`
to extract the article and a full-size figure companion for inspection.

## Editions and reuse

First run `python scripts/fetch_assets.py 000` to populate the ignored
web and first-party caches. Run `python scripts/build.py 000` offline
after that. The insert profiles carry their own photo credits, sources
and QR links. The two website codes are small local PNGs derived from
the site URLs in the issue record. Original editorial
text and artwork use [CC BY 4.0](../../LICENSES/CC-BY-4.0.txt). The
[MIT license](../../LICENSE) covers the templates, tools and executable
examples. Photographs and fonts retain their individual terms.

The [ECOS release](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.0) supplies the
layout on pages 1 and 2. The [robot drawing](assets/cover/robot-outline.svg)
is a study after the original ECOS photo in the same release. The cover
credits and colophon preserve ECOS rights. The layout, photograph and
adapted drawing are excluded from Blit's CC BY 4.0 grant. The unmodified
photo, board and pixel greeting stay at their original release URLs.
Pages 7–8 still use the original teaching illustration.

For the optional local source proof, use the supplied layout PNG registered
in [credits.json](credits.json) at `references/private/000/ecos/ecos-die.png`.
The earlier input set stays separate. From the repository root, run

```sh
python scripts/build.py 000 --private-cover --out-dir build/000/private/ecos-source
python scripts/verify.py 000 --private-cover --out-dir build/000/private/ecos-source
```

Keep this source proof private. For general use, follow the public
download and build sequence above.
