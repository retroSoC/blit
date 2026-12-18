# Issue 000 · Commercial profiles

**18 December 2026** · Editorial approval for integration. Baseline
[6fd4435](https://github.com/retroSoC/blit/tree/6fd443514c68821c91510332d244d5eedcf1cf80)
retains the [approved 96-page proof](Inaugural-96.md). The editor approved
the 100-page proof identified below, including the expanded profiles, for
integration into main after CI passes. The decision covers the proof only.
The publication date remains unset and publication is expressly withheld.
See the [remaining checks](../../PLAN.md) before freezing the issue.

## Reading order and permission

| Pages | Product | Artwork and reading task |
| --- | --- | --- |
| 90–91 | K3 | Match the [package](https://www.spacemit.com/products) and K3-CoM260 kit to the [K3x series diagram](https://cdn-resource.spacemit.com/file/chip/K3/K3_brief_en.pdf#page=3). Trace the coherent bus between compute clusters. |
| 92–93 | V100 | Compare the [V100 rendering](https://www.spacemit.com/products) and 6 + 40 count key with [the cluster and DDR5 map](https://cdn-resource.spacemit.com/file/chip/V100/v100_brief_en.pdf#page=3). |
| 94–95 | C950 | Follow the [XuanTie banner and core diagram](https://www.xrvm.com/product/xuantie/C950) from private storage to shared resources. The package is promotional art for CPU IP. |
| 96–97 | C series | Keep the decode illustration, work through dependent sums and compare three core designs. The TH1520 example concerns C910 cores. |

The editor confirmed permission for scripted retrieval, public builds and
CI, proportional placement and distribution in an attributed PDF for the
six figures. See [the six individual records](../../issues/000/credits.json)
and the [production procedure](../PRODUCTION.md#commercial-profile-artwork).
This record does not grant standalone distribution, sponsorship rights or
a general content license. Preserve the [SpacemiT](https://www.spacemit.com/legal-notice)
and [XuanTie](https://www.xrvm.com/declaration) rights. All original
images and extracted figures stay out of Git.

The two WebP files each measure 960 × 1080 pixels. Their windows omit
unused black space above the package and preserve the reflection. The
K3x and V100 diagrams retain 2439 × 2237 and 1280 × 1171 pixels. The
C950 banner measures 3840 × 880 and the diagram 762 × 660. Use the
source links for small interface labels, especially on the K3x map.

## Reproduce

Run from the root with the [pinned toolchain](../../README.md#local-build).

```sh
python scripts/fetch_assets.py 000
python scripts/fetch_assets.py 000 --check
python scripts/fetch_assets.py 000 --offline
python scripts/build.py 000 --out-dir build/000/runs/commercial-profiles-100 --json
python scripts/verify.py 000 --out-dir build/000/runs/commercial-profiles-100 --json
python scripts/profile_review.py --out-dir build/000/runs/commercial-profiles-100 --json
python scripts/package_proof.py 000 --out-dir build/000/runs/commercial-profiles-100 --json
python scripts/compare.py 000 --base 6fd4435 --json
python scripts/layout_stress.py --rehearsal --json
```

The eight-page excerpt and verification record live in the selected
proof's `review/` directory. They are separate from the 152-file allowlist.

| Output | SHA-256 |
| --- | --- |
| Local working proof | `ab4a7028fdc4c8bcd17263e410e44a729051ac7691c0fcdb6b895733da70c99f` |
| Commercial profiles excerpt | `b9a917392fc7f6e61622c9ec9f9ef1be3e8bdc10040187ab5316ead6dec663bd` |
| Unversioned offline proof | `ff8ac55a025ce4776d2719fd5355c6b97ee43b727a03663fbc729e1e7bb7e991` |
| Normalized comparison report | `fa128595c426bdd3c4e5c1e3a127b70834f724fb886ce3adb58eebac493da968` |

## Observations

- Typst 0.15.1 produced 100 pages and 49 spreads with zero warnings.
  The package contained one PDF, 100 single-page PNGs, 49 spreads, one
  overview and one sanitized record. The original 96-page build was
  left intact. A new revision changes the source line on 98.
- The normalized comparison returned 4 for the intended expansion.
  Before page 90, only the count on 1, index on 3 and masthead reference
  on 5 changed. The original 11 index entries now end at 98. The full PDF
  retains 20 bookmarks. Profiles remain unlisted in the contents.
- Inspected pages 1, 3 and 5, both adjacent spreads, all four profile
  spreads and the back cover. Checked the captions, chip reflections,
  capsule contrast and diagram labels at higher magnification. The chip
  illustrations initially lost their top edges. Explicit image bounds now
  keep the full subjects. Rebalanced copy and source notes to keep every
  footer with its article.
- The eight badge text origins were identical at (110.06, 23.23) mm.
  Lime fill bounds agreed with the 46 × 8 mm body slot at (106, 18) mm
  to within 0.4 mm including stroke and pixel rounding. Both QR codes
  decoded in the single-page PNGs and independent PDF renders on 93
  and 97. The targets were the respective company homepages.
- All eight pages of the excerpt matched independent Poppler renders
  of the corresponding full pages. The chapter destinations moved to
  1 and 5. Text, links, image dimensions and the K3 carrier's original
  Apache notice survived extraction.
- The 100-page control, replacement and 102-page extension passed.
  On the extended run the profiles start at 92 and 96. The masthead
  moved to 100 and still points to the waveform on 75.
- A clean Windows source copy restored 55 public files offline and
  reused all 55 on a second pass. Only the source revision on 98 changed.
  A Linux run fetched the six official resources anonymously, restored
  the other 49 from cache and produced the same unversioned PDF digest.
  At a matched revision, native Linux and Windows PNGs differed on pages
  8, 9 and 13 by one channel level in one pixel each. All profile PNG
  pixels agreed.
- The first cross-platform probe exposed different Pillow compression
  backends for identical RGBA samples. Fixed PNG filtering and standard
  zlib made both diagram files identical across the two hosts. The
  second encoding preserved all 151 hashed publication outputs. Fault
  injection now restores the original bytes of the isolated copy so
  a concurrent source change cannot mix old data with new pins.
- The final local suite passed 89 tests in three groups (71, 7 and 11).
  The offline stale-preview exercise correctly rejected `page-003.png`.
  The local 998 recovery trial and the A*, framebuffer and Verilog
  checks also passed. See the pull request for hosted verification.
