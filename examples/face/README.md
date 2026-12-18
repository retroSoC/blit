# A face in pixels

Run from the checkout root in a terminal at least 96 columns wide.
The program has no dependencies beyond Python's standard library.

```sh
python examples/face/face.py --play
python examples/face/face.py --json --pbm build/000/faces
```

The two-second loop uses four exposures of three expressions. The first
command sleeps between frames, so real presentation times can vary.
The second writes three monochrome PBM files and prints the source bit
patterns and timings for the [Community Builds pages](../../issues/000/articles/community.typ).
The [stored data](../../issues/000/assets/community/frames.json) is checked
against that output. The program draws one 48 × 32 frame in 192 bytes.
A set bit means a lit pixel. Binary PBM uses one for black, so the exporter
inverts each byte when writing a file.

Change the blink duration and compare the impression with the original.
Changing one eye by one pixel should alter only its byte. Reset the duration
before checking the evidence. The ECOS photograph inspired the exercise.
The pixel count, controller, wiring and firmware of the photographed device
remain unverified. This program runs locally without accessing a device.
