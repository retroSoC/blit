# Editing a Blit section

Pick a form of reporting first. The subject travels with the story. For example,
a pathfinding algorithm can lead a lesson, a tool walkthrough or a long read.
The template controls how a reader approaches it.

## Founders

The profile, chip wall and milestone stories share one index row. The profile
opens on 8 and the second link jumps to the [timeline](../issues/000/milestones.json)
on 12. Match the [story columns](../issues/000/articles/ecos-milestones.typ)
to publication order. Use the [notebook components](../templates/sections/milestones.typ)
for paper, handwritten dates and the progress marks.

## In Brief

Use the [news desk guide](IN-BRIEF.md) for the LinkedIn and X watchlist,
source checks, original reporting and illustrated spreads. The [Issue 000
selection](reviews/In-Brief-000.md) records the eight stories and the leads held for later issues.

## Project Spotlight

The [ECOS opening pair](../issues/000/articles/ecos-projects.typ) on 42–43
introduces six projects. The diagram links each student, tool, process or
service example to the corresponding story. Keep all six returns to 43.
[ECOS Chip Compiler](../issues/000/articles/ecc.typ) begins on page 44 and runs through 55.
Keep the GCD walkthrough and the architecture chapter under the same byline.
[ECOS Studio](../issues/000/articles/studio.typ) follows on pages 56–61. Its screenshots and replay frames show the product workflow. The separate ECC run has its own evidence.
[ECOS Factory](../issues/000/articles/factory.typ) covers the shuttle board, IP catalog, memory compilers, templates, order preview and historical silicon on pages 62–71.
The indexed [R1 manuscript](../issues/000/articles/retrosoc/main.typ)
occupies pages 74–109, following the [ICsprout PDK](../issues/000/articles/ics55.typ) on 72–73. It is a special
feature outside the eight recurring departments. Its [template](../templates/sections/spotlight.typ)
provides the page treatment and proportional crops. The article owns
its selectors, panel boundaries and complete figure references.
Maintain the original planning conditions when enlarging a detail. The
[full plates](../issues/000/articles/retrosoc/plates.typ) follow figure order.

[One Student One Chip](../issues/000/articles/osoc.typ) closes the ECOS group
on pages 110–115. Use one directory entry per project.
Edit the seven stages in [osoc.json](../issues/000/osoc.json).

The [Open Silicon World Tour](../issues/000/articles/tour) spans 116–229.
The poster links to the map on 117. Each marker opens its city profile.
The fourteen profiles share a skyline opener and each tell an independent story.
The printed page number, title and city on page 3 form one text link per
project. Keep the six ECOS projects on page 2 and the R1 chapter shortcuts on page 74.

## Working examples

The eight regular departments pair a linked poster with an illustrated
editorial note. The first article starts on the next left page. Each title and start
remain the source for the cover, main index, chapter links and cross-references.

| Treatment | Opening | Story | Manuscript | What to carry into another topic |
| --- | --- | --- | --- | --- |
| [In Brief](../templates/sections/briefs.typ) | 26–27 | 28–31 | [Roundup](../issues/000/articles/briefs.typ) | Pair one illustrated feature with three dispatches on each spread. Label every date, link to the primary record and identify teaching diagrams. |
| [Cover Story](../templates/sections/feature.typ) | 32–33 | 34–41 | [Inside the Chip](../issues/000/articles/layout.typ) | Pair an Anton headline with a close photograph. Give the facing page to a complete object. Return to the same image with enlarged regions and explicitly distinguish observed features from proposed functions. |
| [Classroom](../templates/sections/classroom.typ) | 230–231 | 232–242 | [City preview](../issues/000/articles/physical-design.typ) and [A*](../issues/000/articles/classroom.typ) | Give the lesson a number, a goal and prerequisites. Follow the initial picture with a worked example, a series of frames and an exercise. Use `lesson` for continuation headings and `task` for prompts. |
| [Tool Bench](../templates/sections/tools.typ) | 243–244 | 245–250 | [From RTL to GDS](../issues/000/articles/tools.typ) | A dark overview establishes the stages. On light pages use `tool` to pair a tool with a file, then `takeaway` for the result or caveat. Distinguish local output from upstream instructions. |
| [Deep Dive](../templates/sections/deep-dive.typ) | 251–252 | 253–258 | [Verification harness](../issues/000/articles/deep-dive.typ) | Start with a question and a system diagram on navy. Use `chapter` for the argument, `band` for a definition or reproduction note. Show a failure and the limit of the evidence. |
| [Workshop](../templates/sections/workshop.typ) | 259–260 | 261–266 | [LED lab](../issues/000/articles/blink.typ) | Put the object and `kit` on the first page. Use `instruction` for ordered steps and lettered captions for nearby images. Keep the listing with its step. End with observations and troubleshooting. |
| [Hardware Tour](../templates/sections/hardware.typ) | 267–268 | 269–276 | [ECOS and Pico](../issues/000/articles/hardware.typ) | Show the full product before a numbered `key`. Use `heading` above the internal map and interface guide. Keep all signals and claims tied to a named board revision. |
| [Community Builds](../templates/sections/community.typ) | 277–278 | 279–284 | [Robots](../issues/000/articles/community.typ) | Reserve a tall photograph for the lead. Pair two `maker` entries with contrasting illustrations. Distinguish public profiles, contributed reports and interviews. |

### A shared Classroom opening

Give both articles the same `toc_group` and attach the only `opener` to
the first article. Its poster lists both titles. The optional `byline_offset`
selects the profile page within an article. The A* lesson carries a single
`prelude` before its six body pages. Budget that leaf separately. Subsequent
spreads start on odd physical pages in this edition. Use the
[paired reader](PRODUCTION.md#classroom-readers) to inspect them.

## Change a story

1. Change its record in [issue.json](../issues/000/issue.json). Use a stable
   `id` for references. For regular sections select a `template` from the eight filenames and
   give the department a printed `section`. Supply one or more `topics`,
   the `title`, a concise contents `deck`, a registered `author` and the
   path to the only manuscript. Record the [editorial state](PRODUCTION.md#editorial-records)
   and the supporting evidence as review proceeds. An entry with `in_toc` set to true gets a
   numbered, linked row. The cover story also receives a hero link.
2. Set `page` to the body start and `pages` to the body length. A regular
   department has a separate `opener` object with `pages` set to 2, a unique
   Typst `file`, a 30–50 word English `note` and the `art` credit IDs. Count the
   pair immediately before the first article in that department. Keep both special features independent.
   Plan contiguous facing pairs between the two-page index and the
   closing credits. Insert a complete pair and advance all later starts
   by two for a longer edit. Update `expected_pages` to the reviewed total.
   Keep experiments in disposable copies.
3. Set `break_after` to the number of words in the first display line
   where a title is split. Look at both lines at final size. For the cover
   story also update the cover record and inspect its hand-fitted teasers.
   Keep all cover promises accurate. The current contents have fourteen groups including the letter, directory, founders, spotlight, annual guide and credits.
   The R1 bookmarks and in-article links use offsets inside that article.
4. Replace the article text and its artwork. Keep figure-specific coordinates
   in the issue. Use `page-ref` with a zero-based offset from the referenced
   article for printed cross-references. The lab declares `listing_offset`
   and `trace_offset` so moving the article also moves its PDF checks.
5. Add primary links, the access date and article IDs to the sources.
   Register the art in [credits.json](../issues/000/credits.json), including
   original names, permissions for both the repository and PDF, changes
   and attribution. Make the credited work easy to identify on the page.
   For web photos and other public third-party assets, link the source on
   every page of use. Follow the [download workflow](PRODUCTION.md#public-third-party-assets)
   and keep the files out of Git history. Update the colophon and retire
   unused records.
6. Run the [public checks](PRODUCTION.md#5-verification-and-review).
   Review every affected spread, including the next opening. Check the
   first and final sentences, figure sequence and all link destinations.

The current short departments take about 350–650 words and the longer
ones roughly 700–1,300. These are planning ranges. Fit a different story
by changing the composition or allocation. Preserve technical conditions.

## A minimal opener

The entry below illustrates the existing Classroom pattern. The surrounding
article supplies the text, art and section-specific helpers. The same
`department` function supplies the running elements on continuation pages.

```typ
#import "../layout.typ": *
#let a = item("classroom")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)

#leaf[
  #opener(a)
  #intro[What is the cheapest route home?]
]
#pagebreak(weak: true)
#leaf[
  #lesson([A worked example])
]
```

For a replacement within the same form, keep the entry point, change
the metadata and manuscript, and supply the appropriate local art. To
switch forms, adopt the target article's helper calls and opening treatment.
The eight treatments share the theme and components. The workflows do
not interpret a generic block schema.

## Picture decisions

- Use the full width for 16:9 diagrams, a column for 4:3 or 3:2 photographs
  and the complete square for maps with meaningful edges.
- For a 2:3 portrait check the subject's head, hands and feet. Use
  transparent vector objects where the paper color is part of the image.
- Limit clipping to deliberate image windows. Scale the source in both axes
  using its real aspect ratio. Recalculate the window for every new image.
  Inspect from the original as well as at reading size.
- Keep identifiers off the component, its printed name and essential pins.
  Check connector orientation on both sides of a board.
- Mark concepts, simulated values and measured results at the figure.
  A generated scene, if used in a future edit, needs an adjacent label and
  its own provenance. Never infer electrical connections from invented art.

## Repeat an edit

Run `python scripts/layout_stress.py --rehearsal --json`. The [replacement](../tests/fixtures/reflow/feature.typ)
uses the first four Cover Story pages for a different question and a landscape drawing.
The [extension](../tests/fixtures/reflow/extension.typ) adds a paper exercise.
Check the two independent views of X and Y on page 35 and the new spread
on pages 38–39. Look for the lab on page 263, the listing on 265,
the trace on 266, profiles on 289–300 and the masthead reference on 317. Preserve these results
locally and keep the regular issue inputs unchanged.
