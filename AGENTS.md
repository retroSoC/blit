# Blit — instructions for coding and publishing agents

## Product and scope

- Brand: **Blit**. Repository and code identifiers: `blit`.
- Product: an open-source, PDF-first magazine about open silicon and hands-on
  electronics for students and individual makers.
- Stack: Typst, Git, and small Python utilities where needed. Do not expand a
  publishing task into a CMS, web editor, backend service, or Agent platform.
- Durable decisions: `docs/PROJECT.md`, `docs/PRODUCTION.md`, `LICENSING.md`.
  Unfinished work and blockers: `PLAN.md`. Follow current user instructions
  when they revise the project scope or these defaults.

## Start each task

- Read the relevant files and inspect Git state before editing. Preserve
  existing user changes. Reuse completed work.
- State a short execution plan, then implement the authorized task. Resolve
  reversible routine choices and document assumptions without repeatedly
  asking for approval. Ask only when missing information materially blocks
  the task; continue independent work meanwhile.
- Do not assume a command works because it is described below or in a plan.

## Source and layout

- One authoritative source per article or data item. Initial article source
  is Typst content; issue metadata and credit records use JSON.
- Separate editorial prose from reusable layout functions. Put actual code
  examples in `examples/` and reference them from articles where practical.
- Start from representative pages; extract reusable components after the
  visual result works. Do not invent an unused framework of page types.
- Build from the repository root. Pin Typst using `.typst-version`; the build
  script must read and check that value. Pin any package imports exactly.
- Fix font inputs with licensed files and manifests. Use `--font-path fonts`
  and `--ignore-system-fonts`; do not rely on local commercial fonts.
- Generated output belongs in `build/<issue>/`; the PDF is not a second
  manually edited source of truth.

## Content, evidence, and licensing

- Apply MIT to original tools, templates, and executable examples; CC BY 4.0
  to original editorial prose and artwork. Preserve third-party terms.
- Record source, author, license, modifications, and required credit for assets.
  Reference PDFs belong in ignored private working space, not the public repo.
- Do not invent news, authors, interviews, measurements, chip specifications,
  source citations, or verification results. Label teaching demonstrations and
  synthetic data explicitly. Technical diagrams must represent verified facts
  or clearly marked conceptual examples.
- The prototype uses complete readable teaching articles. A factually sound
  teaching sample is acceptable; a fabricated news report is not.

## Verification and visual review

- Run the actual build after layout changes. Inspect rendered pages, including
  relevant facing-page spreads and small technical labels at reading size.
- Check source completeness, expected page count, missing assets or fonts,
  clipping, overlap, heading breaks, captions, page numbers, and references.
- Standard facing-page spreads pair even and following odd PDF pages (4–5,
  6–7, etc.) when PDF page 1 is the cover. Preserve this in preview assembly.
- Keep technical content intact. Resolve excess length through page allocation,
  image/layout adjustments, or explicitly documented editorial proposals.
  Do not hide content or silently remove conditions to fit a fixed page count.
- Only add automated checks that address a real risk. A successful compile is
  not a visual review, and visual review is not a technical fact check.
- Report unrun checks as unrun. Never claim a PDF was inspected if image viewing
  was unavailable. State the concrete limitation and complete other checks.

## Collaboration and completion

- Use short-lived branches and focused changes. Assign one integrator for
  global styles and the issue entry point; articles and assets may be parallel.
- Keep `PLAN.md` limited to pending work and actual blockers. Record completed
  results in commits, PRs, review notes, or release notes instead of accumulating
  checked-off tasks in the active plan.
- Follow the user's current authorization for local commits, remote pushes,
  PRs, merges, and publishing. Prior authorization persists. Public release is
  not implied merely by a request to make a prototype.
- Finish with what changed, actual build/review evidence, output locations,
  material limitations, and next pending work. Do not stop at a plan when
  implementation was requested.

## Build and review

Use Python 3.11+ with `requirements.txt` and the exact CLI in `.typst-version`.
Run from the repository root. See README and docs/PRODUCTION.md for setup.

- `python scripts/build.py 000` checks the eight-page default edition.
- `python scripts/build.py 000 --draft` permits a page-count mismatch only.
- `python scripts/build.py 000 --private-cover` requires the four local inputs
  and writes a separate restricted proof. Never distribute that proof or the
  whole output tree. The default edition must work without private files.

Review the PDF, page PNGs, overview, real spreads and build report in
`build/000/` or its `private/` subdirectory. Use `python3` where appropriate.
Issue 000 uses English body copy. Its mock cover teasers and footer do not
determine the actual issue ID. Re-run the LED testbench when changing the
example and compare its CSV with the figure input.
