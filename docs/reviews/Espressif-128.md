# Issue 000 · Espressif in Blit Picks 2026

## Reading order

The editor approved these pages for the default editorial proof on 19 December
2026. The [122-page predecessor](https://github.com/retroSoC/blit/tree/a566e7165ae16d1389c21d94f35687d12aad63d6)
remains available. The magazine is still an undated prototype. Release
packaging remains disabled for Issue 000.

| Pages | What to inspect |
| --- | --- |
| 96–97 | The six objects on the opening page retain their common scale. The guide links to all ten board stories. |
| 98–105 | SpacemiT and XuanTie retain their four-page allocations. |
| 106–107 | Find the P4 and companion C6 on the evaluation board. Read the example frame path and check the RGB565 memory budget. |
| 108–109 | Compare the S31 module with its shield to the S31 package on the handheld board. Follow the radio choices from a sensor. |
| 110–121 | The first nine board stories move forward four pages. Their selector links point to 124. |
| 122–123 | Identify the ESP-Mosaico board revision and follow the BMI270 decision rules. |
| 124–125 | Both selection pages link to all ten entries, including the motion project. |
| 126–128 | Check the editorial identity, source revision, license notes and closing links. |

## Evidence and reuse

The [P4 board guide](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32p4/esp32-p4x-function-ev-board/user_guide.html)
identifies the companion wireless module. The [S31 guide](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s31/esp32-s31-function-coreboard-1/user_guide.html)
identifies the WROOM-3. Blit drew both simplified paths and the motion
prompts. The six Espressif PNGs and their crops retain the
[documentation license](https://github.com/espressif/esp-dev-kits/blob/558e2c3691bb8740c2ad486629e4beeaf096efc5/README.md#open-source-licensing).
The [asset register](../../issues/000/credits.json) pins the originals,
dimensions, uses and terms. Only the editorial vectors and site QR code
are stored alongside the manuscript. Every use links to the applicable
source and license.

The [V1.0 guide](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s31/esp-mosaico/user_guide_v1.0.html)
and [revision history](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s31/esp-mosaico/user_guide.html#hardware-revision-details)
distinguish the programmable orange LED from the charge lamp. V1.2 removes
the programmable LED. The board guide and BSP identify the touch controller
differently, so the story describes the I²C interface only.

The [gesture example](https://github.com/esp-mosaico/esp-mosaico-bsp/blob/aafebfd503b1701584b6e42fae396e9ff551f697/examples/imu_gesture/main/main.c)
checks shake, flip and tilt in that order. Ten synthetic host cases passed
against the pure classification function. The timing, LED and motor behavior
come from the source. No ESP-IDF target build or device measurement is claimed.

## Proof checks

- The strict public build and verification produced 128 pages without
  warnings. The issue has 63 facing spreads, 14 contents entries, 37
  bookmarks and 27 recommendation marks. The public review package has
  194 managed files.
- The first 125 pages matched the approved layout in both independent
  120 ppi PDF rasters and the page previews. Differences on 126–128 are
  confined to the public proof identity and source revision.
- A clean offline cache restored 99 pinned downloads and 14 derived views.
  The six new sources were also fetched directly. The website codes on
  101, 105 and 109 resolved to the printed publishers in both the PDF and
  PNG previews.
- The commercial excerpt spans 98–109. The annual guide spans 96–125 with
  15 bookmarks. Both keep the Apache notice and the annual image credits.
- The public control and replacement exercises have 128 pages. The 130-page
  rehearsal moves the motion project to 124–125 and the selector to 126–127.
  The replacement and expansion checks tracked 25 and 35 paragraphs.
