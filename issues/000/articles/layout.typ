#import "../layout.typ": *
#let a = item("layout")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/atlas.typ": cross
#leaf(dark: true)[
  #set text(fill: white, size: 10pt)
  #place(top+right, dy: 1mm)[
    #box(width:40mm,height:40mm,radius:50%,clip:true, picture("disk", width:40mm,height:40mm))
  ]
  #opener(a)
  #v(3mm)
  #intro(size: 14pt)[Start with a picture of a chip. How much can you learn before you need the design files?]
  #v(3mm)
  #picture("wafer", width: 100%, height: 66mm, fit: "cover")
  #caption("01", color: gold)[A real wafer catches the light. Each outline encloses a possible die. Detail by #photo-credit("wafer", color: white). Whole wafer above by #byline("disk").]
  #v(3.5mm)
  #pair([
    #subhead([A question of scale], color: gold)
    Imagine a friend sends you a picture of a chip. The border looks like a row of tiny gold teeth. You might guess that each tooth carries a signal to the outside world. Can you count them to learn how many inputs the chip has?

    First, make sure you are counting on the right scale. The photograph above shows a slice of silicon carrying many copies of a design. Follow one boundary all the way around before you zoom in.
  ], [
    #subhead([Choose one square], color: gold)
    On the facing page the frame has changed. We are looking down on a single invented chip. This time the small repeated shapes belong to the design itself.

    Give yourself a sheet of paper with two columns. In the first, sketch a shape you can see. In the second, write the job you suspect it performs. Leave a little room under every guess for the name of a file that would settle the question.
  ])
]
#pagebreak(weak: true)
#leaf(dark: true)[
  #set text(fill: white)
  #label([FIG. 02   /   A map for the eye], size: 13pt, color: gold)
  #h(1fr)#small[Concept drawing   •   No process scale]
  #v(4mm)
  #picture("map", width: 100%)
  #v(4mm)
  #grid(columns: (1fr,1fr,1fr), gutter: gutter,
    landmark("1", [Edge])[Pick a corner. The outer squares represent pads. The triangle helps you keep track of orientation as you rotate the image.],
    landmark("2", [Tiles])[Find a matching pair along the top. Then look below the center. What changes when you compare the two bands?],
    landmark("3", [Mark])[The yellow B is artwork. It helps you orient the drawing but tells you nothing about the circuit’s function.])
  #v(3mm)
  #small[*Try it.* Trace the top edge clockwise, then turn the drawing a quarter turn. Locate the same corner using the diagonal cut. Which clues still work when the legend is out of sight?]
  #v(1fr)
  #rule(color: gold)
  #v(1.3mm)
  #small[The colors separate drawing elements. Neither the colors nor the decorative lines describe a fabrication process. The wafer opposite and this illustration are unrelated.]
]
#pagebreak(weak: true)
#leaf[
  #set par(spacing: 9pt)
  #big("Anton", 35pt, [READ THE REPETITION])
  #v(3mm)
  #let die = picture.with("map")
  #pair(loupe(die, .00, .00, 204mm,204mm),loupe(die, .369,.074, 280mm,280mm))
  #caption("03")[Two details from Figure 2. The boundary changes direction at the corner. The two interior tiles repeat at a regular pitch. Try finding both locations on the previous page.]
  #v(3.2mm)
  #pair([
    #subhead[Count connections]
    Even on a real design with a ring of bond pads, some pads may carry power or ground. Several may share a net. A pad list and the package connections would let you sort them out. Compare the names on the two lists before you count.

    Picture a toy chip with eight pads. Two connect to a supply, two to ground, two to a clock and reset, and the last pair carry data. If you count pads you get eight. Count data terminals and you get two. If those last signals can both drive and receive, the number you call inputs depends on how you use them.

    #subhead[Find the parent]
    The paired rectangles look a little like books on a shelf. Could this be a memory array? Repetition is good evidence of a regular structure, but a row of compute units could also repeat.

    With a layout file, pick one rectangle and find its cell in the hierarchy browser. A cell is a reusable drawing. An instance places a copy at a particular location, possibly turned or mirrored.
  ], [
    #subhead[Look inside the box]
    Two blocks that refer to the same cell give you stronger evidence than two blocks of the same color. Check the instance transform. If you rotate the page to line up their outside edges, a mirrored copy may still look wrong. Look for one tiny detail that breaks the symmetry.

    In KLayout, step down one level with *Increment Hierarchy*. A plain box may resolve into smaller boxes. The viewer is revealing the contents of child cells. A flattened file may have lost those convenient boundaries.

    Try the reverse trip. Reduce the depth, then make a note of the first level at which the two tiles disappear into the same box. You have found an enclosing part of the drawing that you can revisit.
    #v(1mm)
    #sidebar([A test for the notebook])[
      Choose an off-center detail. Predict where its twin should appear under a mirror flip. Check against the actual instance and record its cell name. A failed prediction can be as useful as a match.
    ]
  ])
  #links("hier","layers")
]
#pagebreak(weak: true)
#leaf[
  #set par(spacing: 9pt)
  #big("Anton", 35pt, [FOLLOW ONE WIRE])
  #v(3mm)
  #pair([
    #subhead[Two directions]
    Pick a small region with a horizontal stripe and a vertical one. Read their layer and datatype pairs. Use the process layer map to identify the materials. Our example calls the metals M1 and M2. Your viewer can paint them any color you like.

    Start on the left and put your finger over the vertical stripe. Imagine a thin sheet of insulation between the two strips. Can you travel from the left edge to the top edge while staying on metal?
  ],[
    #subhead[The missing connection]
    In a physical stack two metals can pass at different heights. A view from above collapses that height into a single patch of color. A via provides a conducting path through the insulation.

    On the right the via cut overlaps both metal shapes. If you followed M1 in from the left, you could turn onto M2 here. Remove the cut and that local path disappears.
  ])
  #v(3mm)
  #pair(cross(), cross(via: true))
  #cap("4")[*Two conceptual crossings.* Only the square V1 on the right links the strips in this teaching model. These enlarged examples are separate from the map on page #page-ref("layout", offset: 1).]
  #v(3.5mm)
  #pair([
    #subhead[Test your claim]
    Two wires that cross here could still join elsewhere. Trace both branches or extract a netlist using the process connectivity rules. To check the intended circuit, compare the extracted connections with the schematic in a layout-versus-schematic (LVS) check.

    A useful report names a pair of endpoints, the layers along the way and the specific crossing at which the route changes height. Another reader can retrace your steps.
  ],[
    #subhead[Check the display]
    In KLayout, hide the cut layer and predict what will change. Restore it before tracing. Hiding a layer leaves its shapes in the database. Deleting a cut from the layout would be a different experiment.

    #sidebar([Turn to the tool bench])[
      On page #page-ref("tools", offset: 3), a real KLayout export shows both crossings. Match each pattern to Figure 4. What detail lets you choose?
    ]
  ])
  #links("lvs","hier","layers")
]
