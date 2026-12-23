---
name: blit-release
description: Check Blit release readiness, correction evidence and version history, or prepare an authorized local candidate.
---

# Review a release or correction

## Corrections

For a correction, distinguish a reader's report from publishing a corrected
edition. When the request is ambiguous, cover both. Reporting the error
alone does not establish that the revision is ready.

- For intake, identify the affected issue and version, location, discrepancy
  and supporting source or reproducible example.
- For the corrected edition, link the previous version and tag to a new
  patch version, the precise corrected Git commit and the change notes.
  Preserve the original files and history. Rebuild and verify the corrected
  public proof. Obtain a fresh independent human review covering editorial,
  technical, visual and rights checks for the new revision, PDF hash and
  release notes hash. Prior approval cannot carry over.

Apply the release rules in `docs/PRODUCTION.md`. For a policy question give
the evidence requirements without inventing a version or creating a package.

## Prepare a candidate

Check that the regular issue has an assigned date, status reviewed and a
clean identified revision. Issue 000 is permanently a prototype. Do not
weaken the guard or change issue metadata to make packaging pass.

Validate the exact public proof and independent
human review evidence including hashes of the PDF and release notes. Never
make a review record on the reviewer's behalf. Run `python scripts/release.py`
only for an authorized local candidate. Inspect the file list, checksums,
licenses, source reference and privacy boundary. Keep previous versions.

For a publication asset batch, follow docs/ASSETS.md. Use
`python scripts/prepare_assets.py check` and the local prepare step first.
Treat the draft upload and human publication as separate decisions. Recheck
the public manifest and restore an earlier batch from backup. A test asset
release cannot authorize a magazine release.

Return the candidate path or precise missing evidence. A candidate is not a
release. Creating a tag, publishing or sending an artifact requires separate
explicit human confirmation. Never let the low-risk merge job publish.
