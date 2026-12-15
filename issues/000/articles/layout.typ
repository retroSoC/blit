#import "../layout.typ": *
#import "../assets/atlas.typ": cross
#let story = item("layout")
#let stop(num, title, body) = [
  #display(21pt, num, color: gold)
  #v(1mm)
  #label(title, color: white, size: 10.5pt)
  #v(1mm)
  #text(size: 9pt, body)
]
#page-body(story.section, [Physical design], fill: plum, dark: true)[
  #set text(fill: white, size: 10pt)
  #set par(leading: 6.5pt, spacing: 8.5pt)
  #let title = title-parts(story, 3)
  #display(49pt, title.first(), color: white)
  #v(-1mm)
  #display(49pt, title.last(), color: gold)
  #v(2.5mm)
  #text(size: 12pt, weight: 700)[A repeated shape is a clue. A wire crossing is a question. Here’s how to turn a colorful floorplan into a set of things you can check.]
  #v(3mm)
  #grid(columns: (99mm, 1fr), gutter: 4mm, [
    #image("../assets/die.svg", width: 100%, alt: "Invented square layout with edge pads, bands of repeated tiles and a central letter B")
    #v(1mm)
    #text(size: 8.3pt)[#text(fill: gold, weight: 700)[FIG. 1  /  CONCEPT]  An invented layout. The colors identify drawing elements. The geometry has no process scale.]
  ], [
    #stop("01", [The edge])[Trace the small squares around the outside. These represent pads.]
    #v(3mm)
    #stop("02", [The tiles])[The top two rows repeat this pair of tiles.]
    #v(1.8mm)
    // Enlarge the first two instances of the top row, from the same SVG.
    #block(width: 33mm, height: 21mm, clip: true, stroke: .65pt + gold)[
      #place(top + left, dx: -55.4mm, dy: -11.2mm, image("../assets/die.svg",
        width: 150mm, height: 150mm, alt: "Enlarged upper pair of matching tiles"))
    ]
    #v(3mm)
    #stop("03", [The mark])[The big B is artwork. It tells you nothing about the circuit’s function.]
  ])
  #v(3.5mm)
  #grid(columns: (1fr,1fr), gutter: 4mm, [
    #label([Begin at the boundary], color: gold, size: 11pt)
    #v(1.1mm)
    Imagine a friend sends you a picture of a chip. The border looks like a row of tiny gold teeth. You might guess that each tooth carries a signal to the outside world. Can you count them to learn how many inputs the chip has? A quick count misses one crucial detail.
  ], [
    Even on a design with a ring of bond pads, some pads may carry power or ground. Several may share a net. A pad list and the package connections would let you sort them out. Compare the names on the two lists before you count. Until then, write down the pattern you see and keep the proposed function in a separate column.
  ])
]
#pagebreak(weak: true)
#page-body(story.section, story.title)[
  #set par(leading: 6.6pt, spacing: 11pt)
  #display(32pt, [FOLLOW ONE WIRE])
  #v(2.7mm)
  #grid(columns: (1fr,1fr), gutter: 4mm, [
    #label([A pattern worth testing], size: 11pt)
    #v(1mm)
    The paired rectangles in Figure 1 look a little like books on a shelf. Could this be a memory array? Repetition is good evidence of a regular structure, but a row of compute units could also repeat.

    With a real layout, pick one rectangle and find its cell in the hierarchy browser. A cell is a reusable drawing. An instance places a copy at a particular location, possibly turned or mirrored. Two blocks that refer to the same cell give you stronger evidence than two blocks of the same color.
  ], [
    #label([Look inside the box], size: 11pt)
    #v(1mm)
    In KLayout, step down one level with *Increment Hierarchy*. A plain box may resolve into smaller boxes. The viewer is revealing the contents of child cells. A flattened file may have lost those convenient boundaries.

    Now pick a small region with a horizontal stripe and a vertical one. Read their layer and datatype pairs. Use the process layer map to identify the materials. Our example calls the metals M1 and M2. Your viewer can paint them any color you like.
  ])
  #v(2.5mm)
  #grid(columns: (1fr,1fr), gutter: 4mm, cross(), cross(via: true))
  #v(1.4mm)
  #cap("2")[*Two views of a conceptual crossing.* Both contain the same two metal strips. Only the square V1 in the right panel links them in this teaching model. This enlarged example is separate from Figure 1.]
  #v(2.5mm)
  #grid(columns: (1fr,1fr), gutter: 4mm, [
    #label([The missing connection], size: 11pt)
    #v(1mm)
    Cover the vertical stripe in the left panel. The horizontal one runs straight through. In a physical stack the two metals can pass at different heights, separated by an insulator. A top view collapses that height into a single patch of color.

    A via provides a conducting path through the insulation. On the right, the via cut overlaps both metal shapes. If you followed M1 in from the left, you could turn onto M2 here. Remove the cut and that local path disappears.
  ], [
    #label([Test your claim], size: 11pt)
    #v(1mm)
    Two wires that cross here could still join elsewhere. Trace both branches or extract a netlist using the process connectivity rules. To check the intended circuit, compare the extracted connections with the schematic in a layout-versus-schematic (LVS) check.

    #block(width: 100%, fill: lilac, inset: 2.8mm)[
      #label[Try it in KLayout]
      #v(1mm)
      Hide V1 and predict the display. Restore it before tracing. Hiding a layer leaves its shapes in the database.
    ]
  ])
  #v(2.8mm)
  #line(length: 100%, stroke: .6pt + plum)
  #v(1mm)
  #label[Read on] #h(2mm)#ref("hier") #h(2mm) / #h(2mm)#ref("layers") #h(2mm) / #h(2mm)#ref("lvs")
]
