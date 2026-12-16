# Font inputs

[The manifest](manifest.json) lists the nine unmodified TTF files, upstream
revision URLs, internal versions, face names, styles, weights and SHA-256
digests. Each family directory contains its original copyright and SIL OFL 1.1
notice. Preserve the notice bytes on checkout. The IBM, Anton and Bungee notices use CRLF. Some upstream notices include trailing spaces.

The fixed [Google Fonts source tree](https://github.com/google/fonts/tree/99c71a05dd6b9e1224bd42d3ecef52ad91f72f65/ofl)
provides Barlow, Barlow Semi Condensed, IBM Plex Mono, Anton, Kodchasan,
Bungee and Kalam. Use the four new display faces for headlines only.
The build verifies the font and license bytes and
rejects unlisted fonts. Supply new records from the actual files when updating.

```sh
typst fonts --font-path fonts --ignore-system-fonts --ignore-embedded-fonts --variants
```

Typst groups the Barlow Semi Condensed faces under Barlow at 87.5% stretch.
The theme sets the family, weight and stretch together.
See the [OFL FAQ](https://openfontlicense.org/ofl-faq/)
for the distinction between distributing fonts and embedding them in documents.
