# Issue 000 independent profiles review

## Owner approval · 16 December 2026

The project owner approved the 36-page Issue 000 proof and authorized
the merge of [PR #24](https://github.com/retroSoC/blit/pull/24). This closes
M3.6 and establishes the editorial and layout baseline. The prototype has
no publication date or release authorization.

| Evidence | Identifier |
| --- | --- |
| Reviewed source | [830bedfaa8e4f708e0199799ad7f1be7798e4729](https://github.com/retroSoC/blit/commit/830bedfaa8e4f708e0199799ad7f1be7798e4729) |
| Reviewed public PDF SHA-256 | `3e06a968c2da5f9f10d72aa5ee1514f144a5113274311e969517fcecd3b97cfd` |
| Squash merge | [56b1913](https://github.com/retroSoC/blit/commit/56b191383da34ba003d97bd134cfdde50d6efb55) |
| Checks | [PR](https://github.com/retroSoC/blit/actions/runs/49755584893) and [main](https://github.com/retroSoC/blit/actions/runs/49759662322) |

The reviewed source and merge have the same Git tree. After the merge,
all 36 pages and the inspected PDF structure matched with the revision
and clock normalized. Ordinary builds print their own revision on page 36.
The hash above identifies the original proof, including its pre-review
wording on pages 3 and 36. The [32-page acceptance](Sections-32.md) remains
a separate historical record.

## Reading the changes

- Compare against [f2844c8](https://github.com/retroSoC/blit/tree/f2844c83b951e374a01deaff90743cbfd9dfd880).
  The normalized comparison reported intentional changes on 1, 2, 3, 6,
  29 and 32–36. Pages 1 and 2 update the issue count and closing reference.
  Pages 1, 3, 6 and 29 add linked credits. The other 26 pages before
  the inserts matched in both pixels and inspected PDF structure.
- Examined the cover, 2–3, 6–7, 28–29, 30–31, both new spreads and the
  back cover. On 32 the first crop lost most of the carrier photo. Giving
  the image its full intrinsic ratio before clipping fixed the window.
  A taller band displaced the right-hand resource strip. The final 86 mm
  band preserves the socket and leaves room for the aligned links.
  On 34 a shorter addition example restores space above the final rule.
- Keep eight contents entries. The extra hero link targets the same
  Cover Story. The colophon on 36 still directs readers to the lab on 25.
  The two inserts stay outside the index in both the public issue and
  the disposable extended proof.

## What the photographs show

The [issue record](../../issues/000/issue.json) contains the product
sources, access dates and article assignments. The [credit records](../../issues/000/credits.json)
pin the actual downloads and link back to creators and licenses.

| Page | Evidence and limits |
| --- | --- |
| 32 | [SpacemiT docs-ros](https://github.com/spacemit-com/docs-ros/tree/f222dee17f0154b6685854364441e0581be14b17) shows the K3-CoM260 carrier. The PDF embeds the repository license and copyright notice. The crop shows the socket. |
| 33 | [Derrick Coetzee's NERSC aisle](https://commons.wikimedia.org/wiki/File:Front_of_server_racks_at_NERSC.jpg) dates from 2011. It illustrates the setting. No V100 deployment is claimed. The [software announcement](https://spacemit.com/news/2c9c8082a1770faf01a17ccdbbce0000) covers a developer preview. |
| 34 | [Victor Grigas's Wikimedia server photograph](https://commons.wikimedia.org/wiki/File:Wikimedia_Foundation_Servers_2015-88.jpg) shows cabling. The C950 is identified as design IP. |
| 35 | [Popolon's TH1520 detail](https://commons.wikimedia.org/wiki/File:THead_TH1520.jpeg) illustrates [C910-based silicon](https://en.wiki.sipeed.com/hardware/en/lichee/th1520/lm4a.html). The three linked product descriptions supply the decode and register widths. The marks represent capacity. No performance ratio is implied. |

All four photos are direct downloads. Cropping happens in Typst. No image
from the reference publication, generated product scene or standalone vendor
logo was used. Technical specifications are vendor descriptions. Blit did
not benchmark the products, check inventory or establish an endorsement.

## Reproduction checks

- Ran the [production sequence](../PRODUCTION.md) with Typst 0.15.1, Python
  3.13.5 and nine bundled fonts. Both strict public and local cover builds
  produced 36 pages without warnings. Only the public edition is eligible
  for the 56-file review package.
- A staged Git archive started with no photographs, cache or private inputs.
  The fetch step verified nine photos and the license. A second run reused
  all ten. The public package contained one PDF, 36 single pages, 17 spreads,
  one overview and one sanitized report. Pages 1–35 matched the working
  proof. The colophon carries different revision text outside Git.
- Decoded both QR codes with ZXing-C++ 2.3.0 from 120 PPI Typst pages and
  200 PPI Poppler PDF renders. The destinations matched the linked HTTPS
  home pages. Checked the attached license byte for byte.
- Ran the 60-test suite, actionlint and the A* and Verilog checks. The local
  simulator ran under WSL. The divider cases used HALF values 1, 4 and 7.
- Ran the normal 11-case stress set. The control, square and landscape cases
  had no flags. Excess text, the long headline, portrait, extra page and long
  caption displaced starts. The overlong code raised a line-width warning.
  These are intentional fault cases.
- The separate rehearsal produced 36, 36 and 38 pages without flags. It
  checked 25 replacement and 35 expanded paragraphs. Inspected the new
  feature detail, added 10–11 spread, shifted profiles at 34–37 and the
  closing reference on 38 pointing to 27. Keep these local.

The PR links the tested revision to the short-lived public artifact.
Keep the reviewed source and PDF hash as the durable reference.
