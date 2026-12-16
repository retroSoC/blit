---
name: blit-release
description: Check release readiness or prepare a local reviewed Blit issue candidate. Use for version tags, correction packages, source provenance and human publication boundaries.
---

# Prepare a candidate

Check that the regular issue has an assigned date, status reviewed and a
clean identified revision. Issue 000 is permanently a prototype. Do not
weaken the guard or change issue metadata to make packaging pass.

Follow docs/PRODUCTION.md. Validate the exact public proof and independent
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
