# Blit visual direction · Issue 000

## Reference and trim

The private Make Volume 99 reference has 144 PDF pages measuring 477 × 675 pt.
The initial 36-page sample was followed by a complete thumbnail review.
Enlarged spreads included 4–5, 10–13, 16–17, 26–29, 34–37, 44–47,
70–77, 98–101, 106–109, 120–123, 126–129 and 138–139. Common text columns begin near 45
and 244.5 pt. Body copy is often 9 pt on a 12 pt baseline. The opener pairs
a large picture with a two-column continuation. Tutorials keep diagrams and
short captions beside the relevant instruction.

Blit keeps roughly that column measure and adopts **168 × 252 mm** to match
the proportions of the supplied purple mock-up. The measurements describe
the reference PDF and the chosen screen layout, with no claim about print trim.

## Cover

The inaugural special uses a black field and the complete ECOS layout.
Keep **OPEN SILICON MONTHLY**, **INAUGURAL ISSUE · SPECIAL EDITION** and
the issue number on one baseline. Use 9.5–10 pt IBM Plex Mono on the
outside and 10.5 pt Barlow Semi Condensed Bold in lime between them.
Let the two gaps share the remaining width.

Center the 117 mm plate at 26.6 mm from the top. Keep its 1796 × 1788
aspect ratio and color. Scale the same image 2.05× in a 55 mm circular
window centered at (132, 131) mm. Retain the lower-right turn of the pad
ring and its black surround. The rim is 0.9 mm. Keep the four names as
searchable text and the arrows as editable Typst curves. Measure targets
from the upper left of the unmodified image.

| Label | X | Y | Visual target |
| --- | ---: | ---: | --- |
| PLL | 18% | 18% | Upper-left isolated rectangle |
| RAM MACROS | 60% | 20% | Repeated upper array |
| STANDARD CELLS | 43% | 52% | Left of center inside the orange region |
| PAD RING | 44% | 97% | Perimeter pads along the bottom |

These labels follow editorial identification. The supplied PNG alone
cannot establish physical connectivity or confirm macro functions.
Crop the same ECOS plate on pages 34–39. Keep the independent metal
lesson on page 40 and the sky130hd evidence on pages 245–250 distinct.

Set the one-line headline in 64 pt Barlow Semi Condensed Black. Reduce
the point size proportionally for longer rehearsal headlines. Link the
headline and deck to the Cover Story. Tint the original 352 × 114
wordmark on the front cover only, keeping its 91.83 × 29.74 mm canvas. Place
the 42.5 mm white ECOS robot drawing on the right. Link both robot and
caption to Community Builds. Keep the ECOS photograph link in the colophon.

Set the linked credit **© ECOS / First tapeout with ECOS open source EDA**
on one line in white IBM Plex Mono at 10.5 pt. Start at (6.2, 157.4) mm.
Use the cover record’s `layout_caption` and the original asset URL. The
wording is for editorial review. Keep the [evidence checklist](reviews/Issue-000-M5.md)
open until ECOS confirms the die, run and scope of the claim.

Leave the lower left black and free of links. The only copy in the bottom
row is the right-aligned page count from `issue.expected_pages`, with an
11.3 pt mono baseline at 244.8115 mm. The two article destinations come
from `teasers`. The R1 family is reached through the contents and outline.

| Color | Use |
| --- | --- |
| `#000000` / `#FFFFFF` | Cover ground, labels and robot linework |
| `#D9FC21` | Special edition line, lens rim and front wordmark |
| `#00E5E5` | Hand-drawn annotation arrows |
| `#FAF9F4` | Cover headline |
| `#4D3688` / `#E0C9E7` | Interior insets and selected R1 headings |
| `#241C32` / `#20192B` | Interior text and dark panels |
| `#FFE367` | Highlights on dark fields and practical advice |
| `#E9F6FC` / `#48E0D0` | Tutorial paper and second signal trace |

## Interior

- Use 16 mm side margins, an 18 mm top and bottom allowance and a 136 mm
  content width. Six divisions with 4 mm gutters combine into two 66 mm columns
  or three columns of about 42.7 mm. The Workshop listing on 263
  occupies a 94 mm panel with a separate column for the three code notes.
