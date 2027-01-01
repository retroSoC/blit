# Production specification

Use the [original prototype review](../issues/000/REVIEW.md) for historical
context, the [accepted 32-page section review](reviews/Sections-32.md)
and the [36-page insert review](reviews/Profiles-36.md) for prior editions.
The [R1 review](reviews/2026-12-18-retrosoc.md) covers the earlier 72-page proof.
The [96-page review](reviews/Inaugural-96.md) records the accepted baseline.
Use the [commercial profile review](reviews/Commercial-profiles-100.md)
for the 100-page proof. The [founders review](reviews/Founders-102.md)
covers the earlier 102-page edition. See [The Chip Wall](reviews/Chip-wall-104.md)
for the 104-page proof and [Blit Picks](reviews/Blit-Picks-120.md)
for the 120-page proof. The [directory review](reviews/Team-Contributors-122.md)
covers the 122-page proof. The [Espressif review](reviews/Espressif-128.md)
records the 128-page proof. See the [In Brief selection](reviews/In-Brief-000.md)
for the 130-page editorial proof. The [Project Spotlight record](reviews/Project-Spotlight-132.md)
covers the 132-page proof. See [Section openings](reviews/Section-Openers-148.md) for the 148-page edition.
The [milestone insert](reviews/ECOS-Milestones-162.md) records the 162-page edition.
The [Classroom series](reviews/Classroom-167.md) brought the issue to 167 pages.
[One Student One Chip](reviews/OSOC-173.md) follows R1 in the 173-page edition.
The [ECC feature](reviews/ECC-185.md) opens the 185-page edition’s four-story Project Spotlight.
[ECOS Studio and Factory](reviews/Studio-Factory-197.md) follow ECC in the 197-page proof.
The [IP Library tour](reviews/Factory-IP-201.md) extends Factory in the 201-page edition.
The [ECOS opening pair](reviews/ECOS-Official-203.md) brought the issue to 203 pages.
The [original World Tour](reviews/World-Tour-235.md) added four profiles.
The [six-stop edition](reviews/World-Tour-251.md) added OpenHW and lowRISC.
The [fourteen-stop edition](reviews/World-Tour-315.md) follows a westward route to Cairo.
Check the actual Actions run for a revision.

## 1. Repository conventions

| Path | Role |
| --- | --- |
| `templates/theme.typ` | Shared dimensions, grid, type, colors, running elements |
| `templates/components.typ` | Recurring blocks extracted from working pages |
| `issues/000/main.typ` | Issue assembly entry point |
| `issues/000/articles/` | Authoritative article source |
| `issues/000/assets/` | Assets used by this issue |
| `issues/000/issue.json` | Issue ID, status, article order, intended page count |
| `issues/000/credits.json` | Per-issue asset records |
| `examples/` | Executable teaching code, normally MIT |
| `assets/` | Truly shared original assets and their credits |
| `fonts/` | Fixed font files, original license notices, and manifest |
| `scripts/build.py` | Small cross-platform build entry point |
| `build/000/` | Generated PDF, page PNGs, and build report; ignored |

Do not create empty abstractions simply to fill this table. Create each file
when its role is implemented. A local Typst project does not need a package
`typst.toml` unless it actually becomes a distributed Typst package.

## 2. Local build interface

Use Python 3.11+ with the pinned dependencies in `requirements.txt`. Provide
Typst via `TYPST` (executable path), PATH or `.local/bin/`, in that order.
The build also accepts project-local Python packages in `.local/deps/`.
Run from the repository root.

```bash
python scripts/fetch_assets.py 000
python scripts/build.py 000
```

On a platform with only `python3`, use `python3 scripts/build.py 000`.

Run `python scripts/doctor.py` to check the environment. Git is optional
for building an archive. Missing PDF tools or simulators are reported
separately. Every engineering command supports `--json`. Exit 0 means
success, 1 means a failed check, and 2 indicates invalid CLI usage.

For an incomplete specimen, use the draft option.

```bash
python scripts/build.py 000 --draft
```

Draft mode reports a mismatch with `expected_pages` without failing solely on
that mismatch. It must not suppress missing inputs, font errors, or compilation
failures. The default command and final acceptance require the declared
317-page budget. Do not change `expected_pages` simply to pass an incomplete
prototype build.

The build performs the following checks and exports.

1. Read `.typst-version`, verify the actual compiler, and fail on a mismatch.
2. Read the issue metadata and font manifest; validate required input files.
3. Verify recorded font checksums; preserve their supplied licenses.
4. Create output directories without deleting source files.
5. Build a PDF and per-page PNGs using identical source/font/version inputs.
6. Check that expected outputs exist; check prototype page count when declared.
7. Write `build-info.json` with the compiler, font inputs, source revision,
   dirty/unversioned state, timestamp policy, command results, and warnings.

