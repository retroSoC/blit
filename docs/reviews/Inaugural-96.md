# Issue 000 · Inaugural special editorial proof

**2026-12-18** · Local production and visual review. Source baseline
[401bdba](https://github.com/retroSoC/blit/tree/401bdba819562812e3890bc006541b95e86115f5)
plus working edits. The baseline retains the 72-page version. This record
applies to the [96-page allocation](../../issues/000/README.md) only.

## Rebuild and inspect

Use [the pinned setup](../../README.md#local-build) at the checkout root.
The output directory is deliberately isolated so a viewer holding an
older proof open cannot mix files across revisions.

```sh
python scripts/doctor.py --json
python scripts/fetch_assets.py 000 --check --json
python scripts/build.py 000 --out-dir build/000/runs/inaugural-96 --json
python scripts/verify.py 000 --out-dir build/000/runs/inaugural-96 --json
python scripts/package_proof.py 000 --out-dir build/000/runs/inaugural-96 --json
python scripts/spotlight_review.py --out-dir build/000/runs/inaugural-96 --json
python scripts/layout_stress.py --rehearsal --json
python -m unittest discover -s tests
```

On a new checkout use `python scripts/fetch_assets.py 000` before the
read-only cache check. The issue compiled with Typst 0.15.1, Python 3.13.5,
pypdf 6.21.4, Pillow 12.3.0 and nine pinned fonts. The strict public proof
and separate local source proof each verified with 96 pages and zero
warnings. A busy default output retained the prior proof and redirected
the new public build to an isolated run. Repeated public PDFs matched
byte for byte. The 146-file allowlist includes the PDF, 96 single pages,
47 facing pairs, overview and sanitized record. No private proof, source
archive or companion file belongs in that set.

| Local reference | SHA-256 |
| --- | --- |
| Public proof | `77a7fd919d5b9257d330b53e0cc608eb13088ab92a964bb125e87050fa829d70` |
| R1 excerpt | `308e4afea959b65d532c92139c2bf3ea987dc24ef95cd5b57b4d57f62f90d01d` |
| R1 plate companion | `054b18cdbf11cd199c305d78f5f82d97143027af45cfb6a873dff3fafa9f5405` |
| External archive receipt | `44b52bcef3c2124b6aa5a973bbb79fd394c463c7fb58e2df00c500fd5f13b75c` |

These hashes identify this local proof. A later source revision changes
the printed source on page 94. The normalized comparison against the
72-page baseline reported the intended new title, additional pages and
changed spreads. It returned the difference status 4. Do not treat the
redesign as an equivalent refactor.

## What was checked

- Inspected the front and back, all 47 facing spreads and selected details
  using the exported previews and independent Poppler renders. Adjusted
  the PIOLITE enlargement on 33, dark-page contrast on 68, robot photo
  ground on 84 and credit spacing. Reviewed the altered pages again.
- Checked the 08, 16 and 84 cover destinations, 11 index rows, hero link,
  six chapter shortcuts, 20 PDF bookmarks, printed starts, lab listing
  and waveform. Checked linked picture credits for repeated crops.
  Both the PDF renders and page previews on 91 and 93 decoded to the two
  company homepages. No historical server photography remains in use.
- The alternative four-page opening produced another 96-page proof.
  Adding an exercise spread produced 98 pages. All three strict builds
  passed with no rehearsal flags. Checked the crossing details on 9,
  new pages 12–13, shifted listing and waveform on 74–75, and reference
  on 96. The 98-page edition is a local editing fixture.
- Ran the separate synthetic stress command with a control and ten probes.
  Adding copy, a long caption or a page displaced following spreads. All
  three forced aspect ratios revealed a need to recompose the figure.
  The long code token triggered a width warning. The title probe exposed
  a literal heading on the feature opener. After linking the heading to
  the article record, the same overlong title survived extraction and
  caused a visible page-budget alert. These are deliberate perturbations.
  The production proof stayed at 96 pages with no such warnings.
- The 36-page R1 excerpt and 38-page full-plate companion both contained
  zero raster images. Match each figure number to the same physical plate
  number. The [figure inventory](../../issues/000/articles/retrosoc/spotlight.json)
  uses one-based positions within the feature. The checked upstream
  `dev` head still matched [963b5c7e](https://github.com/retroSoC/retroSoC/tree/963b5c7ead70dc68551df8fa4aaafaf12fe36c90).
  This remains a report on project records. No local TINY or MINI run was claimed.
- The 85-test discovery run passed after updating the allocation, insert
  and wrapped attribution checks. The three original failures came from
  an offset that was now valid, an insert identified by distance from the
  back and a space that became a line break. Verify the protected workflow
  separately when a PR is authorized.

## Experiments

The [tool lab](../../examples/rtl-to-gds/README.md) ran on a pinned Linux
amd64 ORFS filesystem isolated from the network. The upstream sky130hd Ibex
example completed through GDS. Blit's two divider runs used the same RTL,
SDC, platform and extraction code. The [snapshot](../../issues/000/assets/tools/flow.json)
records 186 mapped cells including 33 flops, 43 placement rows, 3,764 µm
of routed wire and 1,338 router vias. Detailed route iterations reported
68, 28, 7 and 0 errors. Worst setup and hold slacks were +80.6531 ns and
+0.480522 ns at the typical 25 °C, 1.80 V corner. These values describe
a constrained digital exercise. They do not qualify a part for manufacture.

KLayout read both streams. The extracted geometry, timing, counts and all
other recorded file digests matched. Only GDS library and structure
timestamps differed in 43 of 49,636 records.

| Stream | SHA-256 |
| --- | --- |
| Source for the article | `29efe06aa65f248f35015257b4306dae85719d7a7b97ec9c41e6f68371b37a77` |
| Second run in the same tool image | `606119e4d89336941033eae48e3018cbb06bcf65cdd5151eb15ead6b87836b3e` |

The test host used the inner script directly. The Docker wrapper was not
run. The magazine build itself has no dependency on the physical design
toolchain. Reproduce the other exercises from the root with Icarus 13.0,
vvp and Yosys 0.58 available for the probe.

```sh
python scripts/check_examples.py 000 --json
python examples/blink/probe.py
python examples/pathfinding/layers.py
python examples/face/face.py --play
python examples/face/face.py --json --pbm build/000/faces
```

- The grid exercise took 17 moves with 46 expanded nodes against 55.
  In the two-layer model the optimal cost changed from 13 to 17 as
  the price per via increased from 2 to 5.
- HALF values 1, 4 and 7 produced periods of 2, 8 and 14 clocks. Changing
  the comparison by one count caused the first failures at edges 1, 4
  and 7. The deterministic mutation used no model service or agent transcript.
- The timed terminal demo and three monochrome files matched the published
  48 × 32 frames. Each uses 192 bytes. No actual robot firmware, display
  model or hardware behavior was inferred.

## Recovery and editorial limits

Archived 49 public downloads outside both repositories on the same
computer. In an empty working copy without Git or cached inputs,
`fetch_assets.py 000 --offline --cache` restored all 49. The strict
rebuild verified without warnings. The exported PNGs matched byte for
byte except page 94, which bears the source revision. An off-machine
restore is still required.

The desk dates news to 2026-12-18. Refresh it at the real cutoff. The
ECOS board tour is a photographic reading guide. The die annotations
await confirmation. The terminal demo is an independent software
exercise. No matching product photography was adopted without a
documented grant. See the [SpacemiT notice](https://www.spacemit.com/legal-notice).
The K3 carrier retains its Apache notice. The C910 example shows a TH1520.
SO-101 and Reachy Mini retain explicitly labeled conceptual drawings.

## Editorial decision

On 18 December 2026 the editor approved the 96-page public proof identified
above for integration into main after CI passes. This decision covers the
reviewed issue layout and content. The [open evidence list](../../PLAN.md)
tracks technical review and the remaining publication checks. Use the
[session guide](../READER-REVIEW.md) for further reader feedback.
The publication date remains unset. Publication was expressly withheld.