- Barlow Regular at 9.5 pt yields approximately 12.8 pt between baselines.
  Use 10 pt on the dark feature page, 12–13 pt bold decks, 32–64 pt display
  titles and 8.3 pt captions. Select Barlow Semi Condensed with the Barlow
  family and 87.5% stretch in Typst. Use weights 700 and 900 for hierarchy.
- Use unligated IBM Plex Mono, 8.6 pt for inline code and 9.65 pt for the divider listing.
  Keep captions next to their diagrams. Use linked figure numbers for feature
  diagrams, letters for lab figures and two-digit step numbers in Workshop.
- Use the [reading template](../templates/reading.typ) for regular stories
  and the [spread helpers](../templates/pilot.typ) for full-trim compositions.
  Set the section and short title together on the left. Start the right
  page with the story or image. Put Blit beside the outer folio and include
  the short title in the right footer. Preserve the opening pairs, city
  portraits, standalone leaves and the complete annual guide.
  Physical page 1 stands
  alone. Pair 2–235, display the map on 236 alone, then pair 237–316. The back cover is 317. Read each page from top to bottom, left to
  right within each band. Keep text and signals clear of the center seam.
- Give each side of a spread a complete reading task. Keep the caption and
  source on the same leaf as the image. Align adjacent captions when the
  pictures form a comparison. Repeat a photograph when the second use
  helps locate a detail or check a claim.
- Link sources through the relevant words, figure numbers and visible credits.
  Combine repeated links only when they serve the same purpose. Compare
  destination sets on each leaf and keep technical qualifications close
  to the figure or result they describe.
- Preserve technical conditions. Recompose pictures, allocate space or propose
  editorial changes when copy grows. Never clip body copy to force a page count.

## Opening pairs

Each [regular department](SECTIONS.md) gets a full-page poster and an art
page. Leave the running header to the article. Share the small wordmark,
outer folios and linked article entry. Give the poster its own reading
direction and type treatment. Use the facing page for the source artwork
and a 30–50 word note. Check any repeated photograph against its credited
license and the effective resolution at print size. Keep labels clear of
the artwork and the binding. See the [design record](reviews/Section-Openers-148.md).

## Section identities

Use [the section guide](SECTIONS.md) for editable examples and page budgets.
The header and footer mark the publication. Give every department its own
title, rhythm and hierarchy even when the section label is covered.

| Department | Display and color | Structure |
| --- | --- | --- |
| In Brief | Compressed Barlow, red rules | Two illustrated leads and six shorter reports across two spreads |
| Cover Story | Anton, black, lime and cyan | Pair the full layout with a crop. Locate each detail on the same small die map |
| Classroom | Kodchasan Bold, teal and orange | Follow the street plan with a course map, then compare four search states with the route back |
| Tool Bench | Bungee, charcoal and yellow | Use station numbers and filenames to align the two physical views. Keep the router count with its limits |
| Deep Dive | Anton, navy, cyan and coral | Align the first mismatch down one column. Give the verdict, replay and limits their own space |
| Workshop | Kalam Bold, lake blue | Highlight the condition and its corresponding waveform edges in yellow. Carry that marker into the failed run |
| Hardware Tour | Bungee with green on navy and white | Repeat A–C on the full board and its three details. Separate visible labels from connection checks |
| Community Builds | Bungee, dark green and mint | Match the six bytes to a pixel row and show the relative frame durations beside the software demonstration |

## Reuse the working page treatments

Keep article text in its issue file and the actual program in the example.
The assembly layer reads the editorial plan. The theme owns the trim, frame,
gutter, palette, fonts, type sizes, section line and outside folios.