pypdf counts physical PDF pages. Pillow assembles the overview and even–odd
spreads from the new 120 PPI PNGs. Staging keeps stale pages out of the count.
Single-page PNGs use the digit count of the actual page total. This edition
runs from `page-001.png` to `page-317.png`. Facing pairs use a minimum of
two digits, from `02-03.png` to `316-317.png`. Folios retain their natural
two-digit minimum. The script compares PDF and PNG input hashes and rejects
private inputs in a default build. A manifest records the hash of every
managed output. Readers must check these hashes and the exit status.

Pass `--out-dir build/000/runs/<task>` for isolated work, or use
`build/000/private/<task>` with the private flag. Paths must stay inside
their edition. Avoid links, parent traversal and reserved subdirectories.
A writer lock serializes promotion. If a file is busy, the builder rolls
back managed files and reports exit 3 with the requested directory and
a complete alternative under `runs/`. Read the reported path or rerun
after closing the viewer. Never use an old proof to validate a new run.

The default Issue 000 build reads four ECOS cover images, 21 founders layouts,
the ECOS logo, 25 milestone images, six ECC plots, twelve Studio images, 23 Factory views, two ICsprout JPEGs, 38 R1 vectors and six OSOC images from the first-party
caches. Keep the editable robot drawing on
the cover and the original photograph in the Community Builds feature.
The board and pixel greeting also appear in the editorial material. The
optional `--private-cover` proof substitutes the local source at
`references/private/000/ecos/ecos-die.png` for the public die. Keep the
result in `build/000/private/`.

The disposable 999 rehearsal and 123 release exercise retain the published
000 tags and source links. Their copied records must match the original
release pins exactly apart from the local cache path.
The compiler never downloads images. Never upload the parent tree recursively.

