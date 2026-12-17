# Blit Prototype 0

The [ECOS cover](../../docs/reviews/ECOS-cover.md) updates the
[36-page English proof](../../docs/reviews/Profiles-36.md).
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
| 01 | [Cover](articles/cover.typ) | Current headline, optical fit and actual teasers |
| 02–03 | [Contents](articles/contents.typ) | Eight rows, a hero link and the editor's note |
| 04–05 | [In Brief](articles/briefs.typ) | Six dated records with original links |
| 06–09 | [Cover Story](articles/layout.typ) | Wafer, illustrative die, enlarged details and connections |
| 10–13 | [Classroom](articles/classroom.typ) | A* route, frontier and reproducible exercise |
| 14–17 | [Tool Bench](articles/tools.typ) | Synthesis statistics, routing illustrations and viewer export |
| 18–21 | [Deep Dive](articles/deep-dive.typ) | A conceptual agent loop and controlled failures |
| 22–25 | [Workshop](articles/blink.typ) | Imported RTL, lab commands and simulated timing |
| 26–29 | [Hardware Tour](articles/hardware.typ) | An annotated original Raspberry Pi Pico |
| 30–31 | [Community Builds](articles/community.typ) | Three public robot projects |
| 32–33 | [SpacemiT](articles/spacemit.typ) | K3 at the edge and V100 in servers |
| 34–35 | [XuanTie](articles/xuantie.typ) | C950 CPU IP, decode width and vector registers |
| 36 | [Back cover](articles/back-cover.typ) | Contact route, provenance and terms |

The [lab notes](../../examples/blink/README.md) explain how to reproduce the
simulation and mutation. The [production guide](../../docs/PRODUCTION.md)
describes the local rehearsal. The [credits](credits.json) identify the
sources, changes, rights and locations of artwork and data.

## Editions and reuse

First run `python scripts/fetch_assets.py 000` to populate the ignored
`assets/<section>/web/` folders. Run `python scripts/build.py 000` offline
after that. The insert profiles carry their own photo credits, sources
and QR links. The two website codes are small local PNGs derived from
the site URLs in the issue record. Original editorial
text and artwork use [CC BY 4.0](../../LICENSES/CC-BY-4.0.txt). The
[MIT license](../../LICENSE) covers the templates, tools and executable
examples. Photographs and fonts retain their individual terms.

The [ECOS release](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.0) supplies the
four images on the default cover and the layout detail on page 2.
© ECOS. All rights reserved. Used with permission. These files are
excluded from the CC BY 4.0 license on original Blit content. Retain
the watermarks. Pages 7–8 still use the original teaching illustration.

For the optional local source proof, use the four supplied PNGs
registered in [credits.json](credits.json) under `references/private/000/ecos/`.
The earlier input set stays separate. From the repository root, run

```sh
python scripts/build.py 000 --private-cover --out-dir build/000/private/ecos-source
python scripts/verify.py 000 --private-cover --out-dir build/000/private/ecos-source
```

Keep this source proof private. For general use, follow the public
download and build sequence above.
