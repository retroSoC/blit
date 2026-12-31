# Blit

**Open silicon. Hands-on electronics.**

Blit is a free, PDF-first open silicon monthly for students and individual
makers. Each story connects an idea to a file, circuit or experiment readers
can inspect. We welcome open EDA, SoC, FPGA, embedded systems and robotics
projects, including the algorithms and tools behind them.

## Issue 000

**Inside the Chip** is the [317-page editorial proof](issues/000/README.md)
of the inaugural special. [Meet the editors and submit a story](issues/000/articles/people.typ)
on pages 6–7. The external contributors are fictional layout examples.
Read about [ECOS Team](issues/000/articles/ecos-team.typ) on pages 8–9 and
explore all 21 layouts in The Chip Wall on 10–11. Open the illustrated timeline
on page 12 to follow thirteen stories in [ECOS Team Milestones](issues/000/articles/ecos-milestones.typ) through page 25.
Each regular department opens with a [poster and a visual essay](issues/000/articles/openers).
Use the eight opener bookmarks to browse them. The main contents take you directly to each story.
[In Brief](issues/000/articles/briefs.typ) pairs eight new stories with original illustrations on pages 28–31.
Read the cover layout on page 34. Enter Project Spotlight through the
[ECOS Official Projects guide](issues/000/articles/ecos-projects.typ) on 42–43.
Select any of the six projects on the map. Use **ECOS MAP / 43** on the
first page of each story to return. The contents still link to each story.
Open [ECOS Chip Compiler](issues/000/articles/ecc.typ) on 44. Trace a GCD circuit from RTL to GDS,
then look inside the tools on pages 50–55. Explore the [ECOS Studio workbench](issues/000/articles/studio.typ)
on pages 56–61, then [choose a shuttle with ECOS Factory](issues/000/articles/factory.typ)
on pages 62–71. Explore the IP Library on 64–67 and compare a 4 KiB SRAM with a ROM of the same capacity. Continue with the
[ICsprout 55nm Open Source PDK](issues/000/articles/ics55.typ) on pages 72–73, then explore six
[retroSoC R1 designs](issues/000/articles/retrosoc/main.typ) on pages 74–109.
Follow a student from simulation to a shared chip in [One Student One Chip](issues/000/articles/osoc.typ)
on pages 110–115. The [Open Silicon World Tour](issues/000/articles/tour)
opens on pages 116–117. Select a city on the [route map](issues/000/articles/tour/frontispiece.typ)
or use page 3 to jump to any of the fourteen profiles on pages 118–229.
The [six-stop proof](docs/reviews/World-Tour-251.md) added OpenHW and lowRISC.

The [Classroom city map](issues/000/articles/openers/classroom.typ) follows on pages 230–231.
[Building a City in Miniature](issues/000/articles/physical-design.typ) previews
five physical design topics on 232–235. Tap the [route map](issues/000/articles/openers/astar-plate.typ)
on 236 to read [How A* Finds a Path](issues/000/articles/classroom.typ) on 237–242.
Follow one [divider from RTL to GDS](examples/rtl-to-gds/README.md) on page 245
or [draw a face](examples/face/face.py) with 192 bytes on page 279.

[Blit Picks 2026](issues/000/articles/picks-opener.typ) runs from pages 285–314.
Compare processor architectures, explore [ten boards](issues/000/articles/boards.typ)
and [choose a first project](issues/000/articles/selector.typ).

Follow [Espressif](issues/000/articles/espressif.typ) from the ESP32-P4 camera path
to the ESP32-S31 radio on pages 295–298. Try a [motion project](issues/000/articles/esp-mosaico.typ)
with the ESP-Mosaico kit on pages 311–312.

