# Issue 000 ECOS cover · 17 December 2026

The project owner approved the local 36-page cover proof, the four ECOS
images for separate public download and integration into the default build.
The approved review PDF had SHA-256
`b3f6ac690311ae3a36a84ae0ab242c4661488a6f35ce35896a68adcb94b9f5b9`.
The prior [36-page baseline](Profiles-36.md) and the teaching feature
remain available. Issue 000 is still a prototype. No magazine release
was authorized.

## Artwork and credits

[Issue 000 assets v1.0.0](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.0)
contains four PNGs and the public manifest. Its SHA-256 is
`ee7cdfacd6a0c726d592a6712f6188e959053a462100b772b3dab3c788a5fb68`.
The upload matched the approved originals. Both the draft and the
published attachment digests were checked. GitHub verified the immutable
release attestation against blit-assets commit `8c5c740`.

© ECOS. All rights reserved. Used with permission. The cover images are
excluded from Blit’s CC BY 4.0 terms. The captions on pages 1, 2 and 36
link to the source and rights notice. Typst fits the robot, complete layout,
tilted board and pixel greeting without editing the files or removing their
watermarks. The contents show a rotated crop. The feature on pages 6–9
continues to teach from the original conceptual map.

## Proof checks

- Compared against [bb76b64](https://github.com/retroSoC/blit/commit/bb76b649bfead906cb5996bdb401456b78bb3d60).
  Changes are confined to pages 1, 2 and 36. Page 1 keeps the masthead
  and story headline, sets the reading list in natural widths and links
  the strip to page 6. The source edition retains its local proof warning.
- Inspected the cover, contents spread, right column, captions, links
  and closing credits. At 180 PPI, independent Poppler renders of pages
  1 and 2 matched the approved proof pixel for pixel. In the 120 PPI
  Typst preview, the attribution link on page 2 caused a maximum channel
  difference of one in the credit line. Pages 3–35 were unchanged.
- The default build verified 14 downloads and used no local cover originals.
  All 77 tests passed. The 36-page control, 36-page edit and 38-page
  expansion reported no flags. Disposable fixtures validate their
  copied artwork against the original Issue 000 pins.
- Keep the approval PDF separate from new source proofs. The public
  version replaces the local warning with the ECOS license exclusion.
  The colophon prints the revision of each new build.
