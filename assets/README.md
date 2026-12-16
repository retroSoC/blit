# Shared assets

Use this directory for assets genuinely shared across issues, such as original
masthead artwork and reusable icons. Keep each issue's original diagrams
under its own `assets/` directory.

For web photos and other public third-party assets, link the original source
on every page that uses them. Register downloads in the issue credits and
follow the [asset workflow](../docs/PRODUCTION.md#public-third-party-assets).
Run `python scripts/fetch_assets.py 000` to populate the ignored `web/`
folders for Issue 000.
Never commit downloaded assets or their derivatives to any branch.

Record shared originals in `assets/credits.json`. See the
[credit fields](../docs/PRODUCTION.md#4-inputs-and-attribution) and
[license rules](../LICENSING.md#4-third-party-assets).

Do not add the reference Make PDF or extract its images for redistribution.
