#import "../layout.typ": *
#let a = item("blink")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/workshop/divider.typ": divider, sample
#import "../assets/circuit.typ": circuit
#import "../assets/trace.typ": chart
#let rtl = read("/" + a.example.rtl).trim()
#let bench = read("/" + a.example.testbench)
#leaf[
  #bookmark(a)
  #opener(a)
  #intro[A clock can tick millions of times before you see a light change. Build a divider and watch it slow down, one simulated edge at a time.]
  #v(3mm)
  #pair([
    #picture("diode",width:100%,height:85mm,fit:"cover")
    #caption([BENCH PHOTO],color:marine)[A red through-hole LED. Photo by #photo-credit("diode").]
  ],[
    #kit([Gather your tools])[
      A text editor, Icarus Verilog with SystemVerilog support and its #code[vvp] runtime are enough to run the experiment.

      Take both the module and the testbench from #code[examples/blink/] in the Blit source tree. Open a terminal at the repository root.

      *Optional hardware*   A development board, a clock, a suitable LED and a series resistor. Check the board documentation before wiring anything.
    ]
    #v(1.5mm)
    #align(right,picture("led",width:21mm))
  ])
  #v(4mm)
  #instruction(1,[Pick a rate])
  #pair([
    A blink takes two changes. The light goes on, then off. If the output flips every #code[HALF] rising edges, a full cycle takes twice as many clocks. Choose how frequently you want that cycle to repeat.
  ],[
    Suppose a clock runs at 12 MHz. For one blink per second, set #code[HALF] to 6,000,000. To see the same counting rule in a short simulation, start with four. You can trace every change on paper.
  ])
]
#pagebreak(weak:true)
#leaf[
  #instruction(2,[Draw the current path])
  #circuit
  #cap("A")[*Active-high example.* Current flows from the output through the resistor and LED, anode (A) to cathode (K), to ground. Check the board schematic for an inverted LED or a built-in resistor.]
  #v(4mm)
  #pair([
    #subhead([Follow the symbol],color:marine)
    In the drawing the bar marks the cathode. The two small arrows represent light leaving the device. A board with a prewired indicator may instead connect the resistor and LED to a supply. In that arrangement the pin can turn the LED on by pulling low.

    Sketch the connection for your particular board beside Figure A. Predict whether a register value of one will light the indicator.
  ],[
    #kit([Before you wire it])[
      Size the resistor using the pin voltage, LED forward voltage and target current. Check worst-case current against both ratings. Verify the pin mapping, I/O voltage and clock constraint for your board.

      This exercise verifies digital behavior in simulation. There is no board-specific pin assignment in the module.
    ]
  ])
  #v(4mm)
  #instruction(3,[Count the transitions])
  #divider
  #cap("B")[*Idealized timing.* The first rising tick after reset is edge one. At HALF = 4 the LED changes state at edges four, eight, twelve and sixteen. The tick marks are evenly spaced.]
  #v(3mm)
  #pair([
    Write four numbers on a slip of paper, starting with zero. Point to the first number. Each rising edge moves your finger to the next one. At three, turn the slip over and start at zero again.
  ],[
    Which number were you pointing to just before turning the paper? Three. That is the value to compare against when the module decides whether to clear the counter and toggle the output.
  ])
]
#pagebreak(weak:true)
#leaf[
  #block(breakable:false)[
    #instruction(4,[Write the divider])
    #pair([
      #code-panel(rtl, title:[blink.v   /   Verilog])
    ], [
      #subhead([Start at zero],color:marine)
      Hold #code[rst] high for a rising edge. This synchronous reset clears both registers. Release it before the next rising edge.

      #subhead([Count to three],color:marine)
      With #code[HALF = 4], the old count is 3 on the fourth edge. The two assignments schedule a clear and a toggle together. Testing against 4 would take an extra clock.

      #subhead([Check the range],color:marine)
      Use a positive integer for #code[HALF]. The signed 32-bit counter is large enough for the 12 MHz example.
    ], widths:(87mm,1fr))
  ]
  #v(2mm)
  #instruction(5,[Make the test check itself])
  #pair([
    Run these two commands at the repository root. #cite("icarus")[Icarus Verilog] builds the simulation with SystemVerilog enabled, then #code[vvp] runs it.
  ],[
    The test drives reset at falling edges. It checks both registers 1 ns after each rising edge so that the updates have settled.
  ])
  #v(2mm)
  #code-panel("iverilog -g2012 -o sim "+a.example.rtl+" "+a.example.testbench+"\nvvp sim")
  #v(2mm)
  #sample
  #cap("C")[Sampling order, with the intervals drawn for clarity. The test waits for the rising edge before starting the one-nanosecond delay.]
  #v(3mm)
  #pair([
    #subhead([Predict before you run],color:marine)
    At edge #code[n] after reset, integer division by #code[HALF] counts toggles. An odd result means the LED is high. Here is the testbench rule.

    #code(bench.split("\n").find(line=>line.contains("expected =")).trim())
  ],[
    #subhead([Read the verdict],color:marine)
    #code[PASS] means the checks completed, including a second reset while the LED was high. A mismatch stops the test and reports the failing edge.
  ])
]
#pagebreak(weak:true)
#leaf[
  #instruction(6,[Read the first ten edges])
  #chart
  #cap("D")[*Simulation, 10 ns clock.* Each column shows the settled state after a rising edge. Edge 0 samples reset. Shaded columns mark LED toggles. No hardware measurements were taken.]
  #v(3mm)
  #pair([
    #subhead([Why does it look steady?],color:marine)
    The LED rises at edge 4 and falls at edge 8. Four 10 ns clocks give a 40 ns half-period. An 80 ns cycle gives a frequency of 12.5 MHz. The light would look steady.

    #subhead([Try another value],color:marine)
    Add #box(code("-Ptb.HALF=7")) before the filenames on the compile line. Predict the next two transitions, then rerun the simulation.
  ],[
    #kit([One edge out?])[
      Check where you started counting. Edge zero samples reset. The first active edge advances the counter from zero to one unless your half-period is one.

      If you see the old output at the expected transition, check when you sampled it. A testbench can read a register too early.
    ]
  ])
  #v(4mm)
  #subhead([Compare your run   /   10 ns per clock],color:marine)
  #table(columns:(1fr,1.5fr,1.3fr,1.2fr),inset:(x:2mm,y:1.5mm),stroke:none,
    fill:(x,y)=>if y==0 {marine} else if calc.odd(y) {white},
    ..("HALF","First two toggles","Clocks per cycle","Cycle time").map(s=>label(s,color:white,size:8.6pt)),
    ..(1,4,7).map(n=>(str(n),[#n and #(n*2)],str(n*2),[#(20*n) ns])).flatten())
  #v(3mm)
  #pair([
    *One more check.* Try HALF = 1. A toggle belongs on every active edge. This makes a handy test for a one-cycle delay.
  ],[
    *Back at the bench.* Before attempting a physical build, calculate the divider setting again for your board’s actual clock.
  ])
  #v(3mm)
  #strip([Pass or fail?], [A deliberately late counter   /   see page #page-ref("agent-harness",offset:2)],fill:marine)
  #links("icarus")
]

