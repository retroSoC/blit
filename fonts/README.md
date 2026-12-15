# Font inputs

[The manifest](manifest.json) lists the six unmodified TTF files, upstream
revision URLs, internal versions, face names, styles, weights and SHA-256
digests. Each family directory contains its original copyright and SIL OFL 1.1
notice. Preserve the notice bytes on checkout. The IBM notice uses CRLF.

The fixed [Google Fonts source tree](https://github.com/google/fonts/tree/99c71a05dd6b9e1224bd42d3ecef52ad91f72f65/ofl)
provides the Barlow and Barlow Semi Condensed faces, IBM Plex Mono and
variable Noto Sans SC. The build verifies the font and license bytes and
rejects unlisted fonts. Supply new records from the actual files when updating.

```sh
typst fonts --font-path fonts --ignore-system-fonts --ignore-embedded-fonts --variants
```

Typst groups the Barlow Semi Condensed faces under Barlow at 87.5% stretch.
The theme sets the family, weight and stretch together. The Chinese fallback
uses the variable file explicitly. See the [OFL FAQ](https://openfontlicense.org/ofl-faq/)
for the distinction between distributing fonts and embedding them in documents.
