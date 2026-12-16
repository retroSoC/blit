# Blit licensing policy

Blit is both a publication and a set of publishing tools. Different material
uses different licenses. This is not a repository-wide `MIT OR CC-BY-4.0`
dual-license offer. Copyright remains with the respective contributors.

## 1. Original software, templates, and engineering documentation

Original reusable Typst themes and layout components, build scripts,
automation, executable code examples, and engineering documentation are
licensed under the MIT License in [LICENSE](LICENSE).

This covers original material in `templates/`, `scripts/`, `examples/`,
`.github/`, `docs/`, and `prompts/`, as well as repository configuration,
README, AGENTS, PLAN, and CONTRIBUTING documents, unless a more specific
notice identifies third-party material or another accepted license.

The license texts themselves retain their published terms and notices.

## 2. Original editorial content

Unless specifically identified otherwise, original articles, captions,
photographs, illustrations, and editorial material prepared for Blit use
Creative Commons Attribution 4.0 International (CC BY 4.0).

- Full text: [LICENSES/CC-BY-4.0.txt](LICENSES/CC-BY-4.0.txt)
- Canonical URL: https://creativecommons.org/licenses/by/4.0/

Editorial prose under `issues/` is covered by this content license, even when
written in a `.typ` file. Original artwork in shared or per-issue asset
directories is also covered unless its asset record specifies otherwise.
Pure orchestration files and metadata do not change the license of the
articles or assets they reference.

Required attribution must identify the appropriate authors, link to the
license, preserve applicable notices, and indicate changes as required by
CC BY 4.0. Attribution must not imply endorsement. Commercial redistribution,
translation, and adaptation are permitted under that license's conditions;
do not add an incompatible "non-commercial only" or "permission required"
condition to material already offered under CC BY 4.0.

License scope is determined by the material and its notice, not by file
extension. Do not declare all `.typ` files to be MIT solely because they are
source files. Put reusable layout logic in `templates/` and editorial prose
in article files to keep this boundary clear.

For first-party publication files, follow the [asset guide](docs/ASSETS.md).
Confirm creator attribution, the terms for separate file distribution and
PDF reuse, and permission to disclose the material before uploading.
Credit each use on its page. Keep unpublished masters and private evidence
outside the public repositories. No license transfer follows from hosting.

## 3. Code examples in articles

Original executable code examples use MIT, including when the same code is
displayed in an article or PDF. Keep reusable examples in `examples/` where
practical, retain their MIT notices, and import them into articles. Explanatory
prose remains under the editorial content license. Third-party code retains
its own license and notices.

## 4. Third-party assets

The project defaults do not relicense third-party pictures, diagrams, code,
screenshots, chip layouts, logos, or other material. Record the creator,
source, applicable license or permission, modifications, and required credit
in `assets/credits.json` or the issue's `credits.json`.

Two Blit rules apply to web photographs and all other publicly available
third-party editorial assets, including illustrations, diagrams, screenshots,
logos and datasets. They apply even when the license allows redistribution.

1. Show a readable credit linked to the original source on every page
   that uses the material. Include covers, contents thumbnails, repeated
   uses and adaptations. The colophon and asset register supplement these
   page credits.
2. Keep the files out of Git history on every branch. This includes crops,
   converted copies and copies embedded in source files. Commit the source
   and rights records and the retrieval instructions. Use a separate
   [download script](docs/PRODUCTION.md#public-third-party-assets) to fetch
   the files into an ignored local cache before use.

An exception notice records a rights situation; it does not grant permission.
Public availability and a statement such as "copyright belongs to the author"
are not, by themselves, redistribution permission. Unresolved assets stay
outside the public source and release, or are replaced with clearly identified
original material. Keep private authorization correspondence out of the public
repository; record a non-sensitive evidence reference instead.

For every published asset, separately confirm that the intended repository
distribution and PDF distribution are permitted. A license that permits use
in a PDF may not permit redistribution of an original source file.

## 5. Fonts

Fonts retain their own licenses. If font files are committed, include the
original copyright and license files, source, version or immutable source
revision, and file checksums. See [the font manifest](fonts/manifest.json) for
the files used by Issue 000.

Using or embedding an appropriately licensed font does not replace the
editorial content license with the font license. Font redistribution and
modification must still follow the font's terms, including any Reserved Font
Name conditions where applicable.

## 6. Names and marks

No trademark rights are granted by MIT or CC BY. A derivative must not be
misrepresented as an official Blit issue or imply endorsement by Blit or its
contributors. This policy does not assert that the name is registered.

This does not restrict legitimate attribution, references to Blit, or other
uses permitted by law or the applicable licenses. Original Blit masthead
artwork is included in the editorial default unless a specific future notice
states otherwise. If artwork rights are later reserved separately, explicitly
address sharing unchanged issues and covers so the PDF-sharing terms remain
clear.

## 7. Published PDFs and attribution

A published PDF is a collection of differently licensed material. Its original
editorial content uses CC BY 4.0, original code examples use MIT, and credited
third-party assets retain their own licenses. The use of an MIT layout template
does not by itself make the entire PDF MIT-licensed.

Every issue must contain a readable credits and licensing notice, identify
the authors, and provide the source repository and issue revision. Generate
credits from the same records used for source assets. Ensure the complete
issue can be redistributed under the stated conditions before release.

Suggested colophon text:

> Unless otherwise indicated, original editorial content in this issue is
> licensed under CC BY 4.0: https://creativecommons.org/licenses/by/4.0/.
> Original executable code examples and publishing templates use MIT.
> Third-party materials and fonts retain the licenses shown in the credits.
> Copyright remains with the respective authors and contributors.

## 8. Contributions

Contributors retain copyright. By submitting material for inclusion,
contributors offer their original contribution under the applicable license
above, unless a different license is explicitly identified and accepted.
Identify all third-party content and preserve its required notices.

No copyright assignment or contributor license agreement is introduced by
this starter. Keep an identifiable human editorial owner for factual review,
attribution, and publication decisions.
