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

## Check a candidate without packaging

Issue 000 is permanently a prototype. Keep it unpublished. Never change
metadata to pass a check. For read-only review, go directly to the issue's
status, date, review record and tracked release notes. List only the relevant
paths under `build/<issue>/` and `issues/<issue>/release-notes/`. Use section 7
of `docs/PRODUCTION.md` for policy details. Avoid bulk listings and logs.

Use the actual issue, version, review file and notes. Run the preflight once.

`python scripts/release.py ISSUE --check-only --version VERSION --review REVIEW --notes NOTES --json`

It checks the clean revision, strict public proof, exclusions, review fields,
PDF and notes hashes, local tag and destination. Preserve the exit code and
inspect any failure. For changed bytes compare the actual and approved hashes.
Block stale approval, preserve prior evidence and require fresh independent
review for changed inputs. Do not rerun verification on unchanged inputs.

Verify reviewer identity and authority independently. A simulated review
cannot authorize release. Report unresolved checks and exclude the private
record from any package.

## Prepare an authorized local candidate

Only with explicit packaging authorization, run the same command without
`--check-only`. It revalidates all inputs. Inspect the file list, checksums,
licenses, source reference and privacy boundary. Keep previous versions.
Never create an approval on the reviewer's behalf.

For a publication asset batch, follow docs/ASSETS.md. Use
`python scripts/prepare_assets.py check` and the local prepare step first.
Treat the draft upload and human publication as separate decisions. Recheck
the public manifest and restore an earlier batch from backup. A test asset
release cannot authorize a magazine release.

Return the candidate path or precise missing evidence. A candidate is not a
release. Creating a tag, publishing or sending an artifact requires separate
explicit human confirmation. Never let the low-risk merge job publish.
