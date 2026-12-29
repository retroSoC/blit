#import "../layout.typ": *
#let a = item("blink")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "/templates/journal.typ": journal
#let leaf=journal.with("workshop",a.section,a.topics.first(),tint:marine,fill:rgb("#f4fbff"))
#import "../assets/workshop/divider.typ": divider, sample
#import "../assets/circuit.typ": circuit
#import "../assets/trace.typ": chart
#let rtl = read("/" + a.example.rtl).trim()
#let bench = read("/" + a.example.testbench)
#leaf[
  #bookmark(a)
  #opener(a)
  #intro[A clock can tick millions of times between flashes. Watch a divider at work, one simulated edge at a time.]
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
  #v(1fr)
  #author-bio(a)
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
#import "/templates/pilot.typ": *
#import "../assets/trace.typ": rows
#let pencil=rgb("#102e40")
#let oxide=rgb("#9f3520")
#let glint=rgb("#ffe385")
#let pad=rgb("#f4fbff")
#let sky=rgb("#b4d7e6")
#let pen-title(x,y,w,sz,t)=banner(x,y,w,sz,marine,t,face:"Kalam",wt:700)
#plate(pad,[
  #mark(11,9,marine,[WORKSHOP   /   04     BLINK.V])
  #pen-title(10,18,145,34pt,[Write the divider])
  #slab(10,36,94,95,white)
  #for (i,line) in rtl.split("\n").enumerate() {
    let y=40+i*4.94
    if line.contains("count == HALF - 1") {slab(10,y - 1,94,5.1,glint)}
    else {pen(10,y+3.7,104,y+3.7,sky,t:.32pt)}
    point(13,y,box(text(font:mono,ligatures:false,size:9.65pt,fill:pencil,line)))
  }
  #for (y,head,note) in (
    (37,[Start at zero],[Hold #code[rst] high for a rising edge. That clears both registers. Release this synchronous reset before the next rising edge.]),
    (72,[Test for three],[With HALF = 4 the old count is 3 on edge 4. Clear and toggle together. Testing for 4 costs an extra clock.]),
    (105,[Check the range],[Use a positive integer. The signed 32-bit counter fits the 12 MHz example.])
  ) {
    ribbon(109,y,12.7pt,oxide,head)
    words(109,y+6,48,if y==105 {22} else {29},10.1pt,pencil,note)
  }
  #pen(101,95.6,106,95.6,oxide,t:1.3pt)
  #pen(106,95.6,106,74,oxide,t:1.3pt)
  #pen(106,74,108,74,oxide,t:1.3pt)
  #pen-title(10,138,145,22pt,[05    Make the test check itself])
  #words(11,149,146,11,10.4pt,pencil,[At the repository root, compile with SystemVerilog enabled in #cite("icarus")[Icarus Verilog]. Then run the simulation with #code[vvp].])
  #slab(10,160,148,16,pencil)
  #mark(13,163.5,white,"iverilog -g2012 -o sim "+a.example.rtl+" "+a.example.testbench,sz:9.1pt)
  #mark(13,170,glint,"vvp sim",sz:9.1pt)
  #mark(11,181,oxide,[C   /   SAMPLE ORDER],sz:8.2pt)
  #pen(54,182,157,182,marine,t:1pt)
  #for (x,t) in ((54,"Falling"),(88,"Rising"),(123,"+1 ns")) {
    point(x,180.65,circle(radius:1.35mm,fill:marine))
    slab(x+3.5,180,21,5,pad)
    mark(x+4,181,marine,t,sz:8.5pt)
  }
  #words(11,188,146,12,10.4pt,pencil,[Drive reset on falling edges. Wait for the rising edge, then allow 1 ns for updates to settle before comparing both registers. Spacing in C is schematic.])
  #ribbon(11,203,12.2pt,marine,[Predict the output])
  #words(11,209,70,19,10.3pt,pencil,[Divide the active edge number by HALF. An odd integer quotient means the LED is high. The test uses this rule.])
  #mark(11,229,oxide,bench.split("\n").find(line=>line.contains("expected =")).trim(),sz:9.7pt)
  #ribbon(87,203,12.2pt,marine,[Check the verdict])
  #words(87,209,70,24,10.3pt,pencil,[*PASS* includes a second reset while the LED is high. A mismatch stops the test and reports the failing edge. Compare your first ten edges with figure D.])
  #folio-line(true,[WORKSHOP   /   VERILOG],pencil,marine)
])
#pagebreak(weak:true)
#plate(pad,[
  #mark(11,9,marine,[WORKSHOP   /   06     HALF = 4])
  #pen-title(10,18,146,32pt,[Read the first ten edges])
  #slab(0,36,168,76,white)
  #let dx=12.4
  #let x(i)=33+i*dx
  #for (i,r) in rows.enumerate(){
    let flip=i>0 and r.led!=rows.at(i - 1).led
    if flip {slab(x(i),36,dx,76,glint)}
    pen(x(i),36,x(i),112,sky)
    for (y,s) in ((42,r.edge),(77,r.count)) {
      put(x(i),y,dx,align(center,slug(s,if flip {oxide} else {pencil},sz:12pt)))
    }
    for (y,name,c) in ((67,"rst",marine),(104,"led",oxide)) {
      let level=if r.at(name)=="1" {y - 12} else {y}
      pen(x(i),level,x(i+1),level,c,t:2.1pt)
      if i>0 and r.at(name)!=rows.at(i - 1).at(name) {pen(x(i),y - 12,x(i),y,c,t:2.1pt)}
    }
  }
  #for (y,n) in ((42,"EDGE"),(60,"rst"),(77,"count"),(97,"led")) {mark(11,y,pencil,n,sz:11pt)}
  #words(11,116,146,12,9.4pt,marine,[*D   /   Simulation at 10 ns per clock.*  Read each column after the rising edge settles. Edge 0 samples reset. The LED rises at 4 and falls at 8. We took no hardware measurements.])
  #pen-title(10,130,146,24pt,[Four ticks on, four ticks off])
  #words(11,141,145,14,11pt,pencil,[Four ticks make 40 ns. Two such intervals give an 80 ns cycle at 12.5 MHz, fast enough to look steady. Try #code("-Ptb.HALF=7") before the filenames. Predict the next two flips, then rerun.])
  #let columns=(11,39,82,128)
  #for (k,title) in ("HALF","FIRST TWO FLIPS","CLOCKS / CYCLE","PERIOD").enumerate(){
    mark(columns.at(k),159,marine,title,sz:8.8pt)
  }
  #for (k,n) in (1,4,7).enumerate(){
    let y=168+8*k
    if n==4 {slab(9,y - 2.4,150,8,glint)}
    pen(10,y - 2.4,158,y - 2.4,sky)
    for (i,entry) in (str(n),[#n and #(2*n)],str(n*2),[#(20*n) ns]).enumerate(){
      mark(columns.at(i),y,pencil,entry,sz:10.3pt)
    }
  }
  #pen(10,189.6,158,189.6,sky)
  #ribbon(11,195,12.8pt,oxide,[One clock out?])
  #words(11,201,70,24,10.1pt,pencil,[Count from reset. The first active edge takes 0 to 1 unless HALF is 1. A sample taken too early may still show the old output.])
  #ribbon(87,195,12.8pt,oxide,[Try the limit])
  #words(87,201,70,24,10.1pt,pencil,[With HALF = 1 every active edge should flip the LED. This catches a one-cycle lag. For a board, recalculate HALF from its actual clock.])
  #put(11,228,146,[#ref("icarus")#h(1fr)#label([A deliberately late counter   /   page #page-ref("agent-harness",offset:2)],color:marine)])
  #folio-line(false,[WORKSHOP   /   TIMING],pencil,marine)
])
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
  #grid(columns:(1fr,1fr),gutter:4mm,
    ..(("Published condition",trial.original),("Temporary edit",trial.mutation)).map(k=>block(fill:glint,width:100%,inset:3.6mm)[
      #label(k.first(),color:oxide,size:11pt)
      #v(2mm)
      #text(font:mono,size:10pt,fill:pencil,k.last())
    ]))
  #v(5mm)
  #instruction(8,[Run both experiments])
  These commands use the repository root. You need Python, Yosys and Icarus Verilog with its runtime. The second command builds the modified source in a temporary directory.
  #v(2mm)
  #code-panel("python scripts/check_examples.py 000\npython examples/blink/probe.py")
  #v(4mm)
  #label([First failing sample from each edited run],color:marine,size:11pt)
  #v(2mm)
  #for (i,n) in trial.failures.enumerate() {
    block(width:136mm,fill:if i==1{glint}else{white},inset:2mm,above:0pt,below:0pt)[
      #text(font:mono,size:9.6pt,fill:pencil,n)
      #h(1fr)#if i==1 {label([Edge 4],color:oxide)}
    ]
  }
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
