# Blit

**Open silicon. Hands-on electronics.**

Blit is a free, PDF-first open silicon monthly for students and individual
makers. Each story connects an idea to a file, circuit or experiment readers
can inspect. We welcome open EDA, SoC, FPGA, embedded systems and robotics
projects, including the algorithms and tools behind them.

Blit 面向学生和个人爱好者，以开源芯片与电子制作为主线，提供可复用的英文教学文章、技术插图和示例代码。

## Issue 000

**Blit Prototype 0 · 排版样刊** is an eight-page English layout prototype.
The purple cover retains mock teasers and an “Issue 001” footer. The issue
metadata and page 2 identify the actual edition. The prototype is unpublished
and still needs human review before any release.

### Local build

Install Python 3.11+ and the [Typst CLI](https://github.com/typst/typst/releases)
matching [the version pin](.typst-version). Make the binary available on PATH,
set `TYPST` to its executable path or place it under `.local/bin/`.
Run in an activated Python environment at the repository root. On systems
that name Python 3 `python3`, substitute that command throughout.

```sh
python -m pip install -r requirements.txt
python scripts/build.py 000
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
