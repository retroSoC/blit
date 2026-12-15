# Production specification

This is an implementation specification, not a record of a completed build.
Update it when actual commands are implemented and verified.

## 1. Repository conventions

| Path | Role |
| --- | --- |
| `templates/theme.typ` | Shared dimensions, grid, type, colors, running elements |
| `templates/components.typ` | Recurring blocks extracted from working pages |
| `issues/000/main.typ` | Prototype assembly entry point, to be implemented |
| `issues/000/articles/` | Authoritative article source |
| `issues/000/assets/` | Assets used by this issue |
| `issues/000/issue.json` | Issue ID, status, article order, intended page count |
| `issues/000/credits.json` | Per-issue asset records |
| `examples/` | Executable teaching code, normally MIT |
| `assets/` | Truly shared original assets and their credits |
| `fonts/` | Fixed font files, original license notices, and manifest |
| `scripts/build.py` | Small cross-platform build entry point, to be implemented |
| `build/000/` | Generated PDF, page PNGs, and build report; ignored |

Do not create empty abstractions simply to fill this table. Create each file
when its role is implemented. A local Typst project does not need a package
`typst.toml` unless it actually becomes a distributed Typst package.

## 2. Proposed public build interface

From the repository root:

```bash
python scripts/build.py 000
```

On a platform with only `python3`, use `python3 scripts/build.py 000`.

For incomplete M0/M1 design specimens, implement the small `--draft` option:

```bash
python scripts/build.py 000 --draft
```

Draft mode reports a mismatch with `expected_pages` without failing solely on
that mismatch. It must not suppress missing inputs, font errors, or compilation
failures. The default command, M2 final acceptance, and CI require the declared
eight-page count. Do not change `expected_pages` simply to pass an incomplete
prototype build.

The script should:

1. Read `.typst-version`, verify the actual compiler, and fail on a mismatch.
2. Read the issue metadata and font manifest; validate required input files.
3. Verify recorded font checksums; preserve their supplied licenses.
4. Create output directories without deleting source files.
5. Build a PDF and per-page PNGs using identical source/font/version inputs.
6. Check that expected outputs exist; check prototype page count when declared.
7. Write `build-info.json` with the compiler, font inputs, source revision,
   dirty/unversioned state, timestamp policy, command results, and warnings.

Keep this script small. It does not need a plugin system or a custom task graph.
Prefer the standard library; add a pinned dependency only when a real feature
such as a contact-sheet renderer requires it.

## 3. Verified Typst CLI forms

The following forms match Typst 0.15.1. They require real source/font inputs
and existing output directories; the starter itself has not run them.

```bash
typst compile --root . --font-path fonts --ignore-system-fonts issues/000/main.typ build/000/blit-000.pdf
typst compile --root . --font-path fonts --ignore-system-fonts --ppi 120 issues/000/main.typ 'build/000/pages/page-{0p}.png'
typst watch --root . --font-path fonts --ignore-system-fonts issues/000/main.typ build/000/blit-000.pdf
typst fonts --font-path fonts --ignore-system-fonts
```

The PNG output name includes `{0p}` so a multi-page document produces separate,
sorted files. Typst controls zero-padding; do not assume it always uses exactly
two digits. Use 120 PPI for normal review previews and increase it for small
labels or dense diagrams. Preview PPI is not an instruction to downsample the
PDF or a print-production image requirement.

`--font-path fonts` adds a font search path. Pair it with
`--ignore-system-fonts` to avoid depending on host fonts. Fonts embedded in the
Typst binary may still be available; their inputs are tied to the fixed binary.
Specify chosen families in the theme and record any embedded-font use.

Typst supports `--creation-timestamp <UNIX_TIMESTAMP>` and `SOURCE_DATE_EPOCH`.
The build script can use the source commit timestamp or an explicitly supplied
release value for both outputs. The magazine's displayed publication date
comes from issue metadata, not the system's current date. Report dirty or
unversioned sources honestly. A pinned compiler alone does not prove byte-for-
byte reproducibility; only claim the level actually verified.

## 4. Inputs and attribution

Each asset record should contain:

| Field | Meaning |
| --- | --- |
| `id` | Stable identifier within the issue |
| `path` | Repository-relative asset path |
| `title` | Human-readable title |
| `creator` | Actual author/creator or rights holder |
| `source_url` | Original source; null is allowed for unpublished original work |
| `license` | SPDX identifier where applicable, or an explicit permission reference |
| `license_url` | Applicable license or public permission link |
| `modifications` | Cropping, redrawing, translation, etc. |
| `credit_text` | Attribution used in the published issue |
| `used_in` | Issue/article identifier(s) |
| `rights_status` | `cleared`, `pending`, or `excluded` |

The simple initial credit file contains a `schema_version` and `assets` array.
Empty manifests mean no assets have been registered, not that a future issue
has passed rights review. Pending/excluded material must not be shipped in a
public release. Private permission evidence is kept outside the public repo.

Keep figure data and code where practical. A diagram or plot made from real
data should retain its input, units, transformations, source, and generation
method. Mark illustrative data near the figure.

## 5. Necessary review

Machine checks should cover actual build failures, missing inputs, recorded
font versions/hashes, expected outputs, and a declared prototype page count.
Use article/figure lists to check that essential content survived composition.

Visual review should inspect the cover, all newly created pages, affected
spreads, and small technical labels. Look for clipped text, overlapping blocks,
awkward title breaks, mistaken image crops, unreadable code, detached captions,
bad reading order, and unexpected blank pages.

A compiler exit code cannot replace visual inspection. A model's visual
inspection cannot replace human technical/editorial responsibility. Report
the pages and checks actually reviewed, not a blanket unsupported "all passed".

Run M3 long-copy/aspect-ratio experiments in a temporary working copy or a
clearly separated experiment entry point. Record the results, then preserve
or restore the approved Issue 000 articles, metadata, and eight-page baseline.
An experiment may use draft mode; the accepted baseline must pass strict mode.

## 6. Minimal CI, after the local build works

Enable `.github/workflows/build.yml` at milestone M3 using
[ci-build.example.yml](ci-build.example.yml) as a starting point. It is stored
under `docs/` intentionally and does not run in this starter.

- Run on PRs, pushes to main, and manual dispatch.
- Use the same build entry point as local work.
- Read `.typst-version` rather than maintaining a second compiler version.
- Use read-only repository permissions for build/review work.
- Upload PDF, page previews, and build metadata as short-lived artifacts.
- Do not call GPT from CI merely to compile a document.

The sample action SHAs were checked on 2026-12-15. They are reproducibility
inputs, not promises to remain the recommended versions forever. Update them
in focused changes with actual build verification.

## 7. Release

Issue 000 is a prototype. A regular publication starts at Issue 001. A suitable
regular release tag is `issue-001-v1.0.0`; a correction can become
`issue-001-v1.0.1` with an explanation of the changes.

Prepare the PDF, source-revision reference, credits, and release notes from an
identified, reviewed commit. Keep old versions accessible. Publish according
to the user's authorization; a build artifact is not automatically a release.

CI artifacts have retention limits and are for review. Use Releases for reader
downloads. Ordinary generated PDFs/PNGs do not belong in Git history. A small
deliberately selected cover preview may be kept in the repository if useful.

## 8. Keep the initial scope small

The first working system needs one repository, one source format, one build
entry point, and one build workflow. Add package publishing, a website, a
Markdown conversion pipeline, Git LFS, exhaustive visual regression tests, or
an Agent orchestration layer only after a concrete need is demonstrated.
