# Blit project brief

## Confirmed direction

- Name: **Blit**; repository: `blit`.
- Subject: open silicon and hands-on electronics, with room for open EDA,
  embedded software, FPGA, robotics, and related computing topics.
- Readers: students and individual enthusiasts, with occasional deeper articles
  for research and industry readers. Articles should connect an
  approachable explanation to something a reader can understand or try.
- Production route: Typst + Git + Agent. Aim for a free, downloadable PDF monthly.
- Editorial scope includes sourced international chip news, front-end and
  back-end courses, embedded boards, open EDA and SoCs, contributed projects,
  and applications of AI, algorithms and robotics to open silicon.
- Design reference: the rich editorial design of Make, adapted into an original
  Blit identity and using Blit content and legally usable assets.
- The initial eight-page prototype established the format. The expanded
  Issue 000 has a 315-page editorial budget. Regular issues set their own page budgets.

## Working defaults

These are reversible starting decisions, not facts about a finished magazine.

- Use English throughout Issue 000, including the masthead, captions and credits.
- Portrait pages at 168 × 252 mm for the prototype. See [DESIGN.md](DESIGN.md).
- PDF page 1 is the cover. Issue 000 pairs pages 2–233 and 235–314 around the standalone map on 234.
- A small number of well-chosen, redistributable fonts.
- Native Typst layout first; add a pinned package only for an observed need.
- Plain JSON metadata and credit records; no database.
- Initial compiler: Typst 0.15.1, checked against `.typst-version`.
- Small Python 3.11+ utilities where cross-platform orchestration is useful.

## Design intent

The reference style can be expressed as a set of practical decisions:

1. A recognizable oversized masthead and a clear dominant cover story.
2. Strong hierarchy among feature titles, deck text, article text, and captions.
3. A stable rectangular grid with controlled changes between page types.
4. Large, purposeful photographs or illustrations instead of decorative filler.
5. Numbered steps, callouts, diagrams, code, and component labels that are useful
   to readers.
6. A few feature spreads with custom composition, surrounded by efficient
   recurring layouts.
7. Visible variation in density and color across an issue without losing identity.

Use the design reference to understand hierarchy and reading rhythm. Do not
publish reference pages, extracted photographs, or a renamed copy of another
magazine. Keep Blit's article text selectable and its technical diagrams sharp.

## Publication architecture

| Layer | Responsibility |
| --- | --- |
| Editorial | Article text, headings, figures, code references, author and evidence |
| Issue assembly | Issue number, order, metadata, page allocation, credits |
| Theme | Page size, grid, type scale, colors, running furniture |
| Components | Only the recurring blocks that real pages have demonstrated |
| Build | Version/font checks, PDF/PNG output, build metadata |
| Review | Technical accuracy, content completeness, actual page appearance |

Keep these responsibilities separate without introducing a generic publishing
framework. One source per article is enough. The first implementation uses
Typst article files; Markdown conversion is a future option only if there is a
real authoring need and one deterministic conversion path.

## Editorial design proof

Issue **000** is the planned inaugural special. The preparation target is early February 2027.
The publication date remains open. Its [current proof](reviews/World-Tour-315.md)
is under editorial review. The [page guide](../issues/000/README.md)
lists the letter, editorial directory, submission guide, ECOS Team profile, chip wall and milestones, eight [departments with dedicated opening pairs](SECTIONS.md), one
Project Spotlight with an ECOS guide to ECC, ECOS Studio, ECOS Factory, ICsprout, retroSoC R1 and One Student One Chip, the fourteen external projects on the World Tour, Blit Picks with its three profiles and ten boards, and credits. Any
department can cover silicon, AI, algorithms, embedded systems or robotics.
Choose one Cover Story per issue. Keep the production status at `prototype`
until the issue is approved and frozen. Release packaging still excludes 000.

Use user-supplied articles first. Otherwise write complete, sourced teaching
material and identify it as prototype content. A conceptual circuit may be
original and labeled conceptual; it must not pretend to be a photographed,
fabricated, or measured device.

## Source of decisions

- `AGENTS.md`: stable execution rules.
- This file: product scope and initial choices.
- `docs/DESIGN.md`: visual system, written after reviewing real sample pages.
- `docs/PRODUCTION.md`: production interfaces and verification expectations.
- `PLAN.md`: current pending work and blockers.
- Issue metadata/credits: the actual content and sources of one issue.

The repository does not need a fixed GPT model ID or a model API integration.
Select an available GPT model in the Agent client. The useful capabilities are
file editing, terminal execution, relevant source access, and image inspection.
