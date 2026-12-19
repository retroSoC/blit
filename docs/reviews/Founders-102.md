# Issue 000 · ECOS Team founders spread

**19 December 2026.** The editor approved the 102-page proof and
authorized public distribution of the four ECOS Team layouts. The issue
remains an undated editorial proof. The previous [100-page edition](https://github.com/retroSoC/blit/tree/b7f7c7912637806e36dd22d8fd662af98587cfff)
is the comparison base.

## Sources and rights

[Asset batch v1.0.2](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.2)
contains the four original PNGs and the [manifest](https://github.com/retroSoC/blit-assets/releases/download/issue-000-assets-v1.0.2/manifest.json).
The manifest SHA-256 is `935ed930f17fca233eea0547a6a5a684c48364a65fa98f249fb7c3490c9a6ec8`.
The release is immutable. Each image retains the rights of its respective
owners. The [credits](../../issues/000/credits.json) pin each file and its
permitted use. The ECOS cover release and 38 R1 vectors are unchanged.

| Page | Figure | Original pixels |
| --- | --- | --- |
| 06 | ECOS2507 test shuttle | 1119 × 1118 |
| 07 | One Student One Chip | 1134 × 1134 |
| 07 | External collaboration | 1134 × 1134 |
| 07 | ECC tape-out | 1597 × 1591 |

[Biwei Xie's report of 11 November 2026](https://speakerdeck.com/takasumasakazu/ecos-ysyx-shenzhen-meetup-20261111-english-v1-dot-0)
documents the ECOS2507 design on slide 18 and the ECOS2512 shuttle on
slides 21–22. The team reports 44 designs on the latter. The test shuttle's
lack of a PLL does not resolve the separate cover annotations. No particular
R1 implementation is inferred from either image.

## Verification

- Matched all four approved PNGs against the supplied originals, the
  staged manifest, the uploaded attachment digests and anonymous downloads.
  The presentation, technical report and local proof are excluded from both
  Git history and release attachments.
- Rebuilt the default issue using 59 fetched files. The first 99 page
  previews matched the approved proof. Pages 100–102 removed local-only
  notices or updated the printed source. Checked the new credit links
  and the two-page excerpt against the complete issue with Poppler.
- Confirmed 12 index entries, 21 bookmarks and cover targets 10, 18 and 86.
  Reviewed the index, editorial, founders, neighboring articles and closing
  credits. The public package holds 155 files, including 102 individual
  previews and 50 facing pairs. The high-resolution spread and separate
  excerpt are local review outputs.
- Strict control and replacement builds retained 102 pages. The extended
  rehearsal produced 104 pages, with R1 on 20, the LED trace on 77 and the
  masthead on 102. All 35 replacement and extension paragraphs checked out.
- All 93 tests passed locally. The self-checking examples and the 998
  recovery exercise also passed. A new same-machine archive restored 59
  files offline into a clean source copy. The only changed page was 100,
  where a checkout without Git displays an unversioned source. Off-machine
  recovery remains on the [publication checklist](../../PLAN.md).

Run `python scripts/team_review.py --json` after strict build and
verification. See [production](../PRODUCTION.md#founders) for named runs
and the PR for hosted CI evidence.
