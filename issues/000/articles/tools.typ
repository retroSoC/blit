#import "../layout.typ": *
#import "../assets/stages.typ": stage
#let article = item("tools")
#let entry(n, title, file, url, body) = {
  line(length: 100%, stroke: .75pt+ink)
  v(2.3mm)
  grid(columns: (32mm, 1fr), gutter: 5mm, stage(n), [
    #display(19pt, title)#h(1fr)#text(fill: plum, code(file))
    #v(1.2mm)
    #body
    #v(1.3mm)
    #ref(url)
  ])
}
#page-body(article.section, [Toolbox])[
  #set par(leading: 6.1pt, spacing: 6.3pt)
  #set text(size: 9.5pt)
  #let title = title-parts(article, 2)
  #display(40pt, title.first())
  #v(-.5mm)
  #display(40pt, title.last(), color: plum)
  #v(2mm)
  #text(size: 12pt, weight: 700)[You inherited a folder of design files. Which one can tell you where the logic ended up? Try these three stops.]
  #v(3mm)
  #entry(1, [Yosys], "1_synth.v", "yosys")[
    *Which cells drive this output?* Synthesis translates a hardware description into a network of cells and wires. In the synthesized Verilog, find an output port. Follow the connected net back to the instance that drives it. You have a logical path. Its physical length is still unknown. If a name has vanished, an optimization may have merged the logic into another cell.
  ]
  #v(3mm)
  #entry(2, [OpenROAD], "5_route.odb", "flow")[
    *Where did those cells go?* Placement assigns locations. Routing finds physical paths between pins. Open the routed database in the OpenROAD GUI, select a net and compare its path with the straight line between its endpoints. A detour may be the first clue to an obstacle. Check the neighboring cells before deciding what forced the turn.
  ]
  #v(3mm)
  #entry(3, [KLayout], "6_final.gds", "layers")[
    *Which shapes made it into the layout?* Open the GDS file and load the project’s layer properties. Hide one metal layer, then restore it. The shapes change on screen because you changed a view. The geometry in the file stays put. Save the layer settings with your notes so a classmate can reproduce the view.
  ]
  #v(3mm)
  #block(fill: lilac, inset: 3.5mm, width: 100%)[
    #label[Where to find these files]
    #v(1mm)
    These names come from the #source("flow")[*OpenROAD Flow Scripts tutorial*] for Ibex on #code[sky130hd]. Look under #code[results/sky130hd/ibex/base/]. Your flow version and design configuration can change the paths. This is a reading guide to the documented example.
  ]
]