The [235-page proof](docs/reviews/World-Tour-235.md) introduced the original four stops.
The [201-page proof](docs/reviews/Factory-IP-201.md) added the IP Library tour.
The [197-page proof](docs/reviews/Studio-Factory-197.md) introduced ECOS Studio and Factory.
The [173-page proof](docs/reviews/OSOC-173.md) introduced One Student One Chip.
The [167-page proof](docs/reviews/Classroom-167.md) introduced the physical design series and the A* plate.
The [148-page proof](docs/reviews/Section-Openers-148.md) introduced the eight opening pairs.
The [132-page proof](docs/reviews/Project-Spotlight-132.md) introduced the two-story Project Spotlight.
The [130-page proof](docs/reviews/In-Brief-000.md) expanded the illustrated news section.
The [128-page proof](docs/reviews/Espressif-128.md) introduced Espressif and the tenth board.
The [122-page proof](docs/reviews/Team-Contributors-122.md) introduced the editorial directory.
The [120-page proof](docs/reviews/Blit-Picks-120.md) introduced the annual guide.
The [104-page proof](docs/reviews/Chip-wall-104.md) introduced the chip wall.
The [102-page proof](docs/reviews/Founders-102.md) introduced the founders.
The [100-page edition](docs/reviews/Commercial-profiles-100.md)
introduced the expanded commercial profiles. The [96-page proof](docs/reviews/Inaugural-96.md)
records the earlier allocation.

