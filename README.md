# Blit

**Open silicon. Hands-on electronics.**

Blit is a free, PDF-first open silicon monthly for students and individual
makers. Each story connects an idea to a file, circuit or experiment readers
can inspect. We welcome open EDA, SoC, FPGA, embedded systems and robotics
projects, including the algorithms and tools behind them.

## Issue 000

**Blit Prototype 0** is a 72-page English design proof with eight recurring
departments. *Inside the Chip* leads into [The retroSoC R1 Family](issues/000/articles/retrosoc/main.typ),
an independent Product Spotlight on pages 10–45. Two profiles
of SpacemiT and XuanTie follow Community Builds on pages 68–71 and stay
outside the contents. The [inaugural cover proof](docs/reviews/Inaugural-cover.md)
retains the [ECOS layout](docs/reviews/ECOS-cover.md) from the
[36-page edition](docs/reviews/Profiles-36.md). The [32-page](docs/reviews/Sections-32.md)
and [eight-page](docs/reviews/M3-closeout.md) proofs remain available from
their recorded revisions.

| I want to | Start here |
| --- | --- |
| Read or rebuild the prototype | [Local build](#local-build) and [page guide](issues/000/README.md) |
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

The first fetch verifies 49 downloads against the [issue credits](issues/000/credits.json).
These include [38 retroSoC vectors](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.1),
the [ECOS layout](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.0), nine
upstream photographs and the board image license. The files stay in ignored
caches. Subsequent builds work offline with these caches, the pinned tools
and the bundled fonts. The build exports the following files under `build/000/`.

| Output | Purpose |
| --- | --- |
| `blit-000.pdf` | 72-page public proof with attributed photography and original diagrams |
| `pages/page-*.png` | Physical pages at 120 PPI |
| `overview.png` | Contact sheet in reading order |
| `spreads/02-03.png` through `70-71.png` | All 35 facing spreads |
| `build-info.json` | Tools, source and font hashes, Git state, commands and warnings |

For a partial layout run `python scripts/build.py 000 --draft`. Only the
page-count mismatch becomes a warning. Finish with the strict command.

The new cover identifies Issue 000 as the planned inaugural special.
The interior remains a prototype. The cover uses the ECOS layout and a
line drawing based on the ECOS robot photograph with permission.
ECOS retains its rights. The optional
[local source proof](issues/000/README.md#editions-and-reuse) stays under
`build/000/private/`. Never publish the build directory as a whole.

### Editing rehearsal

After setup, run this exercise to see how a four-page feature moves the lab.

```sh
python scripts/layout_stress.py --rehearsal --json
```

The report identifies the 72-page control, the replacement feature and
the 74-page expansion. Inspect the two enlarged crossings on page 7,
the extension on pages 10–11 and the shifted lab on pages 60–63.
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
