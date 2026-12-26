# ECOS Studio and ECOS Factory · Blit Issue 000

The 197-page editorial proof adds two six-page tours by Blit Editorial Team
after the [ECC feature](ECC-185.md). Project Spotlight now runs from page 42
to 109. The publication date remains unset.

## ECOS Studio · 54–59

The [workbench tour](../../issues/000/articles/studio.typ) follows a GCD
project from the Project Hub through the flow graph, reports and Chip Viewer.
The [guide](https://github.com/openecos-projects/ecos-studio/blob/b45ffb5ee8789fa80635acc45c3e9a64a473ea01/ecos/docs/user-guide.md)
and [capture notes](https://github.com/openecos-projects/ecos-studio/blob/b45ffb5ee8789fa80635acc45c3e9a64a473ea01/ecos/docs/asset/README.md)
identify the different generations of the interface.

- The redesigned workspace has yet to run. The route checklist detail and
  timing screens show an earlier example. Its estimate of 408 MHz and its
  slack values belong to that example. Page 52 reports the separate Blit run.
- Page 59 shows three full frames from a separate ECOS demonstration at
  02:01, 02:07 and 02:11. The credit opens the [Layout Replay guide](https://github.com/openecos-projects/ecos-studio/blob/b45ffb5ee8789fa80635acc45c3e9a64a473ea01/ecos/docs/user-guide.md#L861-L888).
  The recording itself stays private.

## ECOS Factory · 60–65

The [Factory tour](../../issues/000/articles/factory.typ) opens with a wafer,
one repeated exposure field and a single user block on a shared chip.
The three original SVGs are conceptual drawings by Blit Editorial Team.
Pad positions and block sizes are illustrative.

- Use the [schedule snapshot](../../issues/000/factory.json) dated 26 December 2026.
  The [public demo](https://factory.openecos.com/) pairs Frame with ECOS55-2704.
  The [schedule](https://factory.openecos.com/shuttles) listed MPW alone for
  that run on the capture date. Check availability again before submission.
- The file comparison follows the public [template descriptions](https://factory.openecos.com/templates).
  The sample order and manufacturing timeline illustrate the interface.
  Blit placed no order and made no delivery forecast.
- The [first-round report](https://openecos.com/en/news/20260922_1st_55nm_tapeout_results/)
  shows the T1 package and a separate YSYX-8-C2 board driving a display.
  The C2 report also identifies UART1 and I²C issues. The [Shenzhen account](https://openecos.com/en/news/20261209_szoss_2026/)
  counts 44 designs across the 2512 run.

## Assets and review

The [immutable batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.10)
contains 21 PNGs credited to ECOS Team and their [manifest](https://github.com/retroSoC/blit-assets/releases/download/issue-000-assets-v1.0.10/manifest.json).
Its manifest SHA-256 is
`99468579195c29f90a37ab9655de50acb43cdd153be1bee532d102ef169ae55b`.
ECOS retains its rights. The batch covers nine Studio screenshots, three
replay frames, seven Factory interface details and two first-round views.
All 21 approved pixel arrays are intact. Ten Studio exports omit an
unspecified PNG pixel aspect field. The full 3781 × 1791 T1 PNG is 12.4 MiB.
Keeping it lossless preserves the small layout details and package text.
It stays outside Git and below the 64 MiB publication limit.

A fresh anonymous fetch verified the 21 additions. A separate offline recovery
verified all 161 download pins. With matching version labels, toolchain and
timestamp, the 120 ppi comparison against the approved proof found no changed
pixels across 197 pages. All 54 bookmarks and 222 internal links matched.
The 21 image targets now point to the batch. The visible credits retain
their original source or companion guide.

Use the [reader exports](../PRODUCTION.md#project-spotlight) to check both
articles and their enlarged references. Follow 53 to 54, 59 to 60, the
return to 59 and the handoff from 65 to 66. In the 68-page reader the six
stories begin on leaves 1, 13, 19, 25, 27 and 63. The facing reader has
100 sheets, including two individual covers and the standalone map on 116.
These checks cover editorial production. Formal technical review and
publication approval remain open.