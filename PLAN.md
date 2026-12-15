# Blit — active implementation plan

Status: bootstrap package prepared; no magazine build has been performed.

Keep only pending work and current blockers here. Remove completed items from
this active list; preserve evidence in commits, review notes, or release notes.

## M0 — establish a working local publication build

- [ ] Inspect the imported starter, Git state, tools, and available source assets.
- [ ] Install or locate Typst 0.15.1 and verify the actual compiler version.
- [ ] Select the minimum font families and weights; verify redistribution,
      commit files and licenses, and fill `fonts/manifest.json` with real hashes.
- [ ] Create a minimal Chinese/Latin/code specimen and a small cross-platform
      `scripts/build.py` that reads `.typst-version` and uses fixed fonts.
- [ ] Verify actual PDF and page-image output; document the working command.

Use `--draft` for these incomplete specimens; report expected-page mismatch
but keep missing-input and compile failures visible.

Acceptance: a fresh working environment with documented prerequisites can
produce and visually inspect the specimen; missing inputs fail clearly.

## M1 — establish Blit's visual direction with real pages

- [ ] Read any supplied references locally; document what was actually inspected.
- [ ] Write a concise `docs/DESIGN.md`: page size, grid, typography, colors,
      image treatment, caption/step/code styles, and reading-order rules.
- [ ] Design a Blit cover and a genuine facing-page tutorial sample using
      complete Chinese prose, a technical diagram, and readable code.
- [ ] Render and refine until hierarchy, density, and technical detail work.

Acceptance: editable pages and previews demonstrate the intended magazine
quality; decisions are tied to the rendered result, not a list of adjectives.

## M2 — finish Issue 000, the eight-page prototype

- [ ] Page 1: cover, clearly identified as a prototype.
- [ ] Page 2: contents, editorial note, and masthead information.
- [ ] Page 3: a sourced project/tool explainer or resource page.
- [ ] Pages 4–5: an open-silicon feature spread with readable Chinese long-form text.
- [ ] Pages 6–7: an electronics tutorial spread with steps, code, and precise graphics.
- [ ] Page 8: community/back-cover treatment plus production credits and license notice.
- [ ] Complete author, article, asset, example, and credit metadata with real records.
- [ ] Review all eight rendered pages, spreads 4–5 and 6–7, and technical close-ups.
- [ ] Deliver PDF, page PNGs, source, and a truthful review note.

Run the final build in strict/default mode, enforcing the eight-page count.

Acceptance: exactly eight intentional pages; no unreadable filler, false news,
unresolved publication assets, lost technical conditions, or unreviewed pages.
If assets remain unavailable, use original conceptual teaching graphics and
label them; do not claim real board photography or measured results.

## M3 — extract the reusable publishing workflow

- [ ] Extract only components actually reused by the approved prototype.
- [ ] Rebuild the prototype and check that the refactor preserves its appearance.
- [ ] Replace one article with a longer complete article and one image with a
      different aspect ratio in a temporary working copy or experiment entry;
      evaluate reflow, then restore/preserve the approved eight-page baseline.
- [ ] Add the minimal GitHub Actions build, using the local build entry point.
- [ ] Preserve PDF, page previews, and build metadata as review artifacts.
- [ ] Document Release packaging and source/asset/version attribution.

Acceptance: template changes and content changes are independently manageable;
the same build works locally and in CI; tests target actual observed risks.

## M4 — prepare the first regular issue

- [ ] Define Issue 001's editorial theme, complete article list, authors,
      sources, and realistic page allocation.
- [ ] Replace prototype teaching demonstrations with accepted issue content.
- [ ] Complete technical, editorial, visual, and asset-license review.
- [ ] Prepare a versioned release package from an identified source revision.
- [ ] Publish according to the user's authorization and record revision notes.

Acceptance: publication claims and credits are verified; issue PDF and source
revision correspond; publication status is explicit.

## Current blockers

- No implementation blockers have been established yet. Fonts, the exact page
  size, and publication assets are implementation decisions still to be made.
- The reference PDF is not included in this public starter. If unavailable to
  a later Agent, proceed from `docs/PROJECT.md` and state the reference-review gap.