| Recurring element | Shared behavior | Editorial control |
| --- | --- | --- |
| Headline | Two display lines with light and dark treatments | Choose the word break, size and optical gap on the page. |
| Caption | A numbered or lettered marker and 8.3 pt text | Keep the caption adjacent to the drawing. Preserve the dark opener's inline credit. |
| Sidebar | An unbroken tinted panel with a label | Choose the fill, inset and gap for the actual column. |
| Step | Number and instruction | Keep the divider step and its listing together. |
| Code | Unligated inline text and unbroken source or shell panels | Import the original code. Check line widths before changing the panel. |
| Page reference | Minimum two digits in folios and contents, ordinary numbers in prose | Plan the article start and reference a page relative to it. |

The cover's optical sizing, feature detail windows and diagram geometry stay
local. A new picture needs a new crop decision. In the [editing rehearsal](PRODUCTION.md#editorial-rehearsal)
the full 16:9 drawing spans the frame. Page 35 enlarges two windows from the
same vector. Explicitly scale both dimensions in a clipped window so the
frame cannot shrink the source image. Keep cropping away from body text.

## Team and contributors

On page 6 use the warm paper ground, black Anton headline and lime section
rules. Center each rounded square, name, role and affiliation in one column.
Use three 30 mm portraits above two rows of five 19.5 mm portraits. Use the
pinned portrait for Yuchi Miao and centered YM and HL monograms for
the other two editors. Match these across the opening pages. Never omit the sample
notice while fictional profiles appear. On page 7 use white and lime on
deep purple with three numbered steps and linked contribution resources.

### Signed article openings

Use [the byline component](../templates/sections/author.typ) on the first
body page of each signed story except the series preview. On page 232, center
the complete portrait at 142 mm with 13 mm cream margins and its top at the trim.
Align the image edges with the section label and the end of the byline.
Keep both 40 pt title lines and the 17.7 pt subtitle below the artwork. The article profile
appears on 233. A fine rule introduces the 136 mm strip.
Use the section colors, a rounded portrait on the left, an uppercase name,
the full role and institution and a short article-specific introduction.
Set the first appearance at 24–27 mm high and later appearances at 18–21 mm.
Leave the running footer clear. R1 carries figure links and credits in the
captions. Keep the PDK plates at 107.5 mm high and the ECOS board at 136 mm
wide. Use the adjacent page for supporting explanations when needed.

## Founders

The first spread pairs the 19 mm [ECOS mark](https://openecos.com/en/news/)
with the Anton headline. Preserve the 116 mm lead and three 39 mm examples
on pages 8–9. Link the report from ECOS2507 in the text. Composite the
mark normally over graphite to keep its orange (#FF710D) in PDF viewers.
The original vector file stays intact.

On 10–11, fit the layouts in rows with 2 mm gutters. Trim only the white
export margins on S02 and S04–S08 using the Chip Wall's pixel insets.
Keep pad rings, E08's internal grid and routing, and the uncropped page 9
lead intact. Set cyan locators outside the artwork. The
printed order follows the available space. Collection order determines
the S, C and E numbers. Connect the four leads to their wall pages, and
link E07 back to page 8. Avoid inferring process nodes from color.

### The milestone notebook

After the graphite gallery, switch to warm paper and an orange pen for
12–25. Page 12 uses five alternating runs with 2, 2, 3, 3 and 3 linked dates.
Leave enough space between every photo source and its neighboring dates.
Keep the first two rows in 2025 and the final three in 2026.

On each story page keep the date, progress mark, headline, deck and
handwritten line clear of the photographs. Use full frames for certificates
and diagrams. Retain the source names on the Shenzhen images. Use the
two vector sketches for the video reports and keep their captions visible.
Keep the last event explicitly labeled as a preview.
Separate the hardware checks on 22 from the exhibition on 23. Keep the
UART1 and I²C findings beside the display test and the event date in the report.

## Project Spotlight

Keep the Project Spotlight heading on page 2. Pair the original orange ECOS
mark with a single **ECOS Official Projects** link to the poster. The six
story titles still link directly to their stories. Give the fourteen external projects one text link each on page 3.

On 42, set the orange ECOS name and the warm white title on graphite.
Show the T1 layout and package together, preserving the original proportions,
attribution and links. Use the facing warm white page for six project nodes.
Label each relationship with an action. Each entire node opens its story.
Place the return link in the header of each opening page in its own accent.
Keep it clear of the byline, existing links and right-hand issue mark.

Pages 44–49 use graphite, orange and mint for the GCD circuit. The warm
paper pages 50–55 trace the result back through ECC. Keep both bylines
collective. Link each engineering plot to its PNG and its visible caption
to the batch. Use the identical window for both layer views on 55.
On 56–61, use cobalt rules on white for the Studio tour. Keep screenshots
at their native aspect ratio and captions outside the interface. Preserve the
distinction between the unstarted workspace, earlier results and replay.
Show three full frames in time order. Each image links to its asset batch
and each credit opens the source capture or replay guide.

On 62–71, open the indigo and yellow shuttle board with four stills from
the official Factory animation. Use the white and blue IP Library tour on
64–67 to compare the two 4 KiB configurations under the same conditions.
Label area and read access as online estimates. Keep the original interface
colors and allow readers to enlarge the screenshots in the companion.
Label the public order demo separately from the dated schedule. Retain the
full T1 layout and package view and identify C2 on its own test board.
Use the official MPW and MPC illustrations without redrawing them.

On 72–73, center the two complete original images at the same 107.5 mm height.
Keep the original priority claim and all artwork visible. Use a warm white field
and align the red heading rules. Put the linked credits and editorial notes
below the images. Keep the author’s port separate from the upstream preview.
Close on the two version notes. R1 begins on 74.

Keep the fourteen contents groups. Use the Cover Story banner as the only
index entry for that story. Link R1 once and keep its six chapter bookmarks
and five in-article shortcuts. Follow the first R1 spread with
alternating architecture, application and selection spreads. On the
four specification spreads, keep the original three-model panels at equal
scale. Set their explanatory columns toward the gutter. Use purple for
embedded systems and gold for professional concepts. Preserve all source
marks, qualification notes, linked credits and the original proportions.

On pages 110–115, use a blue and yellow documentary treatment for One Student One Chip.
Credit Blit Editorial Team on the opening page. Link each photograph to the
asset batch and each visible credit to the reporting source. Keep all seven
course stages equally prominent, including the status of unfinished units.
The diagram of nine selectable designs illustrates a choice. Keep the
explanatory note next to it and label past student work by cohort.

### Open Silicon World Tour

Open the tour on 116–117 with the midnight-blue silicon globe opposite
the Pacific-centred map. Keep the two Natural Earth links visible.
The arcs show reading order. Offset the small European and Californian
link areas independently of the artwork to keep every pin selectable.

Give each external project an eight-page documentary profile. Use a real city photograph
at full trim, 168 × 252 mm. Keep the skyline clear of the station tab and title.
The orange tab returns to the index. Both the city and the project open the story.
Use the original pixel crop in credits.json at a minimum of 300 ppi. Keep the
photographer, terms and any crop notice visible. Credit the team in the colophon.
Cairo leads to Classroom on page 230.

Use two text columns of seven on page 3. Read each column from top to
bottom. Link each complete row, including its coloured folio and city.
Use Chipyard and AUC OSHW Lab here and full names on openers and bookmarks.
Keep each profile self-contained, with the next destination above the footer.

The [tour layout](../issues/000/articles/tour/world.typ) pairs a reading
style with a zero-based offset into the seven story leaves. Reserve one
facing pair for each stop’s strongest material. Its position varies.

| Reading order | Featured spreads |
| --- | --- |
| People, then records | PULP 120–121, OpenHW 152–153, AC3E 180–181, FOSSi 188–189 |
| Engineering question, then evidence | lowRISC 138–139, Chipyard 164–165, OpenROAD 170–171, XiangShan 202–203 |
| Manufacturing steps | IHP 128–129, ISHI-KAI 194–195, wafer.space 210–211 |
| Classroom exercise | Tiny Tapeout 146–147, SHAKTI 216–217, AUC 226–227 |

Keep each image, caption and linked credit together on its registered leaf.
Identify the design, event or test conditions next to the evidence so that
different records on the same spread cannot be mistaken for a single run.
Link the left running title and the short title in the right footer to the
tour directory. Keep the city opener intact. On page 183, use the two dates to
distinguish the conference from the workshop.

## In Brief

On 26–27, use warm paper behind the black IN and red BRIEF. Arrange the
same 135 cut-corner marks in an orbit on the left and a grid on the right.
Keep the colour counts in sync and align the rules at 177.5 mm and 232 mm.
Both the story title and its red page number open the roundup.

Pages 28 and 30 lead with the scene and the board comparison. Keep the complete university
photograph at 100 mm and pair it with the three-step diagram. On 30 align the
two board details and keep the configuration line selectable with straight
quotes. The red folios jump to the actual board stories. Pages 29 and 31
use three dated rows with the illustration on the left.
Keep the source links, illustration labels and cutoff readable at page size.
See the [news desk guide](IN-BRIEF.md) for reporting and credit checks.

## Blit Picks 2026

Give the annual guide one index row and 15 bookmarks. Keep all eight regular
departments. On page 285 the 55 × 9.5 mm recommendation badge starts at
(12 mm, 17 mm). Keep the lettering, the upper margin and the photo credits clear.
Use the photographed edges to align five boards and the RP2350A on horizontal
and vertical axes. Calibrate the PCB or package body to 1.10×. Include ports
in the 5 ± 0.3 mm gaps. Correct camera roll with rotation alone. Keep the
smallest effective density at or above 300 ppi.

Put the three RP2350 boards together. The two SparkFun photographs illustrate
scale only. Retain the badge on pages 287–312 and omit it on the guide and
selector leaves. Give each board its own palette. Read the specifications,
project prompts and comparison rows from the same chapter records.
Keep the first experiment and limitation above the badge row and the
support record near the foot. On 313 the page tabs identify uses. On 314
pair each goal with an observable result and a link to the board.

## Independent profiles

Keep the eight departments in the index. After the annual opener, give
each profile two facing pairs with a left-hand start in the facing reader and `in_toc: false`.
Use `profile-line` at the beginning of each body. Keep the existing
`BLIT / 000` header clear above it. The 46 × 8 mm capsule begins at
(106 mm, 18 mm) on a 168 × 252 mm page. Its 4 mm corners enclose
**Editor Recommendation** in 10 pt Barlow Bold, black on `#D9FC21`.
Use a 0.5 pt black outline on light pages. It marks an
editorial selection. Keep the independence and sponsorship statements
visible in `profile-foot` on every leaf.

- On 287–288 and 289–290, pair black (`#080B09`) and lime (`#B5E600`)
  with Anton model names. Each left page pairs the package rendering
  and reflection with a product title. Preserve the full K3 carrier
  photograph and V100 count key. Use matching 140 mm white-backed
  diagram panels at right. Keep the K3x series designation.
- On 291–294, use deep purple (`#6126B9`) on silver (`#F6F5FA`). The full
  C950 banner spans the trim. The architecture figure is 128 mm wide.
  Place the eight-wide decode illustration and worked example on the
  following leaf. Keep the comparison and TH1520 photograph together.
- On 295–298, place the Espressif evaluation boards against charcoal and
  red. Pair each board with a warm white explanation of a data path.
  Keep module and package labels distinct. Identify the simplified
  illustrations as Blit artwork. Carry the red into the ESP-Mosaico
  spread on 311–312. Keep the board revision and feedback together.
- Link every picture caption to its official source and distinguish the
  manufacturer's illustration from a measured device. Scan the QR codes
  on 290, 294 and 298 in both the PDF and single-page previews.

## Front and back matter

Use the same black and lime on the contents opener, the founding spread,
the masthead and the closing page. Use the 42 mm banner on page 2. Link the
ECOS credit separately below it. Give the titles room by omitting decks,
project hints and running subtitles. Keep the two columns of seven city
links, the World Tour heading and the Milestones shortcut. The
founding spread retains the collective byline. The credits distinguish
individual authors, editorial work, pending technical review and reuse terms. Leave the final
page for a short invitation, ECOS pixel art and contribution links.
