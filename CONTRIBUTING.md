# Contributing to Blit

Blit welcomes clear explanations, reproducible projects, original photographs,
technical diagrams, editorial improvements, and publishing-tool improvements.

## Workflow

1. Read `AGENTS.md`, `LICENSING.md`, and the relevant issue files.
2. Use a focused short-lived branch, for example `layout/issue-000-cover`,
   `content/001-uart`, or `fix/caption-spacing`.
3. Keep article text, code examples, and asset credits up to date together.
4. Run the documented build when available. For layout changes, inspect the
   affected pages and include previews in the review.
5. Open a focused PR with purpose, changed behavior/pages, actual validation,
   and remaining issues. Squash merging is the recommended project convention.

Authors retain copyright and contribute under the applicable scope-specific
license in `LICENSING.md`. Identify third-party material and its terms.

## Editorial quality

- Write for a curious student or individual maker; explain prerequisites.
- Distinguish facts, estimates, demonstrations, and measured results.
- Attach reliable sources for factual claims and show how experiments were run.
- Keep technical instructions and code consistent. Report untested steps.
- Keep original executable examples separately reusable under MIT.

## Files and generated output

Commit source, licensed input assets, attribution records, and reproducibility
inputs. Keep generated PDF/PNG output under `build/` and distribute it through
review artifacts or Releases. Small curated README previews can be committed
deliberately outside `build/` when useful.

Never commit credentials, private authorization messages, or reference
publication files without redistribution rights. Git ignore rules do not
remove a file that has already been tracked; inspect staged changes before
committing.
