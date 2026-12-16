# Shared assets

Use this directory for assets genuinely shared across issues, such as original
masthead artwork and reusable icons. Keep each issue's diagrams under its own `assets/` directory.
Declare externally hosted photographs in the issue credits. Retrieve the
verified files with `python scripts/fetch_assets.py 000`. The `web/` folders
under each section are local caches. Never stage the downloaded photos.

Record each asset in `credits.json`. The current empty array is intentional;
it is not a completed publication-asset review. Field definitions are in
`docs/PRODUCTION.md`, and license scope is in `LICENSING.md`.

Do not add the reference Make PDF or extract its images for redistribution.
