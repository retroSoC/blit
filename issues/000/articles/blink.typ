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
#import "/templates/pilot.typ": *
#import "../assets/trace.typ": rows
#let pencil=rgb("#102e40")
#let oxide=rgb("#9f3520")
#let glint=rgb("#ffe385")
#let pad=rgb("#f4fbff")
#let sky=rgb("#b4d7e6")
#let lab-step(y,n,txt) = {
  mark(0,y+1.5,oxide,page-number(n),sz:11pt)
  banner(9,y,127,20pt,marine,txt,face:"Kalam",wt:700)
}
// One complete active-high cycle. Labels count edges, not nanoseconds.
#let cycle = block(width:frame,height:39mm,above:0pt,below:0pt)[
  #slab(0,0,136,39,white)
  #mark(3,3,marine,[DESIGN TARGET    /    12 MHz])
  #put(84,3,48,align(right,slug([1 BLINK PER SECOND],pencil)))
  #slab(4,11,64,16,pencil)
  #slab(68,11,64,16,glint)
  #for (i,title) in ("OFF","ON").enumerate() {
    let x=4+64*i
    let c=if i==0 {white} else {pencil}
    ribbon(x+4,15.8,22pt,c,title)
    words(x+23,15,39,9,10.2pt,c,[*6,000,000*\ rising edges],lead:3.3pt)
  }
  #for x in (4,68,132) {pen(x,27,x,30,marine,t:1pt)}
  #mark(4,32,marine,[0 s])
  #put(43,32,50,align(center,slug([0.5 s   /   TOGGLE],oxide)))
  #put(94,32,38,align(right,slug([1 s   /   REPEAT],marine)))
]
#leaf[
  #bookmark(a)
  #block(width:frame,height:215.8mm,above:0pt,below:0pt)[
    #put(0,0,136,opener(a))
    #words(0,41,136,12,12.9pt,pencil,[It takes two changes of state to make a blink. How many clock ticks should pass between them?],wt:650)
    #lab-step(58,1,[Pick a rate])
    #point(0,69,cycle)
    #words(0,113,65,32,10pt,pencil,[At 12 MHz the clock ticks 12 million times each second. To blink once a second, split that count in two. Set #code[HALF] to 6,000,000.],lead:.56em)
    #words(70,113,66,32,10pt,pencil,[The divider flips its output every #code[HALF] rising edges. For a quick simulation, set #code[HALF] to 4. You can follow all eight ticks of a cycle on paper.],lead:.56em)
    #pen(0,141,136,141,marine,t:1pt)
    #point(0,146,picture("diode",width:28mm,height:33mm,fit:"cover"))
    #words(0,184,136,5,8.5pt,marine,[#label([Red LED],color:marine,size:8.5pt)   /   #photo-credit("diode")])
    #ribbon(33,146,11.8pt,marine,[GATHER YOUR TOOLS])
    #words(33,153,49,40,9.65pt,pencil,[Use an editor, Icarus Verilog with SystemVerilog support and #code[vvp]. Get the module and testbench from #code[examples/blink/]. Open a terminal at the repository root.],lead:.52em)
    #ribbon(87,146,11.8pt,marine,[OPTIONAL HARDWARE])
    #words(87,153,49,40,9.65pt,pencil,[For a board test, you’ll need a development board, a clock, an LED and a series resistor. Check the board documentation before wiring anything.],lead:.52em)
    #put(0,196,136,author-bio(a))
  ]
]
#pagebreak(weak:true)
// The circuit caption and its notes stay with step 2. If they need more
// space, move step 3 as one unit. Use one origin per step for the callouts.
#let circuit-caption = block(width:frame,above:0pt,below:0pt)[
  #cap("A")[*Active-high example.* Current flows from the output through the resistor and the LED, from anode (A) to cathode (K), then to ground.]
]
#let transitions(y) = [
  #lab-step(y,3,[Count the transitions])
  #mark(108,y+2,oxide,[HALF = 4])
  #point(0,y+11,divider)
  #for i in range(4,17,step:4) {
    let x=22+(i - 1)*6.8
    slab(x - 1.6,y+13,3.2,25,glint.transparentize(64%))
    point(x - .8,y+31.2,circle(radius:.8mm,fill:oxide))
  }
  #put(0,y+48,136,cap("B")[*Idealized timing.* Count the first rising edge after reset as one. The LED flips on edges 4, 8, 12 and 16. One cycle spans eight ticks.])
  #pen(0,y+64,136,y+64,sky)
  #ribbon(0,y+68,11.8pt,marine,[TRY IT ON PAPER])
  #words(0,y+75,65,26,9.9pt,pencil,[Write 0, 1, 2, 3 on a slip of paper. Point to zero. Advance on each rising edge. At three, flip the slip on the next edge and return to zero.],lead:.52em)
  #ribbon(70,y+68,11.8pt,marine,[WHAT DID YOU COMPARE?])
  #words(70,y+75,51,28,9.9pt,pencil,[Three. The divider tests that old count, then clears the counter and flips the output.],lead:.51em)
  #point(123,y+82,picture("led",width:13mm))
]
#leaf[
  #context {
    let notes = calc.max(55,45 + measure(circuit-caption).height/1mm)
    let combined = notes + 51 + 109.8 <= 216
    block(width:frame,height:if combined {215.8mm} else {(notes+51)*1mm},
          breakable:false,above:0pt,below:0pt)[
      #lab-step(0,2,[Draw the current path])
      #point(0,11,circuit)
      #point(0,43,circuit-caption)
      #ribbon(0,notes+4,11.6pt,marine,[FOLLOW THE SYMBOL])
      #words(0,notes+11,65,39,9.85pt,pencil,[
        #set par(spacing:8pt)
        The bar marks the cathode. The arrows show light leaving the LED. If a board connects the LED and resistor to a supply, pulling the pin low may light the LED.

        Sketch your board’s circuit beside A. Will a high output turn it on?
      ],lead:.5em)
      #slab(70,notes,66,51,marine)
      #ribbon(73.6,notes+4,11.6pt,rgb("#9afaff"),[BEFORE YOU WIRE IT])
      #words(73.6,notes+11,58.8,38,9.7pt,white,[
        #set par(spacing:7pt)
        Check for a built-in resistor. Use pin voltage, LED forward voltage and target current to size a resistor. Check worst-case current against both ratings.

        Verify the pin mapping, I/O voltage and clock constraint. This simulation assigns no board pins.
      ],lead:.47em)
      #if combined {transitions(notes+58)}
    ]
    if not combined {
      block(width:frame,height:109.8mm,breakable:false,above:0pt,below:0pt,transitions(7))
    }
  }
]
#pagebreak(weak:true)
#let step-title(n,t)={block(width:frame,height:11mm,above:0pt,below:0pt,lab-step(0,n,t))}
#let pen-title(x,y,w,sz,t)=banner(x,y,w,sz,marine,t,face:"Kalam",wt:700)
#plate(pad,[
  #mark(11,9,marine,[WORKSHOP   /   BLINK.V])
  #mark(10,22,oxide,[04],sz:11pt)
  #pen-title(19,18,136,31pt,[Write the divider])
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
  #point(11,138,step-title(5,[Make the test check itself]))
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
  #folio-line(true,[WORKSHOP   /   VERILOG],pencil,marine,folio-y:242.1)
])
#pagebreak(weak:true)
#plate(pad,[
  #mark(11,9,marine,[WORKSHOP   /   HALF = 4])
  #mark(10,22,oxide,[06],sz:11pt)
  #pen-title(19,18,136,31pt,[Read the first ten edges])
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
  #folio-line(false,[WORKSHOP   /   TIMING],pencil,marine,folio-y:242.1)
])
#pagebreak(weak:true)
#leaf[
  #brush([Break it, then fix it],size:36pt)
  #v(4mm)
  #intro[You have a passing divider. Can you recognize a failure from just one line of output?]
  #v(4mm)
  #let trial = json("../assets/tools/bench.json")
  #step-title(7,[Write a prediction])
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
  #step-title(8,[Run both experiments])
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
  #step-title(9,[Read from the right])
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
  #step-title(10,[Find three nets])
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
  #block(width:frame,inset:3mm,fill:white)[
    #grid(columns:(1fr,1fr,1fr),gutter:5mm,..("Board revision","Clock frequency","HALF").map(s=>[
      #label(s,color:marine,size:10.4pt)
      #v(6.5mm)
      #line(length:100%,stroke:.55pt+marine)
    ]))
  ]
  #v(4mm)
  #kit([A result a second person could repeat])[
    Record the board revision, constraints, clock source, divider parameter and programming tool. Save the build report. If you later measure a period, keep the instrument settings and trace with it. This issue records simulated LED transitions and a separate ASIC implementation exercise.
  ]
  #v(1fr)
  #small[Next   /   #footlink("hardware")[Read the ECOS board on page #page-ref("hardware")]. Use its markings to build a list of questions for the schematic.]
]
