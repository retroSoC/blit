# ECOS Factory and the IP Library · Blit Issue 000

The 201-page editorial proof extends the [197-page edition](Studio-Factory-197.md)
at revision `93bfd8c`. The [Factory article](../../issues/000/articles/factory.typ)
by Blit Editorial Team runs from 60 to 69. It keeps one contents entry and
one bookmark. The issue remains a prototype with no publication date.

## Follow the tour

On 60, read the four stills from the [Factory animation](https://factory.openecos.com/)
from wafer to exposure field, shared die and slot. Follow the schedule on 61
or jump directly to the [IP Library](https://factory.openecos.com/ip) on 62.
The catalog on 26 December 2026 listed 26 entries. Inspect the UART source,
PLL package, PHY record and memory configuration separately. An entry's
delivery method, license and reported silicon status answer different questions.

Pages 64–65 compare two 1,024 × 32 configurations. Both previews use TT,
1.20 V and 25 °C. The [data record](../../issues/000/factory.json) preserves
the instance names and settings.

| Online preview | Column mux | Area | Read access | Files listed |
| --- | ---: | ---: | ---: | ---: |
| [SRAM](https://factory.openecos.com/ip/sram) with whole-word writes | 4 | 26,288 µm² | 1.606 ns | 14 |
| [ROM](https://factory.openecos.com/ip/rom) with one bank | 8 | 8,294 µm² | 1.12 ns | 15 |

These estimates apply only to these two examples. Blit generated no macro
packages and measured no silicon. Replacing the local ROM contents affects
simulation. The fabricated image requires a matching layout.

Compare the [official templates](https://factory.openecos.com/templates) on
66, then check the handoff and demo order on 67–68. The test photographs
on 69 come from the [first-run report](https://openecos.com/en/news/20260922_1st_55nm_tapeout_results/).
Use the link to ICsprout on 70. In the 72-page Project Spotlight reader,
the six stories begin on leaves 1, 13, 19, 29, 31 and 67.

## Artwork and checks

The [new batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.11)
contains four animation frames, nine interface views and two raster exports
of ECOS template artwork. The [manifest](https://github.com/retroSoC/blit-assets/releases/download/issue-000-assets-v1.0.11/manifest.json)
has SHA-256 `e37d2c045ba1a3d31fe6a75c813575811ef5814deadc77f631b7a9c6edfe1a29`.
Eight earlier exports retain their [original pins](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.10).
All 23 carry ECOS Team credits. Rights remain with their owners.

Anonymous retrieval verified the manifest and all 15 additions. With a
common timestamp, revision label and toolchain, Poppler found identical
pixels on every page of the approved proof at 120 ppi. Text and internal
destinations matched. Only the 15 image links changed to the new release.
Visible credits still open the corresponding ECOS sources.

Follow the [reader checks](../PRODUCTION.md#project-spotlight) to inspect
the five spreads and enlarged plates. The standalone route map is on 120.
Review of a proof and approval to publish the magazine remain separate.
