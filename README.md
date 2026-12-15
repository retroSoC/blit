# Blit

**Open silicon. Hands-on electronics.**

Blit is an open-source magazine about open silicon and hands-on electronics
for students and makers. It is developed with Typst, Git, and AI agents.

Blit 面向学生与个人爱好者，围绕全开源芯片、电子制作、开源 EDA、
嵌入式系统、机器人及相关技术，制作可阅读、可复用、可追溯的电子杂志。

## Project status

**Repository bootstrap — the magazine implementation has not been built yet.**

This starter contains repository policies, licensing, development prompts,
and an implementation plan. It does not yet contain a working Typst magazine,
bundled font files, a build script, or an enabled CI workflow.

The first milestone is **Blit Prototype 0 · 排版样刊**, an eight-page Issue 000.
Issue 001 will be the first editorially reviewed regular issue.

## Start here

1. Read [the project brief](docs/PROJECT.md) and [the active plan](PLAN.md).
2. Open the repository in a GPT-powered coding Agent environment that can
   edit files, run commands, and inspect rendered images.
3. Execute [the prototype prompt](prompts/01-prototype.md).
4. Use [the publishing specification](docs/PRODUCTION.md) to implement and
   verify the build process. Update this README with commands only after they
   actually work.

Repository-level Agent instructions are in [AGENTS.md](AGENTS.md).
The prompts are model-independent; this repository requires no OpenAI API key.

## Publishing approach

- Authoritative article source: Typst content files, separate from layout code.
- Publication engine: a pinned Typst compiler; initial version **0.15.1**.
- Small cross-platform utilities: Python 3.11+ where needed.
- Per-issue metadata and credits: JSON.
- Source, editable diagrams, input data, and licensed fonts are tracked in Git.
- Generated PDFs and page previews are written to `build/`.
- Development previews are CI artifacts; reviewed issues are Release assets.

`.typst-version` is a project convention to be read by the build script and CI.
Typst does not automatically select a compiler just because this file exists.

## Planned layout

| Path | Purpose |
| --- | --- |
| `templates/` | Reusable Typst theme and components; created during implementation |
| `issues/000/` | Prototype metadata, articles, issue-specific assets and credits |
| `examples/` | Separately reusable executable code examples |
| `assets/` | Assets genuinely shared across issues |
| `fonts/` | Fixed, redistributable font files with original license notices |
| `scripts/` | Small build and preview utilities; created during implementation |
| `docs/` | Stable project and production decisions |
| `prompts/` | Reusable task prompts |
| `build/` | Generated output, ignored by Git |

No paid reference magazine PDF or extracted reference photographs are included.
References supplied for private analysis can be kept in `references/private/`,
which is ignored by Git; this is a convenience, not an access-control boundary.

## Contributing

Use a short-lived branch and a focused pull request. Include page previews for
layout changes and sources for factual claims. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Blit uses separate licenses for its software and editorial content.

- Original reusable Typst templates, build scripts, automation, engineering
  documentation, and executable code examples: [MIT](LICENSE).
- Original articles, captions, photographs, illustrations, and other editorial
  content: [CC BY 4.0](LICENSES/CC-BY-4.0.txt), unless explicitly stated otherwise.
- Third-party materials and fonts retain their own licenses and notices.
- Trademark rights are not granted by these licenses.

These are scope-specific licenses, not an either/or license for every file.
See [LICENSING.md](LICENSING.md) for scope, attribution, and exceptions.
