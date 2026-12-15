# Font inputs

No font files are bundled by this starter. Choose the minimum actual families
and weights needed for Chinese body text, display headings, and code after
viewing the first pages.

For every committed font, preserve the author's license and copyright files,
record the original source and exact version/revision, and compute a real
SHA-256 checksum. Confirm that source-file redistribution and PDF embedding
are allowed. Do not infer permission from local installation.

Suggested manifest record fields:

- `path`: repository-relative font path;
- `family`: the actual family reported by Typst;
- `style`: the included weight/style;
- `version`: font version or immutable source revision;
- `source_url`: original source;
- `sha256`: checksum computed from the committed bytes;
- `license`: applicable license identifier;
- `license_path`: repository-relative path to the included original license.

Keep an empty `fonts` array until real files are selected. The build should
require the chosen inputs and reject missing/checksum-mismatched files.

Use `typst fonts --font-path fonts --ignore-system-fonts` to inspect available
families, then specify them explicitly in the theme. Typst-embedded fonts may
still appear; record any use and keep the compiler version fixed.
