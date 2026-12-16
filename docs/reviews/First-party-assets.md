# First-party asset workflow · 16 December 2026

## Evidence boundary

The base is [864d9b4](https://github.com/retroSoC/blit/commit/864d9b4b8d49a735d6a37fe527195a9bae03f7d5).
No Issue 000 files, fonts, templates or published examples changed.
See the [operating procedure](../ASSETS.md) for commands.

The independent local blit-assets repository at `8c5c740` contains nine governance,
license and configuration files. Its text-only policy check ran locally
against all reachable commits. No image or test export entered either Git
history. The ruleset file describes the intended protection. It does not
prove server enforcement.

## Local 998 rehearsal

The fixture is synthetic and isolated from the issue tree and proof upload.
Each image is a deterministic 896 × 480 RGB PNG of 1,290,883 bytes. The
compression format is fixed to keep the public hash stable between platforms.
The first batch contains steps and rings. The second contains only changed
rings and a new manifest. Both issue plans refer to the original steps file.
Inspected the two rendered pages, including the version labels, linked
creator credits and the unchanged upper target.

| Batch | Manifest SHA-256 | Publication files |
| --- | --- | --- |
| 1.0.0 | `2ae5bed9ad83eabfca3d5c80a031d56944fbde3791410bce6ebdec6327aab7b3` | Two PNGs and the manifest |
| 1.0.1 | `5e662560edbe7400d4f1a81f425a306f05bded4f75de5b28e16d7c1ce087daf7` | One PNG and the manifest |

The independent same-machine backup was outside both repositories.
A fresh working copy reconstructed the first batch without networking.
The original and restored PDF both had SHA-256
`b86114d67c17ac90369dbdf7df5088121fb9b99c0ee5be21f9655dc283fdf252`.
The rendered page also matched. The revised proof had SHA-256
`bdc0fbd860a0284edab3e794b70af4f0e49abe0dd501b558d4032883871f9fa4`.

## Cross-platform checks

The final 76-test suite passed on Windows (Python 3.13.5) and WSL Ubuntu
(Python 3.12.3). Both used Typst 0.15.1, pypdf 6.21.4 and Pillow 12.3.0.
The Linux run used a clean Git archive, restored the Issue 000 downloads
offline and produced the 56-file public package. Its unversioned 36-page
PDF matched the unversioned Windows recovery PDF with SHA-256
`8d2f8522471a33cc109a9e11579a7755ddf839ce129002994773386745657fa0`.
The 998 manifest, credit, PDF and pixel hashes matched for both batches.
These observations apply to the tested builds only. The local private
cover also verified at 36 pages with zero warnings on Windows.

## Issue 000 and fault checks

- The independent public cache snapshot contained all ten pinned downloads.
  Its filtered credits had SHA-256
  `7a162a5627d7083ab16f6a0a27a094bdf8d46f454bf47b8e150b38c43dfd0cf2`.
  A clean archive restored the inputs and rebuilt the 36-page proof offline
  without private files. The version field on page 36 changes on an
  unversioned checkout.
- The 8-page and 32-page historical builds compiled for comparison. The
  current 36-page proof matched the accepted rendering under the comparison
  clock and revision. The replacement and extension rehearsals reported
  no flags for 36, 36 and 38 pages. Offline Skill trial 05 prepared a clean
  fixture. Preparing a fixture does not measure model behavior.
- Tested the index and intermediate commits in disposable repositories.
  A large file deleted before the tip was still caught. A path-specific
  size exception required a prior base entry and the same digest. Photo,
  cache and disguised-file prohibitions remained active.
- Tested local metadata rejection, bogus redirects, truncated downloads,
  cache reuse, stale hashes, wrong tags, sensitive image metadata,
  manifest changes and mocked draft creation and verification.

## Pending remote evidence

An anonymous read of the first public manifest returned HTTP 404. No test
asset release was published. Draft upload tests used a stub. Local recovery
does not prove remote immutability, a hosted CI pass or off-machine disaster
recovery. Record those results separately after authorization.
