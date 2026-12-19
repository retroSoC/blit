# Issue 000 · ECOS Team and The Chip Wall

**19 December 2026.** The editor approved the 104-page proof and the
additional 17 layouts and official ECOS mark for public distribution.
The magazine remains an undated editorial proof. The [102-page baseline](https://github.com/retroSoC/blit/tree/60ebbca1d205a5884154e30e3eb3a22c6f206537)
and its [review](Founders-102.md) remain available.

## Artwork and attribution

The [immutable v1.0.3 batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.3)
contains 16 PNGs, one JPEG, the [official SVG](https://openecos.com/res/img/web/ecos/logo.svg)
and the [batch manifest](https://github.com/retroSoC/blit-assets/releases/download/issue-000-assets-v1.0.3/manifest.json).
The manifest SHA-256 is `08f30fbc07009f24fadfe1880cd03411514ae8bb15de0c2c4397d6b07f44e8c7`.
All 19 attachment digests matched the reviewed upload. The public manifest
and the 18 artwork downloads also matched through anonymous retrieval.

- The [original four plates](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.2)
  reappear in the gallery as S02, C03, E02 and E07. The team confirmed
  the ECOS2507 lead as E07 in the ECC collection.
- Page 8 shows nine student layouts. Page 9 groups four external
  collaborations and eight ECC tape-outs. Keep the 21 separate from
  the 44 designs on the ECOS2512 shuttle described on page 7.
- The JPEG stream and original logo are intact. E08 lost only the PNG
  Software text field. The decoded pixels of all 17 additions match
  their approved sources. All rights remain with their respective owners.
- The 19 mm logo uses the exact [ECOS site](https://openecos.com/en/news/)
  artwork. The renderer isolates its background circle by applying normal
  compositing at placement. Check the orange (#FF710D) against the dark
  page in the actual PDF. Only the reviewed SVG digest has an exception
  to the general figure grammar.

## Checks

The local strict build and verifier passed with 104 pages and no warnings.
The first 101 page previews and both 300 ppi founders spreads matched the
approved proof. The closing pages show the public credits and source
revision in place of the local notices. The cover still uses the original
die image. Its four technical callouts remain subject to separate review.

The contents have twelve entries and the PDF has 22 bookmarks. Cover
links lead to 12, 20 and 88. The four-page excerpt retains both bookmarks,
links in both directions and native image dimensions. The reference
to ECOS2507 is now in the body. See the [production guide](../PRODUCTION.md#founders)
for the review commands. The CI package contains 104 page images, 51
spreads, the PDF, an overview and the public build record.

All 96 tests passed locally. The example checker verified the pathfinding
and pixel exercises and all three counter settings. The 104-page control
and replacement and the 106-page expansion passed. The expansion moved
R1 to 22, the lab trace to 79 and the credits to 104. An empty cache was
restored offline from a separate same-machine archive of all 77 downloads.
Its strict proof differed only in the printed revision.

See the PR for hosted results. Publication, final technical approvals and
off-machine recovery remain [pending](../../PLAN.md).
