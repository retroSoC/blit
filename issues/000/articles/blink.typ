#import "../layout.typ": *
#import "../assets/circuit.typ": circuit
#import "../assets/trace.typ": chart
#let article = item("blink")
#let lab = page-body.with(article.section, [Digital design], fill: ivory)
#let title = title-parts(article, 3)
#let listing = read("/" + article.example.rtl).trim()
#let program(s) = {
  set par(leading: 5.75pt, spacing: 0pt)
  set text(font: mono, size: 8.6pt, ligatures: false)
  for row in s.split("\n") { box(row); linebreak() }
}
#lab[
  #place(top + right, dx: 6mm, dy: -1.5mm, image("../assets/led.svg", width: 35mm, alt: "Red indicator LED illustration"))
  #display(43pt, title.first())
  #v(-1mm)
  #display(43pt, title.last(), color: plum)
  #v(1.5mm)
  #text(size: 12pt, weight: 700)[A counter turns fast clock edges into a slow pulse. Test it in simulation before choosing a board.]
  #v(2mm)
  #step(1)[Work out the half-period]
  #grid(columns: (1fr,1fr), gutter: 4mm, [
    A blink takes two changes. The light goes on, then off. If an output flips every #code[HALF] rising edges, a full cycle takes twice as many clocks.
  ], [
    Suppose the clock runs at 12 MHz. For one blink per second, set #code[HALF] to 6,000,000. To see the same counting rule in a short simulation, start with four.
  ])
  #v(1mm)
  #circuit
  #v(1mm)
  #cap("A")[*Active-high example.* Current flows from the output through the resistor and LED, anode (A) to cathode (K), to ground. Check the board schematic for an inverted LED or a built-in resistor.]
  #v(2mm)
  #step(2)[Write the divider]
  #grid(columns: (87mm,1fr), gutter: 4mm, [
    #block(width: 100%, fill: ink, inset: (x: 3.2mm, y: 3.6mm))[
      #label([blink.v   /   Verilog], color: gold)
      #v(1.3mm)
      #text(fill: white, program(listing))
    ]
  ], [
    #label[Start at zero]

    Hold #code[rst] high for a rising edge. This synchronous reset clears both registers. Release it before the next rising edge.

    #v(2mm)
    #label[Count to three]

    With #code[HALF = 4], the old count is 3 on the fourth edge. The two assignments schedule a clear and a toggle together. Testing against 4 would take an extra clock.

    #v(2mm)
    #label[Check the range]

    Use a positive integer for #code[HALF]. The signed 32-bit counter is large enough for the 12 MHz example.
  ])
]
#pagebreak(weak: true)
#lab[
  #step(3)[Make the test check itself]
  #grid(columns: (1fr, 1fr), gutter: 4mm, [
    Run these two commands at the repository root. #source("icarus")[#text(fill: sea, weight: 700)[Icarus Verilog]] builds the simulation with SystemVerilog enabled, then #code[vvp] runs it.
  ], [
    The test drives reset at falling edges. It checks both registers 1 ns after each rising edge so that the updates have settled.
  ])
  #v(1mm)
  #block(fill: ink, width: 100%, inset: 3mm)[
    #text(fill: white, program("iverilog -g2012 -o sim " + article.example.rtl + " " + article.example.testbench + "\nvvp sim"))
  ]
  #v(1mm)
  #grid(columns: (1fr, 1fr), gutter: 4mm, [
    #label[Predict before you run]

    At edge #code[n] after reset, integer division by #code[HALF] counts toggles. An odd result means the LED is high. Here is the testbench rule.

    #code(read("/" + article.example.testbench).split("\n").find(s => s.contains("expected =")).trim())
  ], [
    #label[Read the verdict]

    #code[PASS] means the checks completed, including a second reset while the LED was high. A mismatch stops the test and reports the failing edge.
  ])
  #v(2mm)
  #step(4)[Read the first ten edges]
  #chart
  #v(1.5mm)
  #cap("B")[*Simulation, 10 ns clock.* Each column shows the settled state for one rising edge. Shaded columns mark toggles. Edge 0 samples reset. #text(font: "Noto Sans SC", weight: 450)[示例数据，不代表真实测量。]]
  #v(2mm)
  #grid(columns: (1fr,1fr), gutter: 4mm, [
    #label[Why does it look steady?]

    The LED rises at edge 4 and falls at edge 8. Four 10 ns clocks give a 40 ns half-period. An 80 ns cycle gives a frequency of 12.5 MHz. The light would look steady.

    #v(1.2mm)
    Try changing the parameter with #box(code("-Ptb.HALF=7")) on the compile line. Predict the next two transitions, then rerun the simulation.
  ], [
    #block(width: 100%, fill: gold, inset: 3mm)[
      #label[Before you wire it]

      Size the resistor using the pin voltage, LED forward voltage and target current. Check worst-case current against both ratings. Verify the pin mapping, I/O voltage and clock constraint for your board.
    ]
  ])
  #v(2mm)
  #label[Compare your run   /   10 ns per clock]
  #v(1.2mm)
  #set text(size: 8.6pt)
  #table(columns: (1fr, 1.5fr, 1.3fr, 1.2fr), inset: (x: 2mm, y: 1mm), stroke: none,
    fill: (x,y) => if y == 0 {plum} else if calc.odd(y) {rgb("#f3e8f3")},
    ..("HALF", "First two toggles", "Clocks per cycle", "Cycle time").map(s => label(s, color: white, size: 8.4pt)),
    ..(1,4,7).map(n => (str(n), [#n and #(n*2)], str(n*2), [#(20*n) ns])).flatten(),
  )
]
