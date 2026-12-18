// SPDX-License-Identifier: CC-BY-4.0
#import "../layout.typ": *
#import "../assets/atlas.typ": cross
#let story = item("layout")
#let route = "../assets/route.svg"
#import "/templates/sections/feature.typ": department
#let feature = department.with(issue.id, story)
#let sub(title) = {
  label(title, size: 11pt)
  v(1.2mm)
}
// The full drawing is 1600 by 900. Show a 500 by 420 window at each site.
#let detail(x, alt) = {
  let unit = 66mm / 500
  block(width: 66mm, height: 420 * unit, clip: true)[
    #place(top + left, dx: (250 - x) * unit, dy: -240 * unit,
      image(route, width: 1600 * unit, height: 900 * unit, alt: alt))
  ]
}

#feature(fill: plum, dark: true)[
  #bookmark(story)
  #set text(fill: white, size: 10pt)
  #set par(leading: 6.5pt, spacing: 8.5pt)
  #headline(title-parts(story, 3), 45pt, dark: true)
  #v(2mm)
  #text(size: 12pt, weight: 700)[Four pads, two crossings and one tiny square. Start at A and work out which other pads you can reach without leaving the metal.]
  #v(3mm)
  #image(route, width: 100%, alt: "A and D span the drawing horizontally. B and C each meet this track at a different crossing.")
  #v(1mm)
  #text(size: caption-size)[#text(fill: gold, weight: 700)[FIG. 1  /  #upper(credit.find(a => a.id == "route").credit_text)]  A conceptual layout, drawn without a process scale. Gold is M1 and turquoise is M2. The pale patch shows overlap. A purple square with a white rim marks a V1 cut.]
  #v(4mm)
  #grid(columns: (1fr, 1fr), gutter: gutter, [
    #label([Make a prediction], color: gold, size: 11pt)
    #v(1mm)
    Cover the right half of the drawing with your hand. Slide a pencil along the gold stripe from A. At X the line changes color. Can you turn north and reach pad B?

    Now uncover the rest. At Y you see the same patch of pale green, this time with a small square inside. Before you read on, write down a list of the pads you think belong together. Keep your first answer, even if it feels like a guess.
  ], [
    #label([Set the rules], color: gold, size: 11pt)
    #v(1mm)
    Treat each stripe as a continuous strip of metal. The two levels are separated by insulation. In this puzzle a cut joins them only where it overlaps both strips. Each letter names a terminal on its own stripe.

    The little violet frames in the background are landmarks. They carry no current in our model. There are no hidden paths beyond the drawing. That last promise is rare when you are looking at a crop of a real chip.
  ])
]
#pagebreak(weak: true)
#feature[
  #set par(spacing: 9pt)
  #display(34pt, [THE TURN AT Y])
  #v(3mm)
  #grid(columns: (1fr, 1fr), gutter: gutter,
    detail(540, "Site X. Two overlapping metal strips with no cut."),
    detail(1060, "Site Y. The square cut is inside the overlap."))
  #v(1.4mm)
  #cap("2")[*Same window, different evidence.* These are enlargements of Figure 1. Check the center of each crossing. The white corner marks and round badges are annotations.]
  #v(3mm)
  #grid(columns: (1fr, 1fr), gutter: gutter, [
    #sub[Keep the pencil moving]
    At X, continue along the gold strip, even through the patch where the drawing blends the colors. Imagine sliding a sheet of paper between the two strips. You could pull that paper through X without tearing it. The turquoise line runs over the gold one.

    At Y the cut marks a place where a conductor passes through the insulation. Keeping the paper intact here would be impossible. You have found a branch. Follow it down to C, then return to Y and finish the original line at D.

    #sub[Name the group]
    A, C and D form one net, a set of electrically connected points. B sits on a different net. It has a long turquoise stub below X, but that stub ends in open space. Adding length to a wire need not add another terminal.
  ], [
    #sub[Try the reverse trip]
    Start at C instead. The route to A takes one move on M2, a transition at Y and one move on M1. None of those steps depends on which pad supplies a signal. Connectivity alone cannot tell you the direction of data flow.

    A useful check is to trace from B with a different pencil. You pass through X and reach the end of the stub without touching the first pencil’s route on the same metal. If your two marks meet on the page, ask which layer each mark represents.

    #sidebar([One change to test])[
      Move the cut from Y to X on a sketch. Which terminal leaves the group? Which joins? Check both answers by starting at D, where the horizontal route has stayed exactly the same.
    ]
  ])
  #v(3mm)
  #line(length: 100%, stroke: .75pt + plum)
  #v(1.5mm)
  #label[Sketch check] #h(2mm) With the cut at X, B joins A and D. C is now on its own.
]
#pagebreak(weak: true)
#feature(fill: ivory)[
  #set par(spacing: 9pt)
  #display(34pt, [WHEN A LAYER VANISHES])
  #v(2.8mm)
  #text(size: 12pt, weight: 700)[A classmate sends a second screenshot. The square is gone. What changed in the layout? You need one more piece of evidence.]
  #v(3mm)
  #grid(columns: (1fr, 1fr), gutter: gutter, [
    #sub[Check the view first]
    In KLayout, a row in the layer list describes a view. It has a source and a way of painting shapes. Two rows can show the same source in different colors. A shape in the database may also lack a visible row altogether.

    If you have a layout you can inspect, choose a small window around a crossing. Write down the file revision, the cell at the top of the view and the window coordinates. Take a picture before you touch any display controls.
  ], [
    #sub[Find the source]
    Read the source of the row you believe shows cuts. For a GDS file a simple source like #code[1/0] identifies layer 1 and datatype 0. That pair is just an example. Consult the layer map for your process before you attach a physical meaning to it.

    Hide the row and then show it again. Keep the window fixed. If the mark returns, you have learned how that view draws the cut. You have changed the visibility of the data without moving a single polygon.
  ])
  #v(3mm)
  #grid(columns: (1fr, 1fr), gutter: gutter, cross(), cross(via: true))
  #v(1.4mm)
  #cap("3")[*Two possible drawings.* In these simplified diagrams the left connection model omits V1 and the right one includes it. Hiding the cut on the right can make both views look alike.]
  #v(3mm)
  #grid(columns: (1fr, 1fr), gutter: gutter, [
    #sub[Open one level]
    A rectangle may be the outline of an entire child cell. Try *Increment Hierarchy* in the Display menu. Compare the interior before and after that step. New detail can appear while the outer dimensions stay fixed.

    Look for a second copy. An instance can turn or mirror the same cell, so use a distinctive corner to orient yourself before comparing the two.
  ], [
    #sub[Leave a useful trail]
    Ask your classmate for the hierarchy depth and the source of the hidden row. Restore both settings and compare the same window. A shared picture is much easier to interpret when someone can reconstruct the view.

    If the source files differ, keep both revisions. You now have two separate questions about display settings and geometry to investigate.
  ])
]
#pagebreak(weak: true)
#feature[
  #set par(spacing: 9pt)
  #display(34pt, [LEAVE A TESTABLE CLAIM])
  #v(3mm)
  #grid(columns: (1fr, 1fr), gutter: gutter, [
    #sub[Write a prediction]
    Suppose the drawing is meant to join A to C and D while keeping B separate. Make a small table before you run a check. Give each row a single change. In the first row restore the original picture so that you have a reference.

    The second row is a useful trap. If you use the display alone to fill it in, you might decide that the connection to C has disappeared. Ask what changed in the input to the check.
  ], [
    #sub[Follow the rule deck]
    A connectivity extractor applies rules to shapes. For our puzzle, it groups touching metal on each level, then connects M1 to V1 and V1 to M2 wherever the corresponding shapes overlap. The display color never enters that recipe.

    A real process can require derived layers and additional rules. Start with the project’s reviewed extraction setup. Record its version along with the exact input file.
  ])
  #v(3.5mm)
  #block(fill: ink, width: 100%, inset: 3.5mm)[
    #label([Pencil test   /   Predicted groups in Figure 1], color: gold, size: 10pt)
    #v(2mm)
    #set text(fill: white)
    #table(columns: (1.7fr, 1fr, 1fr), inset: (x: 2mm, y: 1.5mm),
      stroke: (x, y) => (top: .45pt + plum),
      [*Change from original*], [*Group with A*], [*Other groups*],
      [Keep the cut at Y], [A, C, D], [B],
      [Hide V1 in the viewer], [A, C, D], [B],
      [Remove the only cut], [A, D], [B and C, separate],
      [Add a cut at X as well], [A, B, C, D], [None])
  ]
  #v(1.4mm)
  #cap("4")[*Conceptual exercise.* Each row starts from the original model. The entries are deductions from the drawing. No extraction or electrical measurement was performed.]
  #v(3mm)
  #grid(columns: (1fr, 1fr), gutter: gutter, [
    #sub[Look beyond the window]
    On a real design, two traces that pass at different heights can still meet outside the crop. Extract the complete relevant circuit and compare the resulting netlist with the intended schematic. A layout versus schematic check can flag an unexpected join or a missing one.

    If you find a mismatch, return to the first place where the two routes disagree. A smaller window helps explain a discrepancy once you have checked the wider context.
  ], [
    #sub[Hand the puzzle on]
    Give a friend the picture and your layer key. Ask them to find one change that connects all four pads. If they move the square, have them start again at C. If they add a second square, ask which rule lets the pencil turn.

    #sidebar([A useful closing note], fill: gold)[
      “A reaches C through Y. I traced the full drawing with the cut layer visible. Removing that one cut separates C.” Now a second reader has a result they can challenge.
    ]
  ])
  #v(2mm)
  #line(length: 100%, stroke: .6pt + plum)
  #v(1mm)
  #label[Read on] #h(2mm)#ref("hier") #h(2mm) / #h(2mm)#ref("layers") #h(2mm) / #h(2mm)#ref("lvs")
]
