#import "../layout.typ": *
#import ("/templates/sections/" + item("layout").template + ".typ"): *
#import "../assets/atlas.typ": cross
#let a = item("layout")
#import "/templates/journal.typ": journal
#let page-body=journal.with("cover")
#let leaf=page-body.with(a.section,[Reading the ECOS layout],tint:sea)
#let visit(t,body)=page-body(a.section,t,tint:sea,body)
#let panel-title(n, words) = {
  let i=int(n)-1
  let has-locator=i < 4
  let w=if has-locator {109mm} else {136mm}
  block(height:if has-locator {23mm}else{18mm},width:136mm)[
    #let focus=("Perimeter","Clock","Array","Rows","Layers","Evidence").at(i)
    #box(inset:(x:2.1mm,y:1.05mm),fill:black,label([#n   /   #focus],color:acid,size:9pt))
    #h(2mm)#label(if i < 4 {[ECOS layout   /   Reading guide]}else{[Blit   /   Teaching example]},color:sea,size:9pt)
    #v(2mm)
    #context {
      let width=measure(big("Anton",32pt,upper(words)),width:300mm).width
      big("Anton",calc.min(32pt,32pt*(w/width)),upper(words),color:black)
    }
    #if has-locator {
      let (x,y)=((.44,.97),(.18,.18),(.60,.20),(.43,.52)).at(i)
      point(115,0,picture(cover-art.die,width:20mm))
      let px=115+x*20
      let py=y*19.91
      point(px - 1.45,py - 1.45,circle(radius:1.45mm,stroke:.7pt+ray))
      point(110,py,line(length:(px - 111.45)*1mm,stroke:1pt+sea))
    }
  ]
  v(3mm)
}
#let crop(x,y,w,h,scale) = detail-window(cover-art.die,(x,y),w*1mm,h*1mm,scale*1mm)
#let marked(x,y,h,scale,tx,ty,leftward:false) = {
  let tip = ((tx - x)*scale*1mm,(ty - y)*scale*1788/1796*1mm)
  let sign = if leftward {-1} else {1}
  let delta(dx,dy) = (tip.first()+sign*dx*1mm,tip.last()+dy*1mm)
  block(width:136mm,height:h*1mm)[
    #place(top+left,crop(x,y,136,h,scale))
    #for (c,t) in ((black,.97mm),(ray,.63mm)) {
      place(top+left,curve(curve.move(delta(-27,-12)),curve.cubic(delta(-20,-16),delta(-8,-9),tip),
        curve.move(delta(-4,-.85)),curve.line(tip),curve.line(delta(-.9,-4)),
        stroke:(paint:c,thickness:t,cap:"round",join:"round")))
    }
  ]
}
#let observe(words) = {
  v(1.7mm)
  die-credit(words)
  v(4mm)
}
#page-body(a.section,[Open silicon],fill:black,tint:acid,dark:true)[
  #bookmark(a)
  #set text(fill:white)
  #let (first, second) = title-parts(a, a.break_after)
  #big("Anton",55pt,first,color:white)
  #v(.4mm)
  #big("Anton",55pt,second,color:acid)
  #v(2.6mm)
  #intro[Put a finger on a single rectangle. What would convince you that it holds a bit of memory?]
  #v(2.6mm)
  #block(height:97mm)[#place(top+left,dx:-16mm,crop(.06,.036,168,97,254))]
  #v(1.7mm)
  #die-credit[Upper edge of the cover image. Follow the same layout on the next pages.]
  #v(2.6mm)
  #pair([
    #label([Start with an observation],color:acid)
    #v(2mm)
    Some stripes span a rectangular block. Others break into short bands. Compare their spacing before trying to name a circuit.
  ],[
    #label([Then make a prediction],color:acid)
    #v(2mm)
    Two copies of a block should have matching outlines, even if one is rotated or reflected. How would you test that in another view?
  ])
  #v(1fr)
  #author-bio(a)
]
#pagebreak(weak:true)
#leaf[
  #big("Anton",33pt,[MEET THE ECOS CHIP])
  #v(2mm)
  #picture(cover-art.die,width:136mm)
  #observe[Full view at the orientation used on the cover. The color key belongs to the original display. There is no physical scale here.]
  #pair([
    #subhead[Keep your bearings]
    Start at the large square in the upper left. Travel clockwise around the outer row of rectangles. When you reach the bottom edge, count the rows of repeated blocks just inside it.
  ],[
    #subhead[Know the source]
    ECOS supplied this rendered image. The four cover names are editorial identifications awaiting design confirmation. These pages use them to explain what to check. They do not identify a particular R1 model.
  ])
]
#pagebreak(weak:true)
#visit([Inside the Chip])[
  #panel-title("01",[The pad ring])
  #intro[How does a signal leave the die and reach a circuit board? Start at the perimeter and look for a repeating shape.]
  #v(4mm)
  #marked(.19,.795,65,328,.44,.97)
  #observe[Bottom edge. The arrow lands on the repeated perimeter band. Follow the boundary sideways to find the next unit.]
  #pair([
    #subhead[Walk the edge]
    A pad cell can provide a place for an electrical connection to the world outside the die. Depending on the design, nearby circuitry may protect the interface or drive the load. Some positions can carry a supply or a return instead of a data signal.

    Count the obvious red rectangles in a short run. Pick a corner and try the same method there. A turn in the routing or a change in the cell type can break the pattern. A count from the screenshot is a hypothesis.

    #v(3mm)
    #press-line([Try it],[Mark three neighboring positions. Write down one visible fact and one question for the pad list.])
  ],[
    #crop(.834,.835,66,51,405)
    #caption([Turn])[Right-hand corner, same ECOS image. The lines bend around the edge.]
    #v(3mm)
    #subhead[Find the missing link]
    To map one pad to a package terminal, ask for a pad list and the bonding drawing for the same revision. The package can rearrange signals. Reading along the edge alone cannot give you a board pinout.
  ])

]
#pagebreak(weak:true)
#visit([Clock reference])[
  #panel-title("02",[Where the clock begins])
  #intro[Can you tell where a clock comes from by looking at a square? Start with its boundary, then look for the evidence.]
  #v(4mm)
  #marked(.022,.023,65,294,.18,.18,leftward:true)
  #observe[The cover marks this square PLL. Find it by its border even if the colors change.]
  #pair([
    #subhead[Listen for a beat]
    A phase-locked loop adjusts an oscillator when its feedback edges drift relative to a reference. A divider in the feedback path lets the oscillator run faster than the reference.

    Put a divide-by-four block in the feedback path. In lock, four oscillator cycles correspond to one reference cycle.
  ],[
    #subhead[Why a separate square?]
    A cell placer could disturb the internal geometry of some circuits. Designers can build a block separately, then supply its outline and pin locations.

    Compare the pitch on either side of the border. The colors of the surrounding bands cannot tell you which ones carry power or provide isolation.
  ])
  #v(1fr)
  #block(width:frame,height:19mm,fill:rgb("#e4f4ef"))[
    #point(3,3.2,label([Example   /   Locked loop],color:sea))
    #point(3,9.2,text(size:9pt)[No ECOS frequency is implied.])
    #for (j,cycles) in (1,4).enumerate() {
      let y=7+j*7.3
      point(54,y - 3.7,label(if j==0 {[Reference]}else{[Oscillator]},size:8.4pt,color:sea))
      let w=53/cycles
      for k in range(cycles){
        let x=80+w*k
        for (px,py,dx,dy) in ((x,y,0,-3.6),(x,y - 3.6,w*.5,0),(x+w*.5,y - 3.6,0,3.6),(x+w*.5,y,w*.5,0)){
          point(px,py,line(end:(dx*1mm,dy*1mm),stroke:1pt+sea))
        }
      }
    }
  ]
  #v(3mm)
  #grid(columns:(32mm,1fr),gutter:3mm,label([Ask the designer],color:sea,size:10pt),[
    Which instance is this? Trace the reference input and output in the design hierarchy before assigning a clock source or ratio.
  ])
]
#pagebreak(weak:true)
#visit([Inside the Chip])[
  #panel-title("03",[A sea of memory])
  #marked(.335,.019,79,288,.60,.20)
  #observe[Upper array. Pick the marked block and compare its striped interior with its neighbors. The cover calls these RAM macros.]
  #pair([
    #subhead[Reuse is visible]
    A memory macro is a reusable block with a defined footprint and interface. An implementation team can place several copies of one macro. Each copy can receive a different address selection while the geometries inside look alike.

    Trace one outline on transparent paper. Slide it along the row. Does it line up with the next outline? Mirror it and try the lower row. Notice the narrow gaps between groups as well as the repeated shapes themselves.
  ],[
    #subhead[Count bits with care]
    For a capacity estimate you need the number of instances, words per instance and bits per word.
    #v(1.4mm)
    #block(fill:rgb("#e4f4ef"),inset:2.4mm,width:100%)[
      #label([Example   /   Four memories],color:sea)
      #v(1.1mm)
      #display(12.1pt,[4 × 256 × 32 bits   =   4 KiB],color:sea)
    ]
    #v(1.2mm)

    None of those numbers follows from the colored stripes. Extra circuitry for repair, checking or decoding can take space too. A large rectangle need not store more user data than a smaller rectangle in another design.
  ])
  #v(1fr)
  #block(width:100%,inset:3.5mm,fill:acid)[
    #subhead[Open the hierarchy]
    #source("hier")[Look one level down in KLayout.] Match a reference name to its instances and transformations. Confirm the memory organization in the macro documentation before filling in the arithmetic.
  ]
]
#pagebreak(weak:true)
#visit([Cell placement])[
  #panel-title("04",[The standard cell fabric])
  #marked(.245,.28,79,270,.43,.52)
  #observe[Center field. The label points inside the orange region. This is the editorial target, with no individual gate boundaries resolved at this scale.]
  #pair([
    #subhead[From expressions to rows]
    Start with a single logic expression. A synthesis tool chooses cells that implement it from a library. A placer assigns those instances legal sites, often in rows with a common height. A router then connects their pins.

    Now look at the field between the larger blocks. Unlike a memory macro, a patch of logic can contain many different small instances. At this zoom level those differences can disappear into a texture.
  ],[
    #subhead[Change the question]
    Is the orange shape a boundary, a selection or geometry from a particular layer? A screenshot with no layer list cannot answer that. To identify cells, obtain the placement database, select an instance and read its library master.

    At the Tool Bench we have a design whose inputs you can inspect. Compare the register names in its netlist with their physical instances. Keep its results separate from the ECOS artwork.
  ])
  #v(1fr)
  #grid(columns:(1fr,1fr,1fr),gutter:2mm,..(([Synthesis],[Cells]),([Placement],[Sites]),([Routing],[Wires])).map(t=>block(width:100%,fill:rgb("#e4f4ef"),inset:2mm)[
    #label(t.first(),color:sea,size:8.8pt)#h(1fr)#display(10pt,t.last(),color:ink)
  ]))
  #v(3mm)
  #press-line([Take it to the bench],[#footlink("tools")[From RTL to GDS   /   page #page-ref("tools")] #h(1mm) See the floorplan and routes of the small counter used in this issue.])
]
#pagebreak(weak:true)
#visit([Inside the Chip])[
  #panel-title("05",[Following the metal])
  #intro[Two strips overlap in a top view. Can you turn the corner without leaving the conductor?]
  #v(4mm)
  #pair(cross(),cross(via:true))
  #cap("A")[Separate teaching geometry. A V1 cut joins M1 and M2 on the right. The ECOS image does not supply these layer assignments.]
  #v(5mm)
  #pair([
    #subhead[Find the missing shape]
    Imagine a thin sheet of insulation under the horizontal strip. In the left picture it separates the metal levels at this crossing. In the right picture a conducting path through that insulation connects them.

    Cover the little square with a fingertip. You have changed what you can see. You have changed nothing in the design database.
  ],[
    #subhead[Follow both ends]
    Two wires that pass at different heights could still meet somewhere else. To decide, follow them to the next branch or extract the connections with a technology-specific rule set.

    A layout-versus-schematic check compares the extracted network with the intended one. The colored marks are useful for finding a question to ask that check.
  ])
  #v(1fr)
  #picture("klayout",width:100%)
  #caption([B   /   KLayout export])[A separate Blit exercise using synthetic layers 1/0, 2/0 and 3/0. The small cut appears only on the right. The scale bar belongs to this exercise.]
  #links("layers","lvs")
]
#pagebreak(weak:true)
#visit([Lab exercise])[
  #panel-title("06",[Read it yourself])
  #pair([
    #picture("wafer",width:66mm,height:60mm,fit:"cover")
    #caption([C   /   Wafer])[General illustration. #photo-credit("wafer") This photograph is unrelated to the ECOS layout.]
  ],[
    #subhead[Choose your evidence]
    A wafer photograph shows repeated dies. A layer viewer lets you inspect the geometry inside one design. A netlist names the components and their connections. Each resolves a different question.

    Start with the controlled crossing experiment on the facing page. Its two examples differ by exactly one cut.
  ])
  #v(5mm)
  #step(1,[Make the pair])
  In a Python environment with the optional KLayout package, run the command below from the magazine checkout. The saved teaching export was made with version 0.30.4.
  #v(2.3mm)
  #code-panel("python examples/layout/crossings.py")
  #v(4mm)
  #step(2,[Hide one layer])
  Open the generated layout in KLayout. Find the top cell and the third layer. Switch its visibility off. Both crossings should now look alike. Turn it back on and find the extra box. Compare what you saw with the prediction you made on the facing page.
  #v(4mm)
  #step(3,[Write one reproducible observation])
  Record the cell name, the layer and datatype pairs, a pair of endpoints and the particular crossing you inspected. For a real design also record the revision, the process layer map and the connectivity rules. A second reader should be able to retrace your steps.
  #v(1fr)
  #block(fill:black,inset:4mm,width:100%)[
    #open-guide(block(width:100%)[
      #label([Next   /   #guide-start],color:acid,size:11pt)
      #v(1.8mm)
      #text(fill:white)[#text(size:9pt,weight:700,guide.title)   /   How do six projects fit together?]
    ])
  ]
]
