# Sources and verification scope

Prepared 2026-12-15. These references support implementation and licensing
decisions; they do not indicate that the magazine has been built or published.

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

The following tag-to-SHA pairs were checked through GitHub's compare API,
which reported identical revisions:

| Action | Tag | SHA |
| --- | --- | --- |
| actions/checkout | v7.0.1 | 3d3c42e5aac5ba805825da76410c181273ba90b1 |
| typst-community/setup-typst | v5.3.3 | fbac17edf51dfb2f55acc53e0519c58fc4c9f597 |
| actions/upload-artifact | v7.0.2 | cf430e030ddbb5b0abf93d22962f4752f3646cd9 |

The workflow is an example for later activation. It has not run in a Blit
GitHub repository. No repository, PR, tag, or Release was created by preparing
this starter.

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
  from excluded local photographs and screenshots.
- [Design notes](DESIGN.md) describe the privately inspected reference pages.
  No reference magazine or extracted photograph is part of these sources.
