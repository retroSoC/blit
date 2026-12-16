# Blit visual direction · Issue 000

## Reference and trim

The private Make Volume 99 reference has 144 PDF pages measuring 477 × 675 pt.
A 36-page thumbnail sample informed the pacing. Closer views covered physical
pages 1, 4–5, 44–47, 100–101 and 108–109. Common text columns begin near 45
and 244.5 pt. Body copy is often 9 pt on a 12 pt baseline. The opener pairs
a large picture with a two-column continuation. Tutorials keep diagrams and
short captions beside the relevant instruction.

Blit keeps roughly that column measure and adopts **168 × 252 mm** to match
the proportions of the supplied purple mock-up. The measurements describe
the reference PDF and the chosen screen layout, with no claim about print trim.

## Cover

Use the lower-left purple concept. The top 16% carries a white geometric
wordmark and robot roundel. Its chamfered i dot echoes the orientation mark
on a package. A dark strip names the real prototype and flags the mock copy.
Two tight title lines lead into a nearly square full-layout picture occupying
63% of the width. A narrow reading list, plus sign and two smaller images
complete the cover. Keep the chip boundary visible. Fit supplied imagery
without erasing watermarks. Only decorative and detail views on pages 2 and 4
intentionally crop the original vector map.

| Color | Use |
| --- | --- |
| `#4D3688` | Masthead ground, feature page, step numbers |
| `#E0C9E7` | Cover ground, insets |
| `#241C32` / `#20192B` | Text, code panels and issue strip |
| `#FFE367` | Highlights on dark fields and practical advice |
| `#FFFAF0` / `#48E0D0` | Tutorial paper and second signal trace |

## Interior

- Use 16 mm side margins, an 18 mm top and bottom allowance and a 136 mm
  content width. Two 66 mm columns share a 4 mm gutter. The tutorial listing
  expands to 87 mm so every line remains intact.
- Barlow Regular at 9.5 pt yields approximately 12.8 pt between baselines.
  Use 10 pt on the dark feature page, 12–13 pt bold decks, 32–58 pt display
  titles and 8.3 pt captions. Select Barlow Semi Condensed with the Barlow
  family and 87.5% stretch in Typst. Use weights 700 and 900 for hierarchy.
- Set unligated code in IBM Plex Mono at 8.6 pt.
  Place captions immediately below diagrams. Figure numbers identify feature
  diagrams, letters identify lab figures and numbered squares sequence steps.
- A colored square starts the running section line. A fine rule separates
  the bottom folio, with the number on the outside. Physical page 1 stands
  alone. Pair 2–3, 4–5 and 6–7. Read each page from top to bottom, left to
  right within each band. Keep text and signals clear of the center seam.
- Preserve technical conditions. Recompose pictures, allocate space or propose
  editorial changes when copy grows. Never clip body copy to force a page count.

## Reuse the working page treatments

Keep article text in its issue file and the actual program in the example.
The assembly layer reads the editorial plan. The theme owns the trim, frame,
gutter, palette, fonts, type sizes, section line and outside folios.

| Recurring element | Shared behavior | Editorial control |
| --- | --- | --- |
| Headline | Two display lines with light and dark treatments | Choose the word break, size and optical gap on the page. |
| Caption | A numbered or lettered marker and 8.3 pt text | Keep the caption adjacent to the drawing. Preserve the dark opener's inline credit. |
| Sidebar | An unbroken tinted panel with a label | Choose the fill, inset and gap for the actual column. |
| Step | Number tile and instruction | Keep the divider step and its listing together. |
| Code | Unligated inline text and unbroken source or shell panels | Import the original code. Check line widths before changing the panel. |
| Page reference | Minimum two digits in folios and contents, ordinary numbers in prose | Plan the article start and reference a page relative to it. |

The cover's optical sizing, feature detail windows and diagram geometry stay
local. A new picture needs a new crop decision. In the [editing rehearsal](PRODUCTION.md#editorial-rehearsal)
the full 16:9 drawing spans the frame. Page 5 enlarges two windows from the
same vector. Explicitly scale both dimensions in a clipped window so the
frame cannot shrink the source image. Keep cropping away from body text.