#pagebreak(weak:true)
#leaf[
  #brush([Break it, then fix it],size:36pt)
  #v(4mm)
  #intro[You have a passing divider. Can you recognize a failure from just one line of output?]
  #v(4mm)
  #let trial = json("../assets/tools/bench.json")
  #instruction(7,[Write a prediction])
  #pair([
    With HALF set to four, list the old count seen by the circuit at the first four active rising edges. Circle the edge on which you expect the LED to change. The first old count is zero.
  ],[
    Now imagine that the comparator waits for four. Before running the test write down the first edge that can distinguish those two choices. What will the counter read one nanosecond later?
  ])
  #v(4mm)
  #pair(
    kit([Published condition],code(trial.original)),
    kit([Temporary edit],code(trial.mutation)))
  #v(5mm)
  #instruction(8,[Run both experiments])
  These commands use the repository root. You need Python, Yosys and Icarus Verilog with its runtime. The second command builds the modified source in a temporary directory.
  #v(2mm)
  #code-panel("python scripts/check_examples.py 000\npython examples/blink/probe.py")
  #v(4mm)
  #code-panel(trial.failures.join("\n"),title:[First failing sample from each edited run])
  #v(4mm)
  #instruction(9,[Read from the right])
  #pair([
    The last two numbers are the expected count and LED state. The middle line says the output should already be high at edge four. The counter still holds four instead of zero. That points us back to the condition.
  ],[
    The probe expects all three edited runs to fail. The ordinary lab expects all three originals to pass. Repeat the first command. If it now fails, check which file you edited before changing the bench.
  ])
  #v(1fr)
  #strip([Keep the evidence],[The harness story starts on page #page-ref("agent-harness")],fill:marine)
]
#pagebreak(weak:true)
#leaf[
  #brush([From simulation to hardware],size:29pt)
  #v(4mm)
  #intro[Prepare a one-page board plan. Leave a blank wherever the schematic or a device document still has to answer a question.]
  #v(4mm)
  #instruction(10,[Find three nets])
  #table(columns:(24mm,1fr,1fr),inset:2.3mm,stroke:none,fill:(x,y)=>if y==0 {marine} else if calc.odd(y){white},
    ..("RTL port","Find in the board files","Record before mapping").map(t=>label(t,color:white)),
    code("clk"),[Oscillator and clock path],[Frequency and period],
    code("rst"),[Push button or supervisor],[Polarity and synchronization],
    code("led"),[Indicator and resistor],[Active level and I/O bank])
  #v(4mm)
  #pair([
    #subhead([Pick the target],color:marine)
    This Verilog design needs programmable logic or a silicon design flow. A microcontroller board runs software. An LED on a Pico is a useful comparison for what the user sees, but a Pico firmware image cannot configure an FPGA.

    For an FPGA, match the board revision to its schematic and constraints. Check the pin names, voltage standard, output drive and current limit against the exact device and circuit.
  ],[
    #subhead([Count again],color:marine)
    A 10 ns test clock makes our waveform short enough to inspect. It says nothing about the oscillator on your desk. For one visible cycle per second, divide the board clock frequency by two to obtain HALF in clock ticks.

    A mechanical button may bounce or change between edges. Plan the input conditioning and reset synchronization for the chosen board before using it to control a synchronous circuit.
  ])
  #v(5mm)
  #kit([A result a second person could repeat])[
    Record the board revision, constraints, clock source, divider parameter and programming tool. Save the build report. If you later measure a period, keep the instrument settings and trace with it. This issue records simulated LED transitions and a separate ASIC implementation exercise.
  ]
  #v(1fr)
  #small[Next   /   #footlink("hardware")[Read the ECOS board on page #page-ref("hardware")]. Use its markings to build a list of questions for the schematic.]
]
