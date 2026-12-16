# Blit

**Open silicon. Hands-on electronics.**

Blit is a free, PDF-first open silicon monthly for students and individual
makers. Each story connects an idea to a file, circuit or experiment readers
can inspect. We welcome open EDA, SoC, FPGA, embedded systems and robotics
projects, including the algorithms and tools behind them.

## Issue 000

**Blit Prototype 0** is an eight-page English layout prototype.
The purple cover retains mock teasers and an “Issue 001” footer. The issue
metadata and page 2 identify the actual edition. Issue 000 remains a prototype.
Formal publication is reserved for a reviewed regular issue.

| I want to | Start here |
| --- | --- |
| Read or rebuild the prototype | [Local build](#local-build) and [page guide](issues/000/README.md) |
| Replace an article or change a picture | [Editing rehearsal](#editing-rehearsal) and [shared layout](docs/DESIGN.md#reuse-the-working-page-treatments) |
| Review a proof | [Reader and editor sessions](docs/READER-REVIEW.md) and [recorded inspection](docs/reviews/Editorial-reflow.md) |
| Contribute a change | [Contribution guide](CONTRIBUTING.md) and [open tasks](PLAN.md) |

### Local build

Install Python 3.11+ and the [Typst CLI](https://github.com/typst/typst/releases)
matching [the version pin](.typst-version). Make the binary available on PATH,
set `TYPST` to its executable path or place it under `.local/bin/`.
Run in an activated Python environment at the repository root. On systems
that name Python 3 `python3`, substitute that command throughout.

```sh
python -m pip install -r requirements.txt
python scripts/doctor.py
python scripts/build.py 000
python scripts/verify.py 000
```

The script checks bundled fonts and original notices, uses no system fonts,
and builds offline once dependencies are present. It exports the following
files under `build/000/`.

| Output | Purpose |
| --- | --- |
| `blit-000.pdf` | Eight-page default proof with original conceptual cover art |
| `pages/page-*.png` | Physical pages at 120 PPI |
| `overview.png` | Contact sheet in reading order |
| `spreads/02-03.png`, `04-05.png`, `06-07.png` | Facing pages |
| `build-info.json` | Tools, source and font hashes, Git state, commands and warnings |

For a partial layout run `python scripts/build.py 000 --draft`. Only the
page-count mismatch becomes a warning. Finish with the strict command.

For local review with the supplied images, see [the issue notes](issues/000/README.md)
and run `python scripts/build.py 000 --private-cover`. Its outputs stay in
`build/000/private/`. **Keep that proof private.** Never publish the build
directory as a whole. Reference magazines and original supplied images are
excluded from the public source.

### Editing rehearsal

After setup, run this exercise to see how a four-page feature moves the lab.

```sh
python scripts/layout_stress.py --rehearsal --json
```

Open the report path printed by the command. Beside it, compare
`baseline/overview.png` with `rehearsal/overview.png`. Inspect the new
crossings on 4–5, the continuation on 6–7 and the relocated lab on 8–9.
The ten-page `rehearsal/blit-999.pdf` is for local editorial review.
[The procedure](docs/PRODUCTION.md#editorial-rehearsal) explains the temporary
edition, its sources and its checks. The normal build stays at eight pages.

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
  hold shared styling. [Design notes](docs/DESIGN.md) give the dimensions.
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