For original photos and large exports, follow the [first-party workflow](ASSETS.md).
The same fetch command accepts pinned blit-assets records. Use
`python scripts/fetch_assets.py 000 --check` for a read-only audit.
Keep the ignored `first-party/` directories separate from upstream `web/`
files. CI checks new blobs and runs a local [998 exercise](ASSETS.md#issue-998-trial).
The optional public check needs two separately approved test releases.

### Local history cleanup

In a checkout with an existing Issue 000 build, enable retention once with
`python -c "from pathlib import Path; Path('build/000/.auto-clean').touch(exist_ok=False)"`.
Remove that marker to disable cleanup. Its modification time sets the start
of the policy. Older batches stay untouched. A successful warning-free
default `python scripts/build.py 000` runs cleanup locally. CI, drafts,
private proofs and custom output builds do not trigger it.

Preview with `python scripts/cleanup.py --json`. Add `--apply` to run it
immediately. Put a `.keep` file in any batch directory before it expires,
for example `build/000/runs/editor-check/.keep`. Pin any batch needed for
an outstanding review, audit or recovery. Reports can refer to expired
renderings. Exact recovery of a dirty working copy is not guaranteed.

Keep seven days and at least the newest two reports in each category
(runs, delivery, comparisons, synthetic stress tests and editorial
rehearsals). Only complete batches with matching output hashes qualify.
Cleanup permanently removes generated PDFs, page PNGs, managed spreads
and build overviews. It leaves manifests, reports, review excerpts,
difference images, the default proof, private work and sources in place.
See `build/000/cleanup.jsonl` for local removal records. Interrupted
cleanup can leave partial batches. Inspect skipped batches manually.

### Editorial directory

The two-page [directory](../issues/000/people.json) follows the letter. Its
entries hold the personal bylines for ten articles. Each article selects
an editor by ID. Directory membership alone grants no technical review credit. Keep the
fictional profiles clearly marked and replace them before a publication freeze.
After a verified public build, run `python scripts/people_review.py --json`
with the same optional `--out-dir`. It writes `review/team-contributors.pdf`,
`review/06-07-300ppi.png` and `review/people-verification.json`. Review
the profile links and the internal jump in both the issue and the excerpt.

Only the exact editor avatar URL in [the asset checks](../scripts/asset_records.py)
is approved on the GitHub avatar host. The downloadable photograph stays
under the ignored people cache. A changed profile picture must fail its
original SHA-256 check. Preserve the checked copy in the issue backup and
restore it with `--offline --cache` if the upstream image changes. Never
silently refresh it. Seven profiles use the same verified JPEG as
the directory. Link the portrait, name and visible handle. Keep the other
two editors’ initials unlinked. Their use for final publication requires
each editor’s approval.
The ten fictional portraits are original 32 × 32 SVG illustrations.

A signed article uses its `author` field to select an editor from
`people.json`. The editor’s `bylines` map keys each introduction by story ID.
Count the name, role and organization in the 38–45 words for a first appearance
or 20–30 for a later one. Keep the approval state separate from the byline.
The ten sample contributors cannot sign articles.

Run `python scripts/author_review.py --json` after strict verification. It
uses Poppler and accepts the same optional `--out-dir`. Under `review/` it
writes `article-authors.pdf`, `authors-overview.png`, `author-profiles.json`,
`author-verification.json` and the directory and ten profiles at 300 ppi.
The sample keeps external sources and printed issue folios. Follow article
links to other pages in the full issue. These extras stay outside the CI package.

### Classroom readers

After strict verification run `python -B scripts/classroom_review.py --json`.
The optional `--out-dir` selects the verified build. Under `review/` the tool
writes `building-a-city-in-miniature.pdf`, `astar-map-and-lesson.pdf` and
`classroom-complete.pdf` with local destinations. It also writes `blit-000-facing.pdf`
and a verification record. Open the latter PDF in single-page mode.
Its 160 sheets preserve all 317 original page streams, links, bookmarks and notices.
The covers and the route map appear individually. The default PDF and PNG
previews use consecutive physical numbering, so ordinary two-up viewers
pair the map with the first lesson page. Use the facing reader for layout review.

### Founders

The founders group has one contents row and bookmarks at 8, 10 and 12.
The profile and gallery span 8–11. The timeline and reports span 12–25.
The [first four layouts](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.2)
remain pinned. The [next batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.3)
supplies the other 17 plates and the mark. All 21 plates appear once on
the wall. The opening pair also features S02, C03, E02 and E07.
Keep the three ordered collections in the issue record.

After verification run `python scripts/team_review.py --json`. Pass the same
`--out-dir` for an isolated public build. The tool checks locators,
native image data, logo colors, internal links and sources. It writes
`review/ecos-team.pdf`, two 300 ppi spreads and
`review/ecos-team-verification.json`. The version 2 report maps each spread
filename to its SHA-256 and lists the 21 unique plate codes and use sites.
These local files stay outside the CI package.

The [milestone index](../issues/000/milestones.json) holds each post date, title,
source and visual IDs. Confirm that the dates and story links follow the
five alternating runs. The publication date of the first post defines the
founding date for this account. The last report is a preview.

After a strict build run `python scripts/milestones_review.py --json` with
Poppler available. Pass the same `--out-dir` for an isolated proof. Under
`review/` it creates `ecos-milestones.pdf`, `ecos-team-complete.pdf`,
`timeline-300ppi.png`, seven spreads, `milestones-sources.json` and
`milestones-verification.json`. Both excerpts keep printed issue folios and
remap the internal links and bookmarks to their own pages.

### Section opening sample

Use `python scripts/openers_review.py --json` on a verified public proof.
Pass the same `--out-dir` for an isolated run. The command writes
`section-openers.pdf`, `openers-overview.png`, eight 300 ppi spreads and
`openers-verification.json` under the proof’s `review/` directory. The
16-page sample starts with the left side of a spread, retains printed
magazine folios and external credits, and has eight local bookmarks. The
full magazine keeps the links from each poster to its article. These
optional files stay outside the CI review package.

### Project Spotlight

The [ECOS poster and interactive map](../issues/000/articles/ecos-projects.typ)
occupy 42–43. The first official story carries the two-page `project_guide`
record. Its own budget excludes these pages. Keep the guide distinct from
the eight department openings and the standalone A* map on 236.
The group link on page 2 and Next on 41 open the poster. Test all six map
links and all six return links in the full proof and the 188-page reader.
Retain the printed folios in individual articles and omit destinations
outside the extracted range.

[ECOS Chip Compiler](../issues/000/articles/ecc.typ) on 44–55,
[ECOS Studio](../issues/000/articles/studio.typ) on 56–61,
[ECOS Factory](../issues/000/articles/factory.typ) on 62–71,
the [ICsprout article](../issues/000/articles/ics55.typ) on pages 72–73,
R1 on pages 74–109 and [One Student One Chip](../issues/000/articles/osoc.typ) on pages 110–115 share the `projects` contents group. Keep each entry
clickable. The single-entry index has 13 destinations on page 2 and 24 on page 3.
Keep all six chapter bookmarks anchored to the start of R1.
Both ICsprout JPEGs come from the [approved batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.4).
Keep the complete files in the first-party cache. Their visible credits
point to the original post. Preserve the images in full, including all type.

The default public build includes the 36-page [R1 article](../issues/000/articles/retrosoc/main.typ).
The [figure index](../issues/000/articles/retrosoc/spotlight.json) records
upstream drawing functions, input hashes, dimensions and uses. The issue
credits supply the 38 download identities, rights, hashes and cache paths.
Use the ordinary fetch command. A clean checkout requires no earlier local
proof or retroSoC source checkout.

After the strict build run `python scripts/spotlight_review.py --json`.
It checks the embedded PDK image bytes and credit links, R1 chapter bookmarks,
figure sources and every R1 page for raster images. Only the pinned 460 × 460
JPEG can appear in the first leaf’s author strip. Verify its digest, size,
placement and links. All technical figures, the other 35 leaves and the
38 separate plates remain vector-only. Find
`ics55-pdk.pdf`, `project-spotlight.pdf`, `open-silicon-world-tour.pdf`, `one-student-one-chip.pdf`, `retrosoc-feature.pdf`,
`retrosoc-plates.pdf` and two JSON records under `build/000/review/`. Regenerate
them after rebuilding. These optional files are outside the CI allowlist.
See [technical review](reviews/2026-12-18-retrosoc.md).

After the Classroom export, run `python scripts/ecc_review.py --json`.
It compares the six GCD plots with the decoded PDF samples, checks their
effective resolution, validates the two chapter links and writes
`ecos-chip-compiler.pdf`, six 300 ppi spreads, `ecc-overview.png` and
`ecc-verification.json` in the same review directory. The release pins
describe the figures. Building the magazine requires no EDA tools or private run directory.

Run `python scripts/studio_review.py --json` after the Classroom export.
The reader preserves the six original pages and their internal navigation.
The tool checks all twelve source images against their PDF samples.
It writes `ecos-studio.pdf`, `studio-plates.pdf`, `studio-overview.png`,
three 300 ppi spreads, `studio-images.json` and `studio-verification.json`.
The screen plates let readers enlarge interface labels. The video credit
opens the replay guide. The original recording stays private.

Run `python scripts/factory_review.py --json` after the Classroom export.
It checks all 23 ECOS views against the two public batches. Check the four animation frames, the IP Library links and the matched memory capacities. It writes
`ecos-factory.pdf`, `factory-plates.pdf`, `factory-overview.png`, five 300 ppi spreads,
`factory-images.json` and `factory-verification.json`. Inspect the dated board
and the link from Studio to Factory before the handoff to ICsprout.

Run `python scripts/osoc_review.py --json` after both the Classroom and Project Spotlight exports.
Use the same `--out-dir` for every step. The tool checks the six OSOC images against
the pinned files and checks destinations in the six-page and 188-page readers.
It writes `osoc-source-inventory.json`, `osoc-verification.json` and three 300 ppi
spread previews to `review/`. Keep the earlier PDK and R1 credit checks intact.

### Open Silicon World Tour

The [114-page tour](../issues/000/articles/tour/frontispiece.typ) follows OSOC on pages 116–229.
The World Tour heading on page 3 opens the poster. Its title leads to the
map, whose fourteen links follow the city order in issue.json.
Page 3 links fourteen rows to the matching city pages. Edit the order in
issue.json and the stories in [articles/tour](../issues/000/articles/tour).
The last handoff is to Classroom on 230. The Spotlight exporter creates
fourteen individual PDFs, the complete tour and the 188-page section reader.
Each excerpt retains the print folios and only the links within its scope.

The two original [vector plates](../issues/000/assets/atlas) use
[Natural Earth land polygons](https://www.naturalearthdata.com/downloads/110m-physical-vectors/110m-land/)
at 1:110m. The archived data source is
[ne_110m_land.zip](https://naturalearth.s3.amazonaws.com/110m_physical/ne_110m_land.zip)
with SHA-256 `1926c621afd6ac67c3f36639bb1236134a48d82226dc675d3e3df53d02d2a3de`.
The public-domain data archive stays outside Git. If the route changes,
update the artwork and each longitude/latitude pair in `route_point` together.
Check the link boxes against the visible SVG markers, including close pairs.

Keep the 166 pictures in the ignored tour/web cache. Retain the notices for
the original ISHI-KAI and OpenHW slides. Seven lowRISC JPEGs have two pinned
encodings with identical pixels. The newer slide figures use fixed document
digests, pages and named image objects. Validate the complete source before
extracting any object. Preserve a JPEG’s display orientation and use the
pinned Typst compiler to render the OpenFrame SVG with its original aspect
ratio. Recheck both source and output hashes after any upstream change.
Comparisons with the 235- and 251-page editions use their original routes.

### Public third-party assets

Apply the [third-party asset rules](../LICENSING.md#4-third-party-assets)
to web photos and other public third-party material regardless of file format.

1. Check rights and record the asset in `issues/<issue>/credits.json`. Use
   `source_url` for the page that identifies the work and its creator.
   Use `download_url` for the actual file retrieved by the script.
2. Run `python scripts/fetch_assets.py 000 --json` before the first build,
   test or comparison. Substitute the relevant issue number. The script
   verifies each download against its SHA-256 before installing it under
   `issues/<issue>/assets/<section>/web/`. Keep these files and derived
   copies out of Git history. Commit the records and reproducible scripts.
3. Show a visible credit linked to `source_url` next to each use in the
   PDF. Check every occurrence, including thumbnails, the cover and
   captions for figures based on third-party data.

The downloader accepts registered JPEG and PNG files from
`upload.wikimedia.org` and `raw.githubusercontent.com`, plus the editor portrait
listed above, one credited Jornal da USP photograph, the SpacemiT license notice and the specific product artwork below and the World Tour sources above.
Review any new origin or format before changing the allowlist.
Keep the HTTPS, 16 MiB, hash and no-redirect checks.

Reuse a matching cache offline. If a file fails verification, move it aside
and fetch again. If the upstream bytes changed, review the source, rights,
modifications and credits before updating a pin. Never substitute another asset
silently. The board detail has PNG bytes despite its upstream JPG suffix.
The PDF attaches the upstream Apache license and copyright notice unchanged.
The three site codes are local PNGs. Recheck their destinations after a site
change in both PDF and page previews.

Both CI jobs fetch before rendering. Comparison reuses matching inputs
in a temporary base archive. Older revisions with tracked inputs,
including the [32-page reference](https://github.com/retroSoC/blit/tree/f2844c83b951e374a01deaff90743cbfd9dfd880),
still build with their own tools. An archive of this revision needs the
fetch step. Preserve the old commits.

### In Brief photography and handout

Use the [university article and reproduction notice](https://jornal.usp.br/universidade/placa-de-programacao-desenvolvida-na-usp-com-tecnologia-nacional-pode-ter-aplicacao-industrial-e-educacional/)
for the MakerUSP photograph. Only its exact JPEG URL is allowed. Check
the 1200 × 630 pixels, byte count, digest and linked credit to Daniela
Gonçalves, USP Imagens and Jornal da USP. Leave the full scene intact.
The two SpacemiT documentation details on page 30 reuse annual guide
assets and keep the Apache notice.

Run `python scripts/briefs_review.py --json` after strict public verification.
Pass the same `--out-dir` as the build when reviewing a separate proof.
The tool writes `review/in-brief.pdf` and `review/in-brief-verification.json`.
The four-page PDF keeps the printed issue folios, news bookmark, chapter
timestamps, credits and Apache notice. The two board references open the
manufacturer guides in the excerpt. In the full issue they jump to 302 and
303. These local extracts stay outside the CI review package.

### Annual guide photographs

The 341 pinned public inputs include 15 annual photographs, six Espressif board images and the In Brief workshop photograph. An optional `views` map on a photograph in `credits.json` describes
local clips. Each record gives the coordinate width, view box, contour and
SHA-256. The opener also stores the reference axis, nominal body dimensions,
linked specification and placement. The original bitmap remains intact inside
each generated SVG. These files live beside the photos in ignored `web/`
folders. They are separate from the vector-only first-party release channel.

Run `python scripts/fetch_assets.py 000 --offline` to restore missing views from
the pinned photographs. The read-only `--check` mode requires the originals and
all 14 views. Move aside a damaged cache entry before restoring it. When a
source or contour changes, review the new bytes and update the corresponding
hash. Check the visible credits at every occurrence and the license texts
attached to the PDF.

After verification, run `python scripts/picks_review.py --json` to assemble
`review/riscv-picks-2026.pdf` and `review/picks-verification.json` under the
selected public output. It checks the paired pages, outline, internal targets,
external links and attached notices. The excerpt stays outside the CI package.

### Commercial profile artwork

[Issue credits](../issues/000/credits.json) record the editor-confirmed
permission for six specific third-party figures. The grant covers scripted
retrieval, public builds and CI, proportional layout and distribution in
the credited PDF. The source sites' general terms are distinct from this
permission. Keep the original rights and the source link by every figure.
Do not republish the files separately or put them in Git or blit-assets.

Only the six reviewed URLs on the two additional CDN hosts are eligible.
The [URL list](../scripts/asset_records.py) also checks the destination
and figure ID. The two SpacemiT package illustrations use WebP, the
XuanTie banner uses JPEG and its diagram uses PNG. The remaining two
URLs identify English product briefs. For each, verify `extract.pdf_sha256`
before opening the PDF, then check the third page, image object `/X1`
and native dimensions. Preserve every RGBA sample. Encode the PNG using
filter 0 and standard-library zlib at level 6 so the host Pillow encoder
does not change its hash. Validate the final `size_bytes`, `sha256`, type
and dimensions. Cache only the figure. An offline restore reads the same
verified PNG directly. No brief PDF is stored in the issue or review set.

The six Espressif board images use the existing GitHub download path.
Their [documentation license](https://github.com/espressif/esp-dev-kits/blob/558e2c3691bb8740c2ad486629e4beeaf096efc5/README.md#open-source-licensing)
covers the photographs and diagrams. Keep the originals in the ignored
web cache and retain CC BY-SA 4.0 on crops. Keep the linked attribution
beside each use, including both details on page 312. The two data paths
and three gesture prompts are original Blit vector artwork.

After a strict public build run `python scripts/profile_review.py --json`.
For an isolated proof pass the same `--out-dir` as the builder. The tool
writes `review/commercial-profiles.pdf` and `review/verification.json`
under that directory, outside the upload list. It verifies the twelve pages,
recommendation labels, credits, source URLs, native image dimensions,
bookmarks and both rights notices. Inspect the six spreads and scan
the three website codes from both the PDF and PNGs.

## 3. Typst CLI reference

The following commands are useful for layout debugging with existing output
directories. Use the Python entry point for timestamp, revision, dependency
and final page checks. Direct builds label the revision as a manual proof.

```bash
typst compile --root . --font-path fonts --ignore-system-fonts --ignore-embedded-fonts issues/000/main.typ build/000/blit-000.pdf
typst compile --root . --font-path fonts --ignore-system-fonts --ignore-embedded-fonts --ppi 120 issues/000/main.typ 'build/000/pages/page-{0p}.png'
typst watch --root . --font-path fonts --ignore-system-fonts --ignore-embedded-fonts issues/000/main.typ build/000/blit-000.pdf
typst fonts --font-path fonts --ignore-system-fonts --ignore-embedded-fonts
```

The PNG output name includes `{0p}` so a multi-page document produces separate,
sorted files. Typst controls zero-padding; do not assume it always uses exactly
two digits. Use 120 PPI for normal review previews and increase it for small
labels or dense diagrams. Preview PPI is not an instruction to downsample the
PDF or a print-production image requirement.

`--font-path fonts` adds a font search path. Pair it with
`--ignore-system-fonts --ignore-embedded-fonts` to restrict the inputs to the
nine verified TTF files.

Typst supports `--creation-timestamp <UNIX_TIMESTAMP>` and `SOURCE_DATE_EPOCH`.
Both compilations use an explicit `SOURCE_DATE_EPOCH` when supplied, followed
by the HEAD commit time or, without a commit, the issue's `prototype_epoch`
(2026-12-15 00:00 UTC for Issue 000). The magazine's displayed publication date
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
| `source_url` | Page linked in the credit, or null for unpublished original work |
| `download_url` | Direct HTTPS URL for each separately downloaded file |
| `accessed` | Date the external source was checked |
| `sha256` | Expected digest of the downloaded bytes |
| `repository_and_pdf` | Set to true only after checking both uses. The files still stay outside Git. |
| `license` | SPDX identifier where applicable, or an explicit permission reference |
| `license_url` | Applicable license or public permission link |
| `modifications` | Cropping, redrawing, translation, etc. |
| `credit_text` | Attribution used in the published issue |
| `used_in` | Issue/article identifier(s) |
| `rights_status` | `cleared`, `pending`, or `excluded` |

The simple initial credit file contains a `schema_version` and `assets` array.
Entries without an `edition` are shared. Entries with `public` or `private`
apply only to that build. Unidentified creators and licenses are null for
excluded local proof images. Their SHA-256 digests identify the supplied files.
Keep pending and excluded assets out of public releases. Private permission evidence is kept outside the public repo.

Keep original figure data and code where practical. For public third-party
data, preserve the download record, units, transformations and generation
method so the plot can be reproduced from the cache. Mark illustrative data
near the figure.

## 5. Verification and review

Run `python scripts/verify.py 000` after a strict build. Pass the same
edition and output path used for the build. The verifier checks live inputs
against the manifest, the PDF text and embedded fonts, page sizes, internal
links, registered source URLs and exact spread halves. It does not make
network requests. Treat repeated text as a review flag. The current English
edition checks source and extracted text for unexpected Han characters.
Original pixels in private proofs are excluded from that text check.

Use `python -m unittest discover -s tests` for fault injection in temporary
copies. Run `python scripts/check_examples.py 000` with Icarus Verilog and
vvp on PATH to verify the lab and compare the simulated trace. Use
`--base origin/main` for change-based testing with a known Git baseline.
The build itself needs neither an HDL simulator nor a network connection.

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

### Isolated reflow testing

Run `python scripts/layout_stress.py --json` for a strict Issue 000 control
and ten disposable draft cases. Synthetic paragraph growth, longer headings,
three graphic shapes, an unbroken code token, a longer caption and a page
insertion exercise the existing layout. No issue source is edited in place.
Exit 0 means the experiment completed. Inspect the flags and rendered pages
under the returned directory. A marker surviving extraction cannot prove
that the printed glyphs fit. The strict verifier also estimates the width
of each RTL line using the 8.6 pt font and the 80.6 mm usable panel.
Warnings prevent public staging. Reassess the measurement if that layout changes.

Keep stress outputs local. Review the expanded public proof with
[readers and an editor](READER-REVIEW.md). See the
[M3 acceptance notes](reviews/M3-acceptance.md) for the recorded findings.

### Editorial rehearsal

Run `python scripts/layout_stress.py --rehearsal --json`. Use the returned
report in `build/000/stress/<run>/`. Its source revision and dirty flag
identify the outer checkout. The strict builds inside the temporary copies
display an unversioned source. Keep these runs local.

| Folder | Pages | Inspection |
| --- | ---: | --- |
| `baseline/` | 317 | Public control |
| `replacement/` | 317 | Four replacement opening pages, a landscape diagram and two crossing crops |
| `rehearsal/` | 319 | The ECOS guide moves to 44–45. ECC begins on 46, Studio on 58, Factory on 64, ICsprout on 74, R1 on 76 and OSOC on 114. The tour opens on 118 and the fourteen city profiles start on 120. The masthead on 317 points to the waveform on 266 |

The [fixture](../tests/fixtures/reflow/edit.json) supplies an alternate
heading, deck and credits. It replaces the first four pages in a disposable copy
and preserves the last four and their art.
The second edit adds [a paper exercise](../tests/fixtures/reflow/extension.typ).
The verifier checks the two crossing centers on page 35 and the long prose
paragraphs on their assigned pages. Review clipped detail windows, titles,
captions and endings visually. Follow the lab from the contents on page 3.

The normal `python scripts/layout_stress.py --json` run retains the control
and ten deliberate perturbations. A successful run produces evidence.
Inspect the flags. A moved start can leave a stale link even when the file
compiles. For the original eight- and ten-page exercise use the
[accepted revision](https://github.com/retroSoC/blit/tree/180f1f70b9a505c653d3572abc79a6ba4e44baa8)
with its own tools and inputs. Preserve the earlier [acceptance report](reviews/M3-closeout.md).

### Reproducible source material

The classroom imports [Python source](../examples/pathfinding/astar.py) and
the matching [expansion trace](../issues/000/assets/classroom/search.json).
Run `python examples/pathfinding/astar.py` to print the trace. The simulation
checker compares it with the recorded data. It also verifies HALF 1, 4 and 7
with Icarus Verilog and vvp. The tests independently check the route length.

Run `python examples/pathfinding/layers.py` to reproduce the routing
exercise. Run `python examples/face/face.py --play` in a terminal for the
local expressions. Use `--json` for the timeline and three frames or
`--pbm build/000/faces` for monochrome files. The [example checker](../scripts/check_examples.py)
compares both data sets to the inputs in the issue.

The [RTL-to-GDS lab](../examples/rtl-to-gds/README.md) has a separate
physical design environment. Ordinary builds read the checked snapshot.
Do not substitute the old crossing exercise, the ECOS die or the Ibex
example for the divider. The [failure probe](../examples/blink/README.md)
uses a temporary copy and a fixed bench.

### In Brief reporting

Follow the [news desk workflow](IN-BRIEF.md). Record original dates and
primary links before laying out a story. Preserve photo terms and build
the news excerpt with its notices. Use relative page links to other
articles and check the issue outline after a change in length.

### Editorial records

[Issue metadata](../issues/000/issue.json) records the publication state,
news cutoff, collective credit, corrections channel and article starts.
The desk and each article progress through `draft`, `edited`,
`technically-reviewed`, `layout-reviewed`, `approved` and `frozen`. Record
an actual review reference in `technical_review` before promoting a
manuscript to technical review complete. Automated pass records alone
cannot establish independent review or approval to publish.

Adjust the affected `pages` allocations and every subsequent `page` in one
edit. Match the sum to `expected_pages`. Figure uses are one-based leaves
within R1. Chapter destinations and lab offsets are zero-based relative
to their articles. Always verify the printed numbers, link targets, PDF
outline and physical starts. The three brand profiles stay out of the contents.
The public review set has one PDF, one PNG per physical page, one preview
per inner spread, the overview and a sanitized build record.

Keep 000 in prototype status during editing. A reviewed issue needs a
publication date, a frozen desk and manuscripts, review references and
all four ECOS design confirmations. The directory must have confirmed
credits with no fictional people or outstanding portraits. The release tool also blocks
000 explicitly. Revisit that guard only at the authorized freeze. Keep
the editorial and release decisions separate.

### Normalized comparison

Use `python scripts/compare.py 000 --base origin/main --json` with Poppler
pdftoppm on PATH. The comparator exports the Git baseline, uses one compiler,
the same fonts and a comparison-only label and clock for both sides. It never
runs scripts from the baseline. Exit 4 records a real difference. Exit 1 is an
incomplete comparison. See the returned report for page IDs, affected spreads,
exact RGB changes, 2× before/after/difference crops, and PDF structure changes.
Missing or resized pages are identified separately. Inspect the actual PDFs.
A toolchain or font change always requires manual review. The CI summary
includes the comparison digest and revision tuple. The sanitized manifest and
artifact name carry the same receipt. Never ship normalized proof files.

## 6. Read-only CI

[Blit CI](../.github/workflows/build.yml) runs on PRs to main, main pushes
and manual dispatch. It uses the version pin, a pinned Python environment
and the same strict CLI as local review. No model or publishing token is
needed. Keep actions pinned to reviewed full commit IDs.

`python scripts/package_proof.py 000 --json` first verifies the selected public
proof, then copies only the 478 required files to a fresh directory. The
exported report omits local paths, command arguments and raw logs. The
runner records the head, base and tested revision separately. Private
proofs, comparison files and review scratch space never belong in an
upload path. Retention is 14 days. Expect one PDF, 317 pages, 158 physical pairs, one overview and one sanitized manifest.

The main ruleset requires a current PR, resolved conversations and the
`blit/verify` check from GitHub Actions. Recheck the live rules, bypass
settings and repository and inherited variables before any controlled trial.
A passing comparison job can still carry a review result. Require the exact
`same-` receipt for equivalence. A normal merge supplies no evidence of a
controlled writer or its post-merge job.

## 7. Release preparation

Keep three identities separate. Git identifies the source, a tag such as
`issue-000-v1.0.0` identifies an approved issue, and `schema_version` selects
a record format. Bump schema versions only for breaking changes. Before a
migration, test the previous issue fixture and retain a way to build the
historical tag. A correction receives a new version such as `issue-000-v1.0.1`.

`python scripts/release.py 000` must fail during editing. For publication require
status `reviewed`, a date, a clean reviewed SHA and its verified strict public
proof. Store approved Markdown notes under the issue's `release-notes/`
directory. The private review record must contain schema version 1,
`decision` set to `approved`, the human `reviewer`, `issue`, numeric dotted
`version`, full `revision`, `pdf_sha256`, `notes_sha256` and a `checks` list
covering editorial, technical, visual and rights review. Verify the identity
and authority of the reviewer outside the tool. A JSON file alone cannot
authenticate a person.

For eligible issues, the packaging tool takes the issue, numeric
version, private review record and tracked public notes. Verify the PDF,
source revision, public credits, license notices, notes and checksums under
`build/<issue>/candidates/<tag>/`. Keep the review record outside the package.
No magazine issue has been released in this review.

Check the remote tag namespace and obtain explicit human confirmation for
the exact commit, tag and files. An authorized maintainer can then create
the version tag at that commit, prepare a draft in [GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository),
attach the reviewed PDF and candidate bundle, and check the downloads
against the manifest before publication. Preserve earlier corrections.
Neither the packaging CLI nor either Actions workflow publishes an issue.

## 8. Keep the initial scope small

Keep one repository, one source format, one build entry point and one read-only
build workflow. The separate [merge controller](CONTROLLED-MERGE.md) is
report-only by default. Add package publishing, a website, a
Markdown conversion pipeline, Git LFS, exhaustive visual regression tests, or
an Agent orchestration layer only after a concrete need is demonstrated.
