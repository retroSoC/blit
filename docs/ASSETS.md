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
Prepare a lighter publication export above 10 MiB. First-party JPEG and PNG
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

Issue 000 needs no new metadata. Its upstream downloads retain their
original two-host list, direct HTTPS requirement and 16 MiB cap.
