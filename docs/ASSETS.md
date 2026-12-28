# First-party publication assets

Use [Blit](https://github.com/retroSoC/blit) for editorial sources and
[blit-assets](https://github.com/retroSoC/blit-assets) for reviewed publication
files. A material decision follows the actual creator and distribution rights.
Paying for a photograph or finding it online does not establish ownership.

## What belongs where

| Material | Home |
| --- | --- |
| Manuscripts, lightweight original SVG, Typst, figure data, code, original icons and QR codes | Blit Git history |
| Approved first-party photographs at any size, large renders and other large binary artwork | Individual blit-assets release attachments |
| Camera originals, RAW files, editing projects, contracts and unreleased work | Private editorial storage and an independent backup |
| Public third-party material | [Registered upstream downloads](PRODUCTION.md#public-third-party-assets), never either Git history |
| PDFs, page renders and review packs | Ignored build output, short-lived CI artifacts or separately approved issue releases |

Prefer editable originals under 100 KiB. Review the reuse and editing value
of larger files. A new Git blob above 1 MiB requires a reviewed path, digest
and reason for an original source or pinned engineering dependency. Size
exceptions cannot admit photos, external assets or unfinished masters.
Prepare a lighter publication export above 10 MiB. First-party JPEG, PNG and approved SVG
exports may be at most 64 MiB each. Keep the existing font manifest and
notices. The approved Issue 000 sources stay in place.

## From master to public proof

1. Keep the master and its backup private. Export a publication copy, remove
   GPS and device identifiers, review the pixels and record the creator,
   license, changes and approved uses. Keep permission correspondence private.
2. Obtain approval to disclose each publication copy and its public metadata.
   This can precede issue publication. Never place unreleased material in a
   public commit, draft upload, CI job or log.
3. Prepare a batch. Only an explicit instruction to upload permits creating
   a draft. A maintainer verifies the staged files and manifest before
   publishing. Never grant publication credentials to PR jobs.
4. Use one immutable tag per batch, starting at `issue-001-assets-v1.0.0`.
   Increment PATCH for each new batch. Review a MAJOR change separately.
   Attach only new or changed bytes and the batch manifest. Preserve the
   original tag and filename for unchanged files. Corrections use a new tag.
5. Verify anonymous access after publication. Import the pinned records into
   the issue credits and use those IDs in Typst. Credit the actual creator
   with a visible source link on every page of use, including thumbnails.
   Identify AI illustrations in the caption. Do not use them to substantiate
   product appearance, technical connections or measurements.
6. Archive the verified publication bytes, issue records and checksums on
   independent storage. Test restoring an earlier edition without networking.
   Cache directories and CI artifacts alone are insufficient for archival.

The issue credits own the assignments and printed attribution. A release
manifest is a snapshot of the uploaded batch. Retain its provenance with
the archive. Never use a floating URL or replace bytes under an existing tag.
An asset release is independent of the manual [issue release](PRODUCTION.md).

## Fetching a pinned issue

From a checkout or Git archive with the normal Blit tools, substitute your
three-digit issue ID for 000. The build stays offline.

```sh
python scripts/fetch_assets.py 000 --json
python scripts/fetch_assets.py 000 --check
python scripts/fetch_assets.py 000 --offline
```

The first command verifies existing files and retrieves missing bytes.
`--check` never writes or contacts a server. `--offline` allows a verified
local copy from `--cache <archive-root>` but forbids network requests.
If a destination contains unexpected bytes, preserve it for diagnosis and
move it aside before retrying. A cache root mirrors repository paths.
Keep it on storage supporting atomic file creation by hard link.

Release records use the existing credit fields plus `ownership: first-party`,
`storage: github-release`, `release_tag` and `size_bytes`. Use a path under
`issues/<issue>/assets/<section>/first-party/`. The source is the tag page
and the download is an individual attachment under that exact tag in
`retroSoC/blit-assets`. The downloader makes anonymous HTTPS requests and
accepts a single redirect to `release-assets.githubusercontent.com`.
Size and digest checks apply before installing any new file.

Issue 000 pins 139 first-party exports across eleven active releases, including the two complete
[ICsprout JPEGs](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.4) credited to Yuyang Miao / ECOS Team. The [milestone batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.5)
adds 25 lossless PNGs with original credits.
The [Classroom artwork](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.7)
used on pages 230 and 313 is Yuchi Miao’s AI-assisted illustration under CC BY 4.0.
Only the selected image belongs in the active issue credits. Keep the
[earlier artwork](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.6)
and alternatives in the archive so they remain available without an extra download.
The [OSOC batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.8) adds five photos and a project mark.
The [ECC batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.9) adds six plots by Blit Editorial Team from its GCD run.
The [Studio and Factory batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.10)
adds twelve Studio views and nine Factory images credited to ECOS Team.
The [Factory IP batch](https://github.com/retroSoC/blit-assets/releases/tag/issue-000-assets-v1.0.11)
adds 15 ECOS Team exports. The 201-page proof keeps eight earlier Factory
images. The original template thumbnail remains available in the previous
release. The new official illustrations replace three Blit diagrams.
Keep the recording and its local identifiers out of the public files.
The [ECOS guide](reviews/ECOS-Official-203.md) reuses the original mark
from the founders batch on 2 and 42, and the T1 image from the Factory
batch on 42 and 71. The existing ECOS Team release pins remain unchanged.
The 202 upstream inputs include 166 World Tour pictures. They follow the [reviewed host and path rules](PRODUCTION.md#public-third-party-assets)
and retain the 16 MiB limit.

## Review and prepare a batch

Use an isolated local folder with export images and a v1 `batch.json`.
Supply only cleared files. Use the real creator and verified license for
each record. The following illustrative record describes a synthetic target.

```json
{
  "schema_version": 1,
  "assets": [{
    "id": "target", "title": "Calibration target",
    "section": "demo", "file": "target.png", "used_in": ["demo"],
    "creator": "Blit", "credit_text": "Blit", "modifications": "None",
    "license": "CC-BY-4.0",
    "license_url": "https://creativecommons.org/licenses/by/4.0/",
    "accessed": "2026-12-16", "rights_status": "cleared",
    "repository_and_pdf": true
  }]
}
```

Review both disclosure and file distribution before setting the two
rights fields. Use lowercase ASCII names, digits, hyphens or underscores,
with a JPEG, PNG or SVG extension. Keep IDs stable. For raster images the checker rejects metadata
containers including EXIF and text comments. It reads the actual image,
checks dimensions and caps single-frame exports at 64 megapixels. Strip
metadata in the editorial export process. Inspect the pixels for sensitive
content and check attribution yourself.

The general SVG validator accepts passive, self-contained Typst exports.
Keep an explicit positive width, height and viewBox. The inspector allows
outlined glyphs, internal references, clipping paths and gradients. The
R1 roadmap's pinned upstream citations are navigation links only. Scripts,
embedded images, fonts, remote resources, stylesheets, foreign objects and
nested SVG documents fail validation. The public web allowlist is unchanged.
Retain the upstream license and attribution references. One exact exception accepts the
[original ECOS mark](https://openecos.com/res/img/web/ecos/logo.svg) by SHA-256.
Its XML declaration, circle and inline paint remain unavailable to other inputs.
An altered copy requires a new review. A private proof does not clear files
for upload or publication.

```sh
python scripts/prepare_assets.py check --issue 998 --input <batch>
python scripts/prepare_assets.py prepare --issue 998 --version 1.0.0 --input <batch>
```

The batch directory under `build/998/asset-batches/<tag>/` holds a proposed
complete credits file. Its `upload/` subdirectory contains just the delta and
a canonical public manifest. The tool appends a digest prefix to filenames.
It rejects duplicate IDs or content. Reuse the same ID at multiple use sites.
For an update, supply the changes and the next patch version. The previous
complete issue credits are read by default. Use `--previous <credits.json>`
for a separate working copy. Records omitted from a delta remain in place.
An unchanged image keeps its original tag and credit. Review corrections
to metadata in the issue records separately.

## Draft and import

The following commands describe separate operator actions. The first needs
explicit authorization for a verified batch and a local authenticated GitHub
CLI. It creates a draft against blit-assets main and checks the remote
file list and digests. CI is prohibited from uploading. If the check fails,
keep the draft private and inspect it. Never replace a published file.

```sh
python scripts/prepare_assets.py draft --issue 998 --version 1.0.0
python scripts/prepare_assets.py import --issue 998 --version 1.0.0
```

Between these steps a maintainer reviews the files, license, hashes, tag
and target commit and manually publishes the approved draft. The importer
downloads the public manifest anonymously and verifies exact equality with
the prepared copy. Review the resulting `import.json` against current
issue credits before applying it. Do not commit a staging directory.
Perform a fresh download, build and verification before accepting the edition.

## Backup and recovery

Run `python scripts/archive_assets.py 998 --output <new-directory>` against
verified inputs. Select independent private storage outside Git. Save the
reported credit digest separately with the issue source revision and the
reviewed batch manifests. The archive regenerates all pinned photo windows offline before checking the copied files.
The snapshot includes public download records and
files across batches. It excludes private inputs. Keep each version separate.

Restore the original issue source at its recorded revision, then run
`python scripts/fetch_assets.py 998 --offline --cache <new-directory>`.
The original issue pins verify restored bytes. Run `--check`, rebuild offline
and compare the proof. A same-machine recovery exercise proves the workflow
only. Maintain a second copy in another failure domain before regular publication.

## Git checks

Before a commit run `python scripts/check_asset_policy.py --staged`. Before
pushing run `python scripts/check_asset_policy.py --base origin/main`.
The first reads the index, including bytes hidden by subsequent worktree
edits. The second examines commits introduced since the base. CI checks
the PR range or the previous push SHA. An addition followed by deletion in
the same branch is still an introduction. Historical base files are untouched.

The checks reject cache paths, photo and master formats, common disguised
binaries, unregistered PNGs and incomplete public download records. PNGs
must be lightweight original graphics with a matching issue or shared
credit and SHA-256. File checks cannot determine ownership or tell every
photograph from an illustration. Review the pixels and credit sources.

For an exceptional original text source or pinned font over 1 MiB, obtain
a separate human review of the path and SHA-256. In a dedicated PR add a
v1 `.github/asset-size-exceptions.json` with an `exceptions` array. Each entry
contains `path`, `sha256`, `reason`, `reviewer`, `review_url` pointing to
the review in Blit, and `approved` set to true. Check the evidence in that
review. Only an entry already in the trusted base permits the file in a
later PR. Modified bytes need a fresh decision. A size exception cannot
authorize a prohibited type. The register never authorizes a release.

## Issue 998 trial

Run `python scripts/asset_trial.py --json`. It generates two deterministic
original targets under the ignored test build tree. Version 1.0.0 contains
both. Version 1.0.1 changes only the rings. Inspect both drafts under
`build/998/asset-batches/` and the two proof pages and restored version under
the returned output directory. A normal run uses no network, no issue source
checkout and no live release. Add `--backup <new-directory>` to retain the
verified snapshots outside both repositories.

The [two test batches](reviews/First-party-assets.md) have already been
published. Preserve their tags and manifest bytes for repeatable tests.
The trial PDFs stay local. Do not upload them or tag the magazine.

To verify both public releases, run `python scripts/asset_trial.py --public --json`
and run Blit CI manually with `public_asset_trial` selected. The public trial
requires the pinned public manifests and fetches each version in a fresh
temporary checkout. It must fail if either release is unavailable. It restores
the first version into a third checkout without networking and checks the
page pixels. The ordinary PR workflow runs the local exercise, which cannot
substitute for anonymous hosted verification. Neither mode changes Issue 000
or adds files to its 475-file package.
