# Issue 000 · Second editorial review

**21 December 2026 · M5.1 · Local cover proof**
[Approved baseline c6ee304](https://github.com/retroSoC/blit/tree/c6ee30495659d64d5eca724ba0c71be3324b2145) ·
[Issue record](../../issues/000/issue.json) · [Image credits](../../issues/000/credits.json)

This pass changes two regions on page 1. Keep the other 147 pages, the eight opening pairs, both special features and all existing images. Later changes below are editorial requests. Preserve 148 pages unless substantive evidence or legibility calls for an extra pair.

## Cover evidence

The linked line **© ECOS / First tapeout with ECOS open source EDA** is proposed cover copy.
Its link credits the [image source](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.0).
The caption still needs a separate design record. Do not infer the run from an image match.
The [110 nm report](https://openecos.com/news/20250901_chip_bringup_and_tapeout/)
describes a fourth successful run at that node. The [55 nm report](https://openecos.com/en/news/20260922_1st_55nm_tapeout_results)
describes the first open shuttle at another node. Neither establishes the cover die's identity.
The ECOS2507 case on page 8 explicitly lacks an on-chip PLL. Keep it, R1 and the SKY130 teaching block distinct from the cover.

| Required confirmation | What to collect | Proposed owner | State |
| --- | --- | --- | --- |
| Identity and disclosure | Project, model, design revision, matching layout export and permission to identify it publicly | ECOS design lead | Open |
| Process | Node, PDK and library revision used by that build | ECOS implementation lead | Open |
| Shipment to the foundry | Run ID, submission date and evidence of the result. Distinguish submission, fabrication and bring-up | Shuttle coordinator | Open |
| Meaning of “first” | Which design, team, process, toolchain or open batch the word covers, with an explicit comparison scope | ECOS design lead | Open |
| EDA attribution | Exact tools, versions and stages completed by the ECOS flow | Flow maintainer | Open |
| PLL | Confirm the marked instance and clock role at the upper left | Physical design reviewer | Open |
| RAM MACROS | Match the visible bank to a macro list and verify depth, width and multiplicity | Memory reviewer | Open |
| STANDARD CELLS | Identify the highlighted region against placed instances and layer settings | Physical design reviewer | Open |
| PAD RING | Reconcile the perimeter with pad instances and the bonding or package map | I/O reviewer | Open |

Record a reference to the confirmed first five items in `editorial.tapeout_evidence`.
Keep the four independent annotation references in `editorial.cover_verification`.
Use a stable evidence identifier if the supporting record is confidential. Keep raw design files and correspondence private.
If ECOS cannot substantiate the wording, agree revised copy with the editor before freeze.

## Manuscript register

All 23 records remain **draft**, with no appointed technical reviewer or recorded approval.
The issue JSON is authoritative for `stage` and `technical_review`. This dated register identifies
the desk to follow up and the discipline needed for a second reading. An owner below is a proposed
role. A named reviewer requires that person's agreement. Record the reviewed revision, evidence,
scope, reviewer and decision before advancing a manuscript. Page ranges include the opening pair.

P0 items affect the credibility of the issue or block freeze. P1 items are preflight work
for the next editorial pass. P2 items can wait for a better source or a later visual pass.

| Record | Pages | Priority | Proposed owner | Reviewer needed | Copy and evidence to close | Image and layout follow-up |
| --- | --- | --- | --- | --- | --- | --- |
| cover | 1 | P0 | Cover editor | ECOS design reviewer | Resolve all nine items above. Retain links to 20 and 110 only. | Keep the image and lens untouched. Check the empty lower left and dynamic count. |
| contents | 2–3 | P1 | Art editor | Navigation reviewer | Keep fourteen groups, fifteen direct story links, six R1 links and eight independent opener bookmarks. | Review spacing under Project Spotlight, the four thumbnail weights and three-digit folios. |
| founding | 4–5 | P1 | Founding editors | Founder and copy editor | Request a first-person account of the chip work, the obstacles facing learners, the free PDF and open submissions. Verify the speaker and wording. | Consider an actual bench scene to reduce board repetition. Retain the three reading paths. |
| people | 6–7 | P0 | Managing editor | Contributor liaison | Confirm three staff records and bylines. Remove all ten fictional profiles for publication. List only confirmed submissions. Check the PR, correction and consent paths. | Replace both skeletons. Allow approved initials and an empty guest list. Center a short roster or use the space for reviewers and credits. |
| ecos-team | 8–11 | P0 | ECOS Team | Project historian | Confirm the stage behind 55 nm, 4 mm² and 100 MHz. Separate 44 shuttle designs from 21 gallery layouts. Verify student, partner and ECC ownership. | Keep the gallery codes, links and E07 assignment. Name projects and nodes only where documented. |
| briefs | 12–17 | P0 | News editor | News fact-checker | Recheck eight events against primary sources. The proof cutoff is 19 Dec 2026. Refresh the leads shortly before release. | Keep the two leads and six briefs. If the Tiny Tapeout story changes, update the 135 marks, note, source and linked chart together. |
| layout | 18–27 | P0 | Cover Story editor | Physical design reviewer | After confirmation, add the actual project and tool history on 20–21. Match pad, PLL, RAM and cell evidence to 22–25. Keep the separate via exercise and a usable inspection path on 26–27. | Request original windows, especially page 22. Keep the current observation-led text until the design revision is known. |
| ics55 | 28–29 | P1 | PDK editor | Standard-cell specialist | Reconcile 7T and 9T, voltage and threshold options, preview status and run instructions. Separate Miao’s adaptation from main. Add an order for reading the cell views. | Keep both complete JPEGs and all original words, colors and credit links. |
| retrosoc | 30–65 | P0 | Project editor | SoC integration reviewer | Verify the six-model planning snapshot against the four-tier positioning document. Review profile-specific claims using the checks below. Keep the simulation guide clearly attributed. | Check figures on 47, 49, 51, 55–56 and 59. Use linked plates and readable explanations outside original drawings. |
| classroom | 66–73 | P1 | Education editor | Algorithms reviewer | Add a worked g + h example on 69, explain the frontier on 70–71 and show the price-four tie on 73. Include a reproducible answer and a next lesson direction. | Preserve the original 17-step path and clarify the visit and route colors. |
| tools | 74–81 | P0 | Lab editor | Independent EDA engineer | Reproduce the public launcher on an independent Linux amd64 Docker host. Record image, inputs, logs, timing corner and report digests. Keep block timing distinct from silicon performance. | Match each view to the same run. Reserve space on 81 for expected outputs and a failure checklist. |
| agent-harness | 82–89 | P1 | Verification editor | RTL reviewer | Explain the fixed testbench on 84. Retain the first failure at edge 4 for HALF=4. Develop a passing but incomplete test on 87 and a fault checklist on 89. No model benchmark is claimed. | Separate contract, edit and verdict on 85. Keep the replay on 88. |
| blink | 90–97 | P1 | Workshop editor | FPGA reviewer | Add prerequisites, source links, a normal terminal pass and error recovery on 92–96. Keep the board plan on 97 conditional on actual constraints and board revision. | Consider replacing one of the consecutive LED images on 91–92 in a later photo pass. |
| hardware | 98–107 | P0 | Hardware editor | Board engineer | Request model, PCB revision, schematic, power, clocks, boot, H1 orientation and one traced net. Retain the RP2040 Pico comparison. Without records, limit the article to observation and document reading. | Obtain reverse or working views for 100 and sharper detail shots for 101–105. No inference from pin count or silk alone. |
| community | 108–115 | P0 | Builds editor | Robot project maintainer | Request project name, author, panel, controller, firmware, actuators and operating evidence. Retain the executable software study and distinguish it from hardware. | Request the original screen, connector and linkage photographs. Later seek credited SO-101 and Reachy Mini photos or retain clear concept labels. |
| annual-picks | 116–117 | P1 | Guide editor | Independent desk reviewer | Present the selection as a 2026 retrospective. Check cutoff, independence and evidence grades. Distinguish editorial selection from a bench test. | Keep the aligned 1.10× flat lay, one chip, five boards and the SparkFun scale disclosure. |
| spacemit | 118–121 | P1 | Processor editor | Server and edge reviewer | Verify K3x versus K3, V100 configuration, software readiness and manufacturer qualifications. Reconfirm permissions and independence. | Retain the package images, system maps and badges. Request a higher-resolution V100 diagram. |
| xuantie | 122–125 | P1 | CPU editor | CPU IP reviewer | Check decode widths, vector widths and IP licensing. Keep the TH1520 photo tied to C910. Reconfirm permissions and independence. | Request the original C950 diagram. Keep the comparison and open RTL links distinct. |
| espressif | 126–129 | P1 | MCU editor | Embedded systems reviewer | Check P4 and S31 variants, radio paths, availability and SDK versions. Reconfirm licenses and independence. | Preserve the credited board photos and the simplified data-path labels. |
| boards | 130–143 | P1 | Board guide editor | Platform maintainers | Check each board, software version and dated evidence below. Retain the evidence class beside the corresponding result. | Keep each view tied to its exact board. Check connector and pin labels at normal reading size. |
| selector | 144–145 | P1 | Guide editor | Usability reviewer | Compare the ten rows against their source records. Give readers one tangible output per suggested project. Verify every return route. | Improve secondary-text contrast, units and task grouping on 144. Preserve the distinction between community results and build targets. |
| credits | 146–147 | P0 | Managing editor | Rights and technical editors | Confirm publisher, responsible editor, contributors, reviewers, date, revision, corrections, AI disclosure and individual permissions. Keep proof status until approval. | Rebalance dense credits into first-party, external, technical and type groups. Keep mandatory captions and notices. |
| back | 148 | P0 | Production editor | Publication reviewer | Test submission and errata links. Add the approved date only after freeze. | Keep the slogan, pixel art, watermark, attribution and publication mark. |

## Checks for the next passes

- **M5.2** · Obtain an agreed founder statement and publication consents. The directory currently requires guests. Update the layout, validation, portrait credit and zero-guest tests together. Preserve the role and affiliation line breaks. Do not print sample names.
- **M5.3** · Obtain primary ECOS records. The proposed page 21 profile needs a design ID, CPU, PDK, die size, cell and SRAM counts, tool stages and separate tapeout and test results. Allow a further spread only for substantial verified material that cannot fit. Keep the current eight pairs and both features.
- **M5.4** · Check the [PDK snapshot](https://github.com/openecos-projects/icsprout55-pdk/blob/e288cdc06ddb5ee1c9ee5f438be47dafe7455940/README.md) and [R1 sources](https://github.com/retroSoC/retroSoC/tree/963b5c7ead70dc68551df8fa4aaafaf12fe36c90) again at cutoff. Record changes together with corresponding plates. Defer standalone TINY and MINI run reports to later issues.
- **M5.5** · Review the register of photos below. Recheck each vendor’s approved scope and all ten boards. If evidence is still missing at the final edit, keep the ECOS stories within the verified photo and software scope and drop unsupported claims and unusable detail windows.
- **M5.6** · Refresh the news, close reviews and freeze the issue before any separate change to release eligibility. No tag or publication follows from this proof.

## Technical and image follow-up

### Priority checks by project

| Pages | Evidence to review |
| --- | --- |
| 12–17 | Recheck the Puppy and Zephyr workshop contexts, ISOLDE deliveries, TTGF26g, the Security Model review outcome, Yocto tunings, QEMU, KiCad and Verilator. The November 25 deadline was a public review milestone. Verify any ratification separately. |
| 30–35 | Date both the [four-tier positioning document](https://github.com/retroSoC/retroSoC/blob/963b5c7ead70dc68551df8fa4aaafaf12fe36c90/docs/soc-family-positioning.md) and [six-model roadmap](https://github.com/retroSoC/retroSoC/blob/963b5c7ead70dc68551df8fa4aaafaf12fe36c90/publications/datasheets/tiny/r1-roadmap.json). Reconcile PRO terminology. Identify which values are measured, configured, planned or undecided. |
| 36–41 | Verify the eight-channel DMA against the older four-channel passage. Check the selected clock, parked PLL, 128 KiB SRAM and external address apertures separately for the two TINY profiles. |
| 42–47 | Trace a frame, buffer lifetimes and watch pin conflicts. Keep PPALite P4 acceptance separate from the PIOLITE P4 candidate and open physical qualification. |
| 48–53 | Check pin 35, power and ground counts, drawing orientation and assembly references. Retain all supplier and reference-only caveats. |
| 54–61 | Match the OpenC906 log, platform, boot image and configuration. Keep historical VexiiRiscv results separate. Check accelerator and driver claims. |
| 62–65 | Separate STD, PRO, MAX and ULTRA targets from executable profiles. Check setup commands against the pinned source and preserve the statement that Blit did not run these profiles. |
| 66–73 | Baseline results are 17 steps, 46 visits and 55 for zero heuristic. Prices 2, 4 and 5 cost 13, 17 and 17. At price 4, nine planar steps plus two vias tie the longer same-layer route. Document the tie rule. |
| 74–81 | Compare 186 mapped cells, 43 rows, 3764 µm of wire and 1338 vias to the same build. Confirm SDC, endpoints and corner. Test the [Docker launcher](../../examples/rtl-to-gds/README.md) independently before claiming a reader reproduction. |
| 82–97 | Compare the baseline and injected predicate at HALF 1, 4 and 7. Expected failure edges are 1, 4 and 7. Baseline periods are 20, 80 and 140 ns at a 10 ns simulation clock. Treat board use as preparation until measured. |
| 98–115 | Verify board and robot versions before connecting or programming anything. Preserve the separate 48 × 32 monochrome demonstration, 192 bytes per frame and 2-second sequence. |

### Board guide at freeze

| Pages | Platform | Record to retain |
| --- | --- | --- |
| 130–131 | Lichee Pi 4A | TH1520 and LM4A identification, carrier revision and RevyOS image |
| 132 | VisionFive 2 Lite | JH7110S, actual RAM and Lite boot image |
| 133 | BPI-F3 | K1, storage and M.2 compatibility, network and Armbian result |
| 134–135 | K3-CoM260 | Module, carrier, cooling, SDK, Bianbu image and classification example |
| 136–137 | Milk-V Duo S | SG2000, architecture selection, boot image and real-time companion |
| 138 | CanMV-K230 | Exact PCB, sensor and firmware combination |
| 139 | Pico 2 | Hazard3 build and architecture selection, separate from the RP2040 board on 106 |
| 140 | Longan Nano | Standard versus Lite and maintained toolchain target |
| 141 | XIAO ESP32C3 | Exact module, antenna, wireless setup and TinyGo target |
| 142–143 | ESP-Mosaico | Identify the fitted board and touch controller. Check the BSP and IMU example. Separate the V1.0 programmable LED from the charge indicator and [V1.2 changes](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s31/esp-mosaico/user_guide.html#hardware-revision-details). |

Keep GOOD and BASIC tied to the dated external test. Board support and example source describe different levels of evidence.

### Resolution register

Leave every image untouched in M5.1. Effective pixels per inch use the two axes of the
embedded PDF image transform, including the scale behind any clip. Values are rounded
to the nearest PPI. Inspect focus, edge quality, text and actual use at the later image pass.
Check vectors for legibility at page size separately.

| Page | Subject | Effective PPI | Disposition for the next image pass |
| --- | --- | ---: | --- |
| 1 | Full ECOS rendering | 390 | Retain |
| 1 | Circular detail | 190 | Request a higher-resolution export of the same revision |
| 8 | ECOS2507 | 245 | Request a larger export or an original vector |
| 19 | Five color strips | 302 | Retain |
| 20 | Opening enlargement | 180 | Request a higher-resolution die |
| 22 | Edge and pad details | 113–139 | Prioritize native detail windows |
| 23–25 | Clock, memory and cell regions | 155–169 | Request labeled source views |
| 28–29 | Two complete ICsprout originals | 363 | Retain all image content |
| 91 | LED | 301 | Retain |
| 99 | ECOS board | 317 | Retain |
| 101–105 | Board details | 160–199 | Request a macro set of components and connectors |
| 110 | Robot | 178 | Request a larger original and preserve the credit |
| 111 | Three robot details | 96–129 | Prioritize the display, cable path and servo linkage |
| 116 | Opening flat lay | 309 minimum | Retain the matched physical scale |
| 119 | K3 diagram | 443 | Retain |
| 121 | V100 diagram | 232 | Ask for a larger authorized export |
| 123 | C950 diagram | 151 | Ask for an authorized vector |
| 130–143 | Board directory | 304 minimum | Check board identity and revision |
| 148 | Pixel piece | 191 | Inspect against the character of the original |

## Release sequence

The team is preparing for **early February 2027**. The publication date remains open.
Use T as a relative planning reference until a release date is explicitly approved.
Aim to collect original records and consents in early January, run independent checks
in mid-January, then refresh the news and complete page review in late January.
Recalculate all milestones when the date is agreed.

| Relative date | Intended action | Owner role |
| --- | --- | --- |
| T−30 | Close priority source requests and obtain author and portrait consent | Managing editor |
| T−21 | Reproduce labs independently, review art and run a reader session | Lab and art editors |
| T−14 | Repeat [LinkedIn and X discovery](../IN-BRIEF.md), verify primary sources, refresh software and product evidence | News and guide editors |
| T−7 | Confirm technical reviews, rights, editorial decisions, layout and corrections | Responsible editor |
| T−3 | After approval, freeze revision, date, source assets, candidate PDF and digest | Production editor |
| T−1 | Validate a clean rebuild, independent off-machine restore and matching final digest | Release reviewer |
| T | Seek separate publication authorization for the frozen candidate | Publisher |

Keep Issue 000 packaging disabled during editorial preparation. Any change to release eligibility
requires separate review after the evidence and freeze conditions are met. Current software checks
and the recorded editorial decisions do not substitute for a human release approval.
