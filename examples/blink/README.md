# Blink lab · Issue 000, pages 22–25

The [divider](blink.v) is Verilog. Its [self-checking bench](tb.sv) uses
SystemVerilog and is exercised with [Icarus Verilog](https://steveicarus.github.io/iverilog/usage/getting_started.html)
13.0. Both files use [MIT](../../LICENSE).

Run from the repository root after building Issue 000 so that the output
directory exists. The magazine uses the short output name `sim` for the
same two commands. The commands below keep generated files under the build tree.

```sh
iverilog -g2012 -o build/000/sim examples/blink/blink.v examples/blink/tb.sv
vvp build/000/sim +csv=build/000/trace-4.csv
```

To reproduce the other two rows of the table, compile with an override.

```sh
iverilog -g2012 -Wall -s tb -Ptb.HALF=1 -o build/000/blink-1.vvp examples/blink/blink.v examples/blink/tb.sv
vvp build/000/blink-1.vvp +csv=build/000/trace-1.csv
iverilog -g2012 -Wall -s tb -Ptb.HALF=7 -o build/000/blink-7.vvp examples/blink/blink.v examples/blink/tb.sv
vvp build/000/blink-7.vvp +csv=build/000/trace-7.csv
```

The parameter is a positive signed integer. The bench samples each rising
edge after a 1 ns settling delay on a 10 ns clock. It checks both registers
against quotient and remainder, resets while the LED is on and checks the
restart. A mismatch stops simulation with a nonzero exit.

At the default setting the LED changes on edges 4 and 8. One cycle takes
eight clocks. Compare `build/000/trace-4.csv` against the versioned figure
input with `git diff --no-index issues/000/assets/trace.csv build/000/trace-4.csv`.
Update that input only after verifying a deliberate change. The chart plots
the first ten rows. Its stepped traces represent sampled states.

The clock and active-high circuit are instructional examples. No board
pinout, hardware measurement or timing closure is implied.

## Reproduce the two related articles

Run `python examples/blink/probe.py` from the root with Yosys and Icarus on
PATH. The reviewed run used Yosys 0.58 and Icarus Verilog 13.0. It prints
the generic cell counts from page 15 and the three intentional failures
on page 20. Each failure uses a temporary copy with one predicate changed.
The original lab stays untouched. Compare the JSON with the
[stored result](../../issues/000/assets/tools/bench.json) before adopting
a new tool version. Generic cell counts may change between releases.
