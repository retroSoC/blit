#import "../layout.typ": *
#let a = item("tools")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "../assets/tools/geometry.typ": chip,run
#let leaf = department.with(issue.id, a)
#let sdc = read("/"+a.evidence.last())
#let flow-script = read("/"+a.program)
#let capture = read("/"+a.evidence.first())
#let config = read("/"+a.evidence.at(1))
#let stat(n,u) = block[
  #display(22pt,n,color:yellow)
  #v(1.8mm)
  #label(u,color:white)
]
#leaf(dark:true)[
  #bookmark(a)
  #label([Lab notebook   /   01     SKY130 HD],color:yellow,size:11pt)
  #v(2mm)
  #big("Bungee",42pt,upper(a.title),color:white)
  #v(3mm)
  #intro[One output and two inputs. We followed a small counter from its first line of Verilog to a physical design you can inspect.]
  #v(4mm)
  #grid(columns:(94mm,1fr),gutter:4mm,chip(width:94mm),[
    #stat(str(run.mapped),[Mapped cells])
    #v(6mm)
    #stat(str(run.rows),[Placement rows])
    #v(6mm)
    #stat([#run.wire µm],[Routed wire])
    #v(6mm)
    #stat(str(run.vias),[Router vias])
  ])
  #v(2mm)
  #small[01   /   Blit’s blink block. KLayout read the final GDS. Blue, amber and green show the first three metal drawings. Pink and violet show upper metals. White marks first-level vias.]
  #v(4mm)
  #pair([
    #label([Start at the output],color:yellow)
    #v(2mm)
    One bit remembers whether the LED is on. Another 32 bits count clocks. Each transition that looks instantaneous in simulation becomes a trip through cells and wires.
  ],[
    #label([Follow the files],color:yellow)
    #v(2mm)
    We used the #source("orfs",strong[OpenROAD flow]) with the #source("orfs-platform",strong[sky130hd platform]). All images in this story come from one run. The square is our digital block, separate from the ECOS chip.
  ])
  #v(1fr)
  #author-bio(a)
]
#pagebreak(weak:true)
#leaf[
  #tool("01","Yosys","1_2_yosys.v")
  #intro[What does it cost to remember the state of a blinking light? Read the declaration before counting the cells.]
  #v(4mm)
  #code-panel(read("/"+item("blink").example.rtl).trim(),title:[Shared input   /   blink.v])
  #v(4mm)
  #pair([
    #subhead([Find the width],color:carbon)
    The source declares an integer counter. In this run the mapped netlist contains #run.flops flip-flops of type #code[dfxtp_1]. Thirty-two hold the count and one holds the output. The counter uses far more storage than a designer would need for this particular half-period.

    Search for #code[.Q(led)] in the netlist. The flip-flop drives a wire with the same name as the output port. Follow its input back to the logic that decides when to toggle it.
  ],[
    #subhead([Count at the right stage],color:carbon)
    We ran Yosys 0.68+post, revision #code[a5af9d690], inside a pinned flow. The statistics list #run.mapped mapped cells. They implement arithmetic, comparison and reset behavior.

    #takeaway([An earlier snapshot],[
      The separate failure probe uses #source("yv",strong[Yosys 0.58]) and stops after process conversion and optimization. Its six intermediate operators are a different count. A single operator can map to many cells.
    ])
  ])
  #links("yosys","primer")
]
#pagebreak(weak:true)
#leaf[
  #tool("02","Floorplan","2_1_floorplan.odb")
  #intro[Before a cell has an address, the placer needs a supply of legal addresses. It gets them from rows of sites.]
  #v(4mm)
  #pair([
    #chip(view:"floor",width:66mm)
    #caption([02   /   Rows],color:carbon)[Site rows from the floorplan DEF. Stroke thickness is illustrative.]
  ],[
    #chip(view:"cells",width:66mm)
    #caption([03   /   Placement],color:carbon)[Final instance bounds. Gold marks registers, rose clock cells and green other logic. Fillers and decaps are omitted.]
  ])
  #v(4mm)
  #pair([
    #subhead([Read the coordinate system],color:carbon)
    We requested a 140 µm square with a 10 µm core margin on each side. The floorplan describes distances in thousandths of a micrometer. Its first row starts at (#(run.origins.first()/1000), #(run.origins.last()/1000)) µm. The grid shifted the origin slightly.

    Each row has #run.sites sites on a #run.pitch nm pitch. Multiply those numbers to find how far one row extends. The next row is flipped to let neighboring cells line up their supply rails.
  ],[
    #subhead([Compare the two drawings],color:carbon)
    The right view uses bounds read from the finished stream. You can now see where the counter bits clustered. The gaps between cells leave room for routing. It also reflects our choice of a generous starting square.

    The finish report gives an instance area of #run.area µm² and utilization of #calc.round(run.util*100,digits:2)%. A different core area would change that percentage even if synthesis chose the same cells.
  ])
  #v(1fr)
  #code-panel(config.split("\n").filter(l=>l.contains("_AREA =")).join("\n"),title:[Requested boundaries   /   micrometers])
]
#pagebreak(weak:true)
#leaf[
  #tool("03","Routing","5_route.odb")
  #intro[Begin with the lower metal levels. Then add the upper layers without moving the viewport.]
  #v(4mm)
  #let region = "5000 11900 13000 9800"
  #pair(chip(view:(0,1,5),area:region),chip(area:region))
  #caption([04   /   Same window],color:carbon)[Left, metals 1 and 2 plus the cuts between them. Right, the same area with metals 3–5 visible. The geometry comes from the final stream. Colors are editorial.]
  #v(4mm)
  #table(columns:(auto,1fr,1fr,1fr,1fr),inset:2.2mm,stroke:none,
    fill:(x,y)=>if y==0 {carbon} else {yellow},
    text(fill:white)[Router iteration],..run.passes.enumerate().map(((n,v))=>text(fill:white,str(n))),
    [*Reported violations*],..run.passes.map(n=>strong(str(n))))
  #v(4mm)
  #pair([
    #subhead([A path with constraints],color:carbon)
    Moving between layers costs a via. Passing close to another line can break a spacing rule. The global router chooses regions. The detailed router then needs particular tracks, widths and legal cuts.

    Look for a wire that seems to stop. Turn on the adjacent layer. Is there a cut where the line ends? A neighboring wire of the same color might be a completely different signal.
  ],[
    #subhead([Watch the count fall],color:carbon)
    The first detailed routing iteration reported #run.passes.first() violations. Later passes repaired conflicts until the router reported #run.drc. The run log gives #run.wire µm of wire and #run.vias vias.

    #takeaway([Scope],[
      Zero here is the detailed router’s final count. Foundry verification and checks against an independently extracted circuit would require separate evidence.
    ])
  ])
  #v(1fr)
  #strip([Compare scales],[The classroom routing exercise starts on page #link((page:page-of(item("classroom"),offset:4),x:0pt,y:0pt),page-ref("classroom",offset:4)).],fill:carbon)
]
#pagebreak(weak:true)
#leaf[
  #tool("04","Timing","6_finish.rpt")
  #intro[An answer in nanoseconds is only useful alongside the clock, library and input assumptions that produced it.]
  #v(4mm)
  #code-panel(sdc.trim(),title:[Input   /   clock.sdc])
  #v(4mm)
  #block(width:100%,fill:carbon,inset:5mm)[
    #pair(stat([+#run.setup ns],[Worst setup slack]),stat([+#run.hold ns],[Worst hold slack]))
    #v(3mm)
    #text(fill:white,size:9pt)[OpenROAD finish report   /   typical library   /   25 °C   /   1.80 V]
  ]
  #v(4mm)
  #pair([
    #subhead([Follow the LED output],color:carbon)
    In our maximum-delay report the path starts at the LED register and ends at the output port. The timing engine accounts for the launch clock, the register and the path to the port. It also has to leave the external system its output allowance.

    For setup, compare required time with arrival time. A positive margin means the path arrives early enough under the specified conditions. We gave the block a relaxed 83.333 ns clock period, roughly 12 MHz.
  ],[
    #subhead([Now check the short path],color:carbon)
    A hold check asks how soon the value may change after an edge. The short-path margin can be much smaller. Inspect that report separately, even when the setup number looks comfortable.

    #takeaway([Repeat with care],[
      Change the period in a separate run and keep both reports. The tool may choose different cells or place them differently. Recheck the endpoints before subtracting two slack numbers.
    ])
  ])
  #v(1fr)
  #small[*Evidence boundary*   /   These are calculations on a routed digital design at the indicated corner. No board frequency, chip speed or manufactured device was measured.]
]
#pagebreak(weak:true)
#leaf[
  #tool("05","KLayout","6_final.gds")
  #grid(columns:(82mm,1fr),gutter:4mm,chip(area:"7000 12000 7800 7800",width:82mm),[
    #subhead([05   /   Count the layers],color:carbon)
    We opened #code[6_final.gds] with KLayout #run.klayout. The top cell is #code(run.top). The database unit is one nanometer.

    Find the blue first metal (68/20), the amber second metal (69/20) and the small white cuts (68/44). The drawing layers here follow the technology file in the pinned platform.
  ])
  #v(4mm)
  #subhead([Repeat the run],color:carbon)
  Use a Linux x86-64 Docker host and run this command from the checkout. The wrapper pins the tool image, creates a fresh directory and prints its location.
  #v(2mm)
  #code-panel("sh "+a.program)
  #v(1mm)
  #small[Image digest   /   #code(flow-script.split("sha256:").last().slice(0,16))   ·   Capture   /   #code(capture.split("\n").find(s=>s.starts-with("import klayout")))]
  #v(3mm)
  #pair([
    We ran the inner script in an isolated Linux root built from the same image. A repeat reproduced the extracted paths and report values. The GDS bytes differed only in library and structure timestamp records.
  ],[
    Open the stream under #code[blit/results/sky130hd/blink/base/]. Load the platform’s layer information. Hide the cut layer. Now repeat the separate teaching experiment on page #page-ref("layout",offset:6).
  ])
  #v(1fr)
  #small[*First GDS digest, prefix*   /   #code(run.sha256.at("6_final.gds").slice(0,20))   ·   ORFS #code[1ee90fe7a]   ·   OpenROAD #code[e545fa7c8a]]
  #links("flow","layers")
]
