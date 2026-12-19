# Sources and verification scope

First prepared 2026-12-15. Updated for the 2026-12-19 proof. These references support implementation and licensing
decisions; they do not indicate that the magazine has been built or published.

## Editorial reporting

Start with the [In Brief watchlist and workflow](IN-BRIEF.md). The
[December selection record](reviews/In-Brief-000.md) separates discovery
posts, primary reporting and image permissions for the four-page news section.

## Typst

- Open-source CLI and current stable download:
  https://typst.app/open-source/
- Typst 0.15.1 release:
  https://github.com/typst/typst/releases/tag/v0.15.1
- Exact CLI flags (including fixed font paths, system-font exclusion, output
  page templates, and creation timestamp):
  https://github.com/typst/typst/blob/v0.15.1/crates/typst-cli/src/args.rs
- PDF export:
  https://typst.app/docs/reference/pdf/
- PNG export:
  https://typst.app/docs/reference/png/
- Package manifest/import/version conventions:
  https://github.com/typst/packages

## Automation

- OpenAI guidance on durable Agent instructions and verification:
  https://learn.chatgpt.com/guides/best-practices.md
- Repository Agent guidance:
  https://learn.chatgpt.com/docs/agent-configuration/agents-md
- Checkout v7.0.1:
  https://github.com/actions/checkout/releases/tag/v7.0.1
- Upload artifact v7.0.2:
  https://github.com/actions/upload-artifact/releases/tag/v7.0.2
- Setup Typst:
  https://github.com/typst-community/setup-typst

[Blit CI](../.github/workflows/build.yml) records the full revision for
each action, including [setup-python](https://github.com/actions/setup-python).
Recheck tag resolutions and action inputs before updates, then verify the
hosted run. The [GitHub security guide](https://docs.github.com/en/actions/reference/security/secure-use)
covers permission boundaries. For repository-local workflows see the
[Agent Skills specification](https://agentskills.io/specification) and
[skill evaluation guide](https://developers.openai.com/blog/eval-skills).

## Licensing

- MIT:
  https://opensource.org/license/mit
- CC BY 4.0 summary:
  https://creativecommons.org/licenses/by/4.0/
- CC BY 4.0 legal text:
  https://creativecommons.org/licenses/by/4.0/legalcode.en
- Included plain-text legal code source (SPDX license-list-data):
  https://github.com/spdx/license-list-data/blob/main/text/CC-BY-4.0.txt
- CC BY-SA 4.0 comparison:
  https://creativecommons.org/licenses/by-sa/4.0/
- GitHub license detection and multi-license scope:
  https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository
- SIL Open Font License FAQ:
  https://openfontlicense.org/ofl-faq/

## Issue 000

- [Font records](../fonts/manifest.json) include immutable upstream files,
  license links and hashes for the exact fonts in the proof.
- [Issue metadata](../issues/000/issue.json) links the tool guide, layout
  article and simulation exercise to their upstream manuals.
- [Credits](../issues/000/credits.json) distinguish original teaching graphics
  from authorized ECOS plates, downloaded photography, R1 vectors and
  excluded local proof inputs. Look up each license before reusing a figure.
- [Design notes](DESIGN.md) describe the privately inspected reference pages.
  No reference magazine or extracted photograph is part of these sources.
- [EDA reproduction](../examples/rtl-to-gds/README.md) documents the exact
  flow, sources and constraints behind the measured divider geometry.
- [Editorial proof record](reviews/Chip-wall-104.md) distinguishes local
  verification from outstanding technical approval.
