# Follow the divider from RTL to GDS

The [Tool Bench article](../../issues/000/articles/tools.typ) follows the
same [divider](../blink/blink.v) used in Workshop. The experiment builds
a digital block with the [sky130hd platform](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/tree/1ee90fe7a1193170f59c69f67efd7c32da777b1f/flow/platforms/sky130hd).
It has no pad frame, board assignment or measured operating frequency.
The cover image and the R1 drawings describe separate designs.

## Run the example

Use a Linux amd64 host. From the checkout root, the optional Docker
launcher is `sh examples/rtl-to-gds/run.sh`. Inspect the [script](run.sh)
before running it. It creates an empty working directory, copies the
divider and flow files, mounts only that directory at `/work` and disables
network access in the container. Fetching the tools requires network
access unless the image is already available. Keep the output location
printed at startup. Each run uses a new directory.

The editorial run executed the inner commands in an isolated Linux
filesystem unpacked from the same amd64 image. The Docker launcher itself
still needs a test on a Docker host. The image digest is
`sha256:335d2afe99f06a211f4b91f9acafdf994e2b19f3fd016c179202076c6a8e3970`.
ORFS revision `1ee90fe7a` included Yosys `0.68+post a5af9d690`, OpenROAD
`26Q4-3723-ge545fa7c8a` and the KLayout Python database module `0.30.14`.
We ran the upstream sky130hd Ibex design through finish as a separate
environment check. See the [ORFS tutorial](https://openroad-flow-scripts.readthedocs.io/en/latest/tutorials/FlowTutorial.html)
for the sequence of operations.

Inside that tool environment put `blink/blink.v` and `rtl-to-gds/` under
`/work`. Use a fresh workspace with a writable home directory and run

```sh
sh /work/rtl-to-gds/run.sh --inside
```

[config.mk](config.mk) requests a 140 µm square die, a 10 µm core margin and a placement density of 0.38.
[clock.sdc](clock.sdc) requests an 83.333 ns period and 2 ns input and
output delays. This timing exercise and the 10 ns simulation clock serve
different purposes. The launcher explicitly requests four CPU workers.

## Read the evidence

Under the printed directory, use the same `sky130hd/blink/base` subpath
in the three work trees under `blit/`.

| Tree | Files | What to check |
| --- | --- | --- |
| results | `1_2_yosys.v`, `2_1_floorplan.odb`, `5_route.odb`, `6_final.gds` | Find the LED register. Compare the floorplan and stream extents. |
| reports | `synth_stat.txt`, `6_finish.rpt` | Mapped instances, flop type, path endpoints, corner and slack |
| logs | `5_2_route.json`, `5_2_route.log`, `6_report.json` | Iterations, wire length, vias and final timing |

[The extractor](capture.py) reads the floorplan DEF and opens the final
stream with KLayout. It checks the top cell, units, grid and extents.
It exports rows, instance bounds and six layer/datatype selections. The
[page renderer](../../issues/000/assets/tools/geometry.typ) supplies display
colors and viewports. The JSON contains the original run's digests.
Keep raw GDS, images, checkpoints and logs outside Git.

Compare a replay's `flow.json` to the [published inputs](../../issues/000/assets/tools/flow.json).
Check all fields, including the paths. Investigate changed hashes against
the underlying files before updating an illustration. For this proof the
two runs agreed on the complete geometry and report data. The two stream
digests differed. Of 49,636 GDS records, only 43 library and structure
timestamp records changed. A zero final detailed-router count covers that
router's checks only. Fabrication sign-off and physical testing remain
outside this experiment.

The source and scripts use the repository's [MIT terms](../../LICENSE).
The upstream image and platform retain their respective licenses.
