#import "../layout.typ": *
#let a = item("tools")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/stages.typ": stage
#import "../assets/tools/routes.typ": route
#import "../assets/atlas.typ": cross
#let data = json("../assets/tools/bench.json")
#leaf(dark:true)[
  #opener(a)
  #intro[You inherited a folder of design files. Which one can tell you where the logic ended up? Try these three stops.]
  #v(4mm)
  #for (i,(name,path,words)) in (
    ("Yosys","1_synth.v",[Find the output in a synthesized netlist. Follow its driver and mark each register that separates a value from the next clock edge.]),
    ("OpenROAD","5_route.odb",[Locate the placed cells and the metal between them. Compare a long detour with a short connection in the next row.]),
    ("KLayout","6_final.gds",[Open the final geometry. Check the layer list and the hierarchy before trying to explain a patch of color.])
  ).enumerate() {
    rule(color:yellow)
    v(1.5mm)
    grid(columns:(32mm,1fr),gutter:5mm,stage(i+1),[
      #display(18pt,name,color:white)#h(1fr)#text(fill:yellow,code(path))
      #v(2mm)
      #words
    ])
    v(1.5mm)
  }
  #v(3mm)
  #pair([
    #picture("board",width:26mm,height:23mm,fit:"contain")
  ],[
    #subhead([A different destination],color:yellow)
    A design targeting an FPGA can start from the same Verilog. It takes a different route from here. Look for a bitstream for the chosen board instead of a file for a chip factory.
  ], widths:(27mm,1fr))
  #v(1fr)
  #text(fill:ink,panel([Where to find these files],fill:yellow)[
    These names come from the #source("flow")[*OpenROAD Flow Scripts tutorial*] for Ibex on #code[sky130hd]. Look under #code[results/sky130hd/ibex/base/]. Paths depend on your configuration. The stage icons are conceptual. We will use separate, smaller examples to practice two of the operations.
  ])
]
#pagebreak(weak:true)
#leaf[
  #tool("01","Yosys","1_synth.v")
  #intro[Find the logic that drives a pin. Leave questions about distance until the cells have addresses on the die.]
  #v(3mm)
  #pair([
    #subhead([Start at the output],color:carbon)
    Synthesis translates a hardware description into a network of cells and wires. In the synthesized Verilog, find an output port. Follow the connected net back to the instance that drives it. If a name has vanished, an optimization may have merged the logic into another cell.

    For a smaller experiment, use the counter on page #page-ref("blink", offset:2). It has a single output called #code[led]. What does it take to keep that one bit unchanged for several clock cycles and then flip it?
  ], [
    #subhead([Read the passes],color:carbon)
    Our command reads the source and selects the top module. The #code[proc] pass converts procedural behavior into structural logic. The optimizer simplifies the result. Finally #code[stat] counts the objects still present in this intermediate design.

    Notice where we stopped. We have yet to choose a target cell library. A single addition at this level could turn into many gates. A register cell can hold multiple bits.
  ])
  #v(3mm)
  #code-panel(data.command.split("; ").join("\n"),title:[Yosys #data.yosys   /   Interactive commands from the repo root])
  #v(3mm)
  #pair([
    #subhead([Local result],color:carbon)
    #table(columns:(1fr,12mm),stroke:none,fill:(i,j)=>if calc.even(j) {rgb("#fff2bd")},
      ..data.cells.pairs().map(((kind,n))=>(code(kind),str(n))).flatten())
    #small[Generic cell counts from the Blit divider.]
  ], [
    #takeaway([One operator, many gates])[
      Find the adder and the equality test. Look at the increment and comparison in the source. Now try to identify the inverter. The line that complements the LED is only one character longer than an assignment that copies it.
    ]
  ])
  #links("yosys","primer","yv")
]
#pagebreak(weak:true)
#leaf[
  #tool("02","OpenROAD","5_route.odb")
  #pair([
    #subhead([Where did the cells go?],color:carbon)
    Placement assigns locations. Routing finds physical paths between pins. In a routed database you can inspect both, which makes it a good place to test a hunch about distance.

    Take a net with two endpoints and sketch a line between them. Check the neighborhood before looking at its route. What lies between the two pins? Are there large blocks, dense rows of cells or areas where a particular metal layer is unavailable?
  ],[
    #subhead([A useful wrong guess],color:carbon)
    The sketch below assumes that the pink rectangle blocks the selected routing layer. A direct horizontal line would run through it. Add two vertical jogs to clear the block and you get a longer path with the same endpoints.

    Another layer might let the router cross above the obstacle. That choice can require vias. The cheapest route depends on the available layers and rules.
  ])
  #v(3mm)
  #pair(route(),route(routed:true))
  #caption("Plan view")[Conceptual comparison. Gray cells stay put. The dashed yellow line shows separation. The solid line shows one possible route on a restricted layer.]
  #v(3mm)
  #pair([
    #subhead([Read the database],color:carbon)
    In the documented Ibex flow, locate the routed database and its matching reports. Open the design in the OpenROAD GUI. Choose one net and trace its segments. Record the endpoints and which routing layers appear.

    To explain a bend, check the blockages and neighboring routes. An empty-looking space can contain a restriction.
  ],[
    #takeaway([Matching revisions])[
      A placement picture from one run and a congestion report from another can make a persuasive but misleading pair. Record the design, platform, configuration and run directory together.

      This page follows the upstream example. No full Ibex placement or routing run was performed for this issue.
    ]
  ])
  #links("flow")
]
#pagebreak(weak:true)
#leaf[
  #tool("03","KLayout","6_final.gds")
  #picture("klayout",width:100%)
  #caption("Actual viewer export")[KLayout 0.30.4, original teaching geometry. Look for a smaller outlined square inside the crossing on the right. The scale bar is 2 micrometers. This teaching layout uses no foundry rules.]
  #v(3mm)
  #pair([
    #subhead([From shapes to a question],color:carbon)
    The final GDS contains geometry. To find your bearings, choose the top cell and load the project’s layer properties. Read each layer and datatype pair. A familiar display color alone tells you very little about the meaning of a shape.

    In our export, two rectangles cross at each location. The drawing uses 1/0 and 2/0 for the strips. Only the second crossing contains a small box on 3/0. Imagine the box marks a via. Which way could you turn there?

    Hide the third layer. Both crossings should now look alike. Turn the layer back on and check that the small box returns.
  ],[
    #cross(via:true)
    #caption("Compare")[Our conceptual key from the cover story. In a real design you need the process map and extraction rules.]
    #v(3mm)
    #subhead([Replay the drawing],color:carbon)
    The optional Python script draws rectangles, writes a GDS file and opens it in a KLayout view. It saves the exported image beside that file. Inspect the geometry yourself or change the size of the small box in a working copy.
  ])
  #v(2mm)
  #code-panel("python examples/layout/crossings.py")
  #v(2mm)
  #small[Requires the optional klayout Python package. The magazine builds from the saved export. The examples on these pages have no shared physical implementation.]
  #links("layers","hier","lvs")
]