The [approved cover and 72-page baseline](https://github.com/retroSoC/blit/tree/401bdba819562812e3890bc006541b95e86115f5)
and the [36-page](docs/reviews/Profiles-36.md), [32-page](docs/reviews/Sections-32.md)
and [eight-page](docs/reviews/M3-closeout.md) proofs remain historical references.

| I want to | Start here |
| --- | --- |
| Read or rebuild the proof | [Local build](#local-build) and [page guide](issues/000/README.md) |
| Replace an article or change a picture | [Editing rehearsal](#editing-rehearsal) and [section templates](docs/SECTIONS.md) |
| Review a proof | [Reader and editor sessions](docs/READER-REVIEW.md) and [R1 review](docs/reviews/2026-12-18-retrosoc.md) |
| Contribute a change | [Contribution guide](CONTRIBUTING.md) and [open tasks](PLAN.md) |

See [first-party assets](docs/ASSETS.md) for approved publication
exports, incremental releases, local preflight and offline recovery.
[Issue 998](docs/ASSETS.md#issue-998-trial) is a separate engineering trial.

### Local build

Install Python 3.11+ and the [Typst CLI](https://github.com/typst/typst/releases)
matching [the version pin](.typst-version). Make the binary available on PATH,
set `TYPST` to its executable path or place it under `.local/bin/`.
Run in an activated Python environment at the repository root. On systems
that name Python 3 `python3`, substitute that command throughout.

```sh
python -m pip install -r requirements.txt
python scripts/doctor.py
python scripts/fetch_assets.py 000
python scripts/build.py 000
python scripts/verify.py 000
```

The first fetch verifies 341 pinned files against the [issue credits](issues/000/credits.json).
These include [15 new Factory views](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.11),
[20 retained Studio and Factory images](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.10),
[six ECC engineering plots](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.9),
[five OSOC photos and the project mark](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.8),
[25 ECOS milestone images](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.5),
[38 retroSoC vectors](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.1),
[four cover assets](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.0),
[four ECOS Team layouts](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.2),
[17 more layouts and the ECOS logo](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.3),
[two ICsprout originals](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.4),
seven upstream photographs, six authorized manufacturer images, the board
image license, 15 sources for Blit Picks, one editor portrait and 166 World Tour images. The fetcher also
recreates 14 clipped views in the ignored caches. Subsequent builds work offline with these caches, the pinned tools
and the bundled fonts. The build exports the following files under `build/000/`.

| Output | Purpose |
| --- | --- |
| `blit-000.pdf` | 317-page public proof with attributed photography and original diagrams |
| `pages/page-001.png` through `page-317.png` | Physical pages at 120 PPI |
| `overview.png` | Contact sheet in reading order |
| `spreads/02-03.png` through `316-317.png` | 158 consecutive physical pairs |
| `build-info.json` | Tools, source and font hashes, Git state, commands and warnings |

Run `python -B scripts/classroom_review.py --json` to export the two Classroom articles,
the complete department and a facing-page PDF. View that PDF one sheet at a time.
Page 236 stands alone so the next pair opens on 237–238.

Run `python -B scripts/author_review.py --json` to inspect the ten signed profiles and their 300 ppi previews.
Run `python scripts/milestones_review.py --json` for the 14-page timeline and stories, the 18-page founders reader and seven 300 ppi spreads.
Run `python scripts/openers_review.py --json` for the 16-page opening sample and eight 300 ppi spreads.
Run `python scripts/spotlight_review.py --json` for ICsprout, retroSoC and OSOC, fourteen station readers, the 114-page World Tour, the 188-page collection and 38 original R1 plates.
Run `python scripts/ecc_review.py --json` after the Classroom export for the ECC reader and six 300 ppi spreads.
Run `python scripts/studio_review.py --json` after the Classroom export for the six-page Studio reader, 12 screen plates and three 300 ppi spreads.
Run `python scripts/factory_review.py --json` after the Classroom export for the ten-page Factory reader, 23 enlarged plates and five 300 ppi spreads.
After both reader exports, run `python scripts/osoc_review.py --json` for the OSOC photo checks and three 300 ppi spreads.
See the [news desk guide](docs/IN-BRIEF.md) for the LinkedIn and X watchlist.
Run `python scripts/briefs_review.py --json` for the illustrated four-page news PDF with source links and photo notices.
Run `python scripts/people_review.py --json` for the two-page directory and
submission guide with a 300 ppi preview. Use `python scripts/team_review.py --json` for the four-page founders excerpt and
two 300 ppi spreads. Use `python scripts/profile_review.py --json` to extract the twelve pages
of [commercial profiles](docs/PRODUCTION.md#commercial-profile-artwork)
from a verified default proof. Run `python scripts/picks_review.py --json`
for the 30-page guide with remapped links, bookmarks and license notices.
For a partial layout run `python scripts/build.py 000 --draft`. Only the
page-count mismatch becomes a warning. Finish with the strict command.

The editorial desk is preparing for early February 2027. Issue 000 still has draft status,
pending technical review and no publication date. Release packaging remains
disabled. The cover uses the ECOS layout and a drawing after the robot photo.

ECOS retains its rights. The optional
[local source proof](issues/000/README.md#editions-and-reuse) stays under
`build/000/private/`. Never publish the build directory as a whole.

### Editing rehearsal

After setup, run this exercise to see how a longer opening moves the lab.

```sh
python scripts/layout_stress.py --rehearsal --json
```

The report identifies a 317-page control, a 317-page replacement and a
319-page expansion. Inspect the crossing details on page 35, the extension
on pages 38–39 and the shifted lab on pages 263–268.

Keep both rehearsal PDFs local. See [the procedure](docs/PRODUCTION.md#editorial-rehearsal).

## Engineering workflow

Use [the agent guide](AGENTS.md) and the repository skills for task routing.
Run `python -m unittest discover -s tests` for engineering changes.
Use `--json` for a machine-readable CLI result. Use an independent
`--out-dir build/000/runs/<task>` for concurrent work. If a viewer locks an
old PDF, exit 3 identifies an alternative proof. Verify that exact directory.

For a rendering comparison install Poppler and run
`python scripts/compare.py 000 --base origin/main`. The report includes
structural changes and identifies every changed pixel region. Inspect the
pages and review evidence before accepting a refactor.

[CI](.github/workflows/build.yml) checks public proofs. The separate
[merge controller](docs/CONTROLLED-MERGE.md) defaults to reporting only.
[Engineering feedback](docs/ITERATION.md) defines the manual evaluation
loop. Release candidates always require human review.

## Edit and verify

- [Issue metadata](issues/000/issue.json) controls the title, contents, order,
  expected pages, example paths and technical references.
- [Assembly](issues/000/main.typ) includes the articles in metadata order.
  Edit prose in `issues/000/articles/` and vector sources in `issues/000/assets/`.
- [Theme](templates/theme.typ) and [components](templates/components.typ)
  hold shared styling. See the [eight treatments](docs/SECTIONS.md). [Design notes](docs/DESIGN.md) give the dimensions.
- [The LED example](examples/blink/README.md) includes a self-checking simulation.
  Icarus Verilog is only needed to run the experiment or regenerate the trace.
- [Production](docs/PRODUCTION.md) describes verification. Read the
  [prototype review](issues/000/REVIEW.md), [project brief](docs/PROJECT.md),
  [next milestones](PLAN.md) and [contribution guide](CONTRIBUTING.md).

## Licensing

Original templates, engineering documentation, build scripts and executable
examples use [MIT](LICENSE). Original editorial text, captions and artwork
use [CC BY 4.0](LICENSES/CC-BY-4.0.txt). Fonts and third-party material
retain their own terms. See [LICENSING.md](LICENSING.md),
[asset credits](issues/000/credits.json) and [font records](fonts/manifest.json).
No trademark rights are conveyed.
