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
