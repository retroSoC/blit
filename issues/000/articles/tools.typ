#import "/templates/reading.typ": article-page, reading-page, anchor
#import "../layout.typ": *
#let a = item("tools")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "../assets/tools/geometry.typ": chip,run
#let leaf(body,dark:false)=article-page(a.section,a.title,dark:dark,fill:if dark {carbon}else{rgb("#fffdf5")},tint:if dark {yellow}else{carbon},[
  #if dark {set text(fill:white); body} else {body}
])
#let tool(n,title,file)={
  block(width:136mm,height:19mm)[
    #point(0,0,block(width:15mm,height:14mm,fill:yellow,align(horizon+center,display(23pt,n,color:carbon))))
    #point(19,1.4,big("Anton",29pt,upper(title),color:carbon))
    #point(80,1,block(width:56mm,align(right,[
       #label([sky130hd],color:carbon)
       #v(1.3mm)
       #text(font:mono,weight:600,size:9.15pt,fill:carbon,file)
    ])))
    #for i in range(5) {
      point(i*27.6,15.8,rect(width:25.6mm,height:.65mm,fill:if i==int(n)-1{carbon}else{rgb("#d7d5cb")}))
    }
  ]
}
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
  #small[#text(weight:700,fill:yellow)[01   /   BLINK]   Blit’s blink block. KLayout read the final GDS. Blue, amber and green show the first three metal drawings. Pink and violet show upper metals. White marks first-level vias.]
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
  #block(width:frame,inset:3.2mm,fill:carbon)[
    #label([Shared input   /   blink.v],color:yellow)
    #h(1fr)#label([Count the state bits],color:white)
    #v(1.8mm)
    #set text(font:mono,size:8.6pt,ligatures:false,fill:white)
    #set par(leading:5.45pt,spacing:0pt)
    #for s in read("/"+item("blink").example.rtl).trim().split("\n"){
      let state=s.contains("output reg led") or s.contains("integer count")
      box(text(fill:if state {yellow} else {white},s))
      linebreak()
    }
  ]
  #v(4mm)
  #pair([
    #subhead([Find the width],color:carbon)
    The #cite("primer")[source] declares an integer counter. In this run the mapped netlist contains #run.flops flip-flops of type #code[dfxtp_1]. Thirty-two hold the count and one holds the output. The counter uses far more storage than a designer would need for this particular half-period.

    Search for #code[.Q(led)] in the netlist. The flip-flop drives a wire with the same name as the output port. Follow its input back to the logic that decides when to toggle it.
  ],[
    #subhead([Count at the right stage],color:carbon)
    We ran #cite("yosys")[Yosys] 0.68+post, revision #code[a5af9d690], inside a pinned flow. The statistics list #run.mapped mapped cells. They implement arithmetic, comparison and reset behavior.

    #takeaway([An earlier snapshot],[
      The separate failure probe uses #source("yv",strong[Yosys 0.58]) and stops after process conversion and optimization. Its six intermediate operators are a different count. A single operator can map to many cells.
    ])
  ])

]
#pagebreak(weak:true)
#let record-page(n,title,file,body) = reading-page(a.section,a.title,
  fill:rgb("#fffdf5"),fg:carbon,accent:carbon)[
  #grid(columns:(14mm,1fr,auto),gutter:3.4mm,align:horizon,
    block(width:14mm,height:13mm,fill:yellow,align(horizon+center,display(22pt,n,color:carbon))),
    big("Anton",29pt,upper(title),color:carbon),
    align(right,[
      #text(font:mono,size:8.7pt,fill:rgb("#595950"))[sky130hd]
      #v(1.35mm)
      #text(font:mono,size:9.5pt,weight:600,fill:carbon,file)
    ]))
  #v(5mm)
  #set text(size:10pt)
  #body
]
#record-page("02","Floorplan","2_1_floorplan.odb")[
  #block(height:13mm,width:136mm)[
    #intro[Each row gives the placer a set of legal addresses for cells.]
  ]
  #pair([
    #chip(view:"floor",width:66mm)
    #caption([02   /   Rows],color:carbon)[Sites from the floorplan DEF. Line widths are illustrative.]
  ],[
    #chip(view:"cells",width:66mm)
    #caption([03   /   Placement],color:carbon)[Final bounds. Gold marks registers, rose marks clock cells and green marks other logic. Fillers and decaps omitted.]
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
#record-page("03","Routing","5_route.odb")[
  #block(height:13mm,width:136mm)[
    #intro[What connects when the upper metal layers come into view?]
  ]
  #let region = "5000 11900 13000 9800"
  #pair(chip(view:(0,1,5),area:region),chip(area:region))
  #caption([04   /   Same window],color:carbon)[Left, metals 1–2 and the cuts between them. Right, metals 3–5 added. Geometry from the final stream, colors by Blit.]
  #v(4mm)
  #block(fill:carbon,width:136mm,inset:(x:4mm,y:3mm))[
    #set text(fill:white)
    #label([Reported violations    /    Detailed routing],color:yellow)
    #v(2mm)
    #grid(columns:(1fr,1fr,1fr,1fr),gutter:2mm,
      ..run.passes.enumerate().map(((k,t))=>[
        #display(22pt,str(t),color:if k==3 {yellow}else{white})
        #h(1mm)#text(font:mono,size:8.3pt)[PASS #k]
        #v(1.8mm)
        #block(width:29mm,height:1.7mm,fill:rgb("#46535c"))[#if t>0 {point(0,0,rect(width:29mm*t/run.passes.first(),height:1.7mm,fill:yellow))}]
      ]))
    #v(2.6mm)
    #text(size:9.5pt)[Zero is the router’s last count. Foundry checks and independent circuit extraction need separate evidence.]
  ]
  #v(6mm)
  #pair([
    #subhead([A path with constraints],color:carbon)
    Moving between layers costs a via. Passing close to another line can break a spacing rule. The global router chooses regions. The detailed router then needs particular tracks, widths and legal cuts.

    Look for a wire that seems to stop. Turn on the adjacent layer. Is there a cut where the line ends? A neighboring wire of the same color might be a completely different signal.
  ],[
    #subhead([Watch the count fall],color:carbon)
    The first detailed routing iteration reported #run.passes.first() violations. Later passes repaired conflicts until the router reported #run.drc. The run log gives #run.wire µm of wire and #run.vias vias.

    #v(2mm)
    #link((page:page-of(item("classroom"),offset:4),x:0pt,y:0pt),anchor([Routing exercise → #page-ref("classroom",offset:4)],carbon))
  ])
]
#pagebreak(weak:true)
#leaf[
  #tool("04","Timing","6_finish.rpt")
  #intro[An answer in nanoseconds is only useful alongside the clock, library and input assumptions that produced it.]
  #v(4mm)

  #block(width:100%,fill:carbon,inset:5mm)[
    #pair(stat([+#run.setup ns],[Worst setup slack]),stat([+#run.hold ns],[Worst hold slack]))
    #v(3mm)
    #text(fill:white,size:9.55pt)[OpenROAD finish report   /   typical library   /   25 °C   /   1.80 V]
  ]
  #v(4mm)
  #code-panel(sdc.trim(),title:[Input   /   clock.sdc])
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

    The layer numbers come from the pinned platform. Find each color in the window.
    #v(3mm)
    #for (tone,title,num) in ((rgb("#357ac2"),"Metal 1","68/20"),(rgb("#f9ba40"),"Metal 2","69/20"),(white,"Cuts","68/44")){
      block(width:100%,inset:(x:2mm,y:1.6mm),fill:carbon,above:1pt,below:0pt)[
        #box(width:2mm,height:2mm,fill:tone) #h(1mm)#label(title,color:white)
        #h(1fr)#text(font:mono,size:8.5pt,fill:white,num)
      ]
    }
  ])
  #v(4mm)
  #subhead([Repeat the run],color:carbon)
  Use a Linux x86-64 Docker host and run this command from the checkout. The #cite("flow")[wrapper] pins the tool image, creates a fresh directory and prints its location.
  #v(2mm)
  #code-panel("sh "+a.program)
  #v(1mm)
  #small[Image digest   /   #code(flow-script.split("sha256:").last().slice(0,16))   ·   Capture   /   #code(capture.split("\n").find(s=>s.starts-with("import klayout")))]
  #v(3mm)
  #pair([
    We ran the inner script in an isolated Linux root built from the same image. A repeat reproduced the extracted paths and report values. The GDS bytes differed only in library and structure timestamp records.
  ],[
    Open the stream under #code[blit/results/sky130hd/blink/base/]. Load the platform’s #cite("layers")[layer information]. Hide the cut layer. Now repeat the separate teaching experiment on page #page-ref("layout",offset:6).
  ])
  #v(1fr)
  #small[*First GDS digest, prefix*   /   #code(run.sha256.at("6_final.gds").slice(0,20))   ·   ORFS #code[1ee90fe7a]   ·   OpenROAD #code[e545fa7c8a]]

]
