#import "../layout.typ": *
#let a = item("classroom")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/classroom/maps.typ": trace, maze
#let program = read("/"+a.program)
#let route-script = read("/"+a.evidence.first())
#leaf[
  #bookmark(a)
  #label([Lesson 01     /     Graph search],color:teal,size:12pt)
  #v(3mm)
  #opener(a)
  #intro[A rover at S needs a route to G. A wall blocks the direct path. How much of the map must it explore before it can be sure of a shortest route?]
  #v(4mm)
  #maze(0,unit:13.6)
  #caption("A   /   The floor plan",color:teal)[Dark squares are walls. A step goes north, south, east or west. Each move costs one. Count columns from zero at the left and rows from zero at the top.]
  #v(4mm)
  #pair([
    #subhead([Pack a pencil],color:teal)
    Draw the route by hand first. Start at the left edge and move straight toward the goal. After three moves the wall stops you. Do you go up to look for a gap, turn back, or go down?

    We can see both ends of the wall. A search procedure gets a much narrower view. It asks which squares it can reach from one particular square.
  ],[
    #subhead([Today’s goal],color:teal)
    By the end of this lesson you will have a way to rank the next squares, a method for recovering a path and a way to test its cost.

    You need coordinates and addition. To replay the experiment, use Python 3.11 or newer. Everything else comes with the language.
  ])
]
#pagebreak(weak: true)
#leaf[
  #lesson([The cost of a guess])
  #pair([
    #subhead([Distance so far],color:teal)
    Think of each walkable square as a node. A legal step makes an edge between two nodes. Keep a notebook entry for each square you discover. Write the cheapest cost you have found to reach it from S. Call that number *g*.

    The first square costs zero. Its eastern neighbor costs one. If you come back to the start by another route, you can safely discard the new offer. You already know a cheaper way.

    #subhead([Distance still to go],color:teal)
    Count the horizontal moves between a square and G. Add the vertical moves. That sum is the Manhattan distance, our estimate *h*. It tells us how far we would have to walk if all the walls disappeared.
  ],[
    #maze(15,unit:5.2)
    #caption("B",color:teal)[Processed cells and the frontier after 15 visits. The orange marks are still waiting.]
    #v(2mm)
    Here the goal sits at (9, 3). At (3, 3) you have spent three steps and still need at least six. The route through this square therefore costs at least nine.

    Walls can only make the walk longer. This lower bound is what makes the estimate admissible for our particular movement rules.
  ])
  #v(4mm)
  #block(width:100%,fill:teal,inset:4mm)[
    #big("Kodchasan",26pt,[f = g + h],weight:700,color:white)#h(1fr)#label([Rank the frontier],color:white,size:14pt)
  ]
  #v(4mm)
  #pair([
    #task("01","Keep alternatives")[
      The frontier holds squares waiting for a turn. Remove the entry with the lowest *f*. In our program an equal score favors a smaller *h*, then the smaller coordinate pair in Python tuple order. This rule makes the drawings repeatable.
    ]
  ],[
    #task("02","Improve the offer")[
      Try every legal neighbor. When the new cost beats the previous offer, write down that cost and which square led you there. Put the improved offer on the frontier. An old entry may remain in the queue. Skip it when its cost is out of date.
    ]
  ])
  #v(4mm)
  #subhead([A page from the notebook],color:teal)
  #table(columns: (1fr,1fr,1fr,1fr),stroke:none,inset:1.4mm,fill: (x,y)=>if y==0 {rgb("#b3e3d6")} else if calc.odd(y) {white},
    [*Square*],[*Spent • g*],[*Estimate • h*],[*Score • f*],
    ..trace.steps.slice(2,6).map(t=>(str(t.cell.first())+", "+str(t.cell.last()),str(t.g),str(t.h),str(t.g+t.h))).flatten())
  #links("star","nx")
]
#pagebreak(weak: true)
#leaf[
  #lesson([Four moments])
  #let frame-at(n, title, words) = [
    #maze(n)
    #v(2mm)
    #subhead([#str(n)   /   #title], color:teal)
    #words
  ]
  #pair(
    frame-at(4,"At the wall")[
      Four squares have come off the queue, including S. At (3, 3) east is blocked. A step up or down would cost four so far, with seven left in an empty room.
    ],
    frame-at(15,"First gap")[
      The search reaches (4, 5). Its score is thirteen. The other entries with the same score still matter. A local turn can look promising long before the route is settled.
    ])
  #v(4mm)
  #pair(
    frame-at(28,"Second wall")[
      The first step up the narrow passage to (6, 2) has cost eleven. The algorithm still has cheaper-looking alternatives to examine. That is why the colored area grows behind the rover.
    ],
    frame-at(42,"Through at last")[
      At (7, 1) the estimate is four and the accumulated cost is thirteen. The gap has forced a detour. We can finally head back down toward the goal.
    ])
  #v(3mm)
  #caption("C   /   Computed frames",color:teal)[Green dots show processed cells. Orange dots mark the frontier. S and G keep their labels throughout. Each number counts current entries removed from the queue, including the start.]
  #v(2mm)
  #subhead([Why the first sight of G is too soon], color:teal)
  Discovering a goal gives us a route to it. Another frontier entry could still offer a cheaper one in a general weighted graph. Our test stops when the current goal entry comes off the queue. With this distance estimate and these unit steps, no remaining entry can promise a lower cost.
]
#pagebreak(weak: true)
#leaf[
  #lesson([Walk it backward])
  #pair([
    #maze(trace.steps.len(),route:true)
    #caption("D   /   Result", color:teal)[The orange route has #str(trace.cost) moves and #str(trace.path.len()) cells. Count edges between the centers.]
  ],[
    #subhead([The breadcrumb trail],color:teal)
    Start at G and look up its parent. The last move came from (8, 3). Follow the arrows you wrote in the notebook until you reach S, then reverse the list. With unit costs the value of *g* drops by one at each backward step.

    Other shortest routes can exist. Check length and legality before insisting that someone else’s picture match yours.
  ])
  #v(3mm)
  #subhead([Inside the loop   /   Python],color:teal)
  #let lines = program.split("\n")
  #let start = lines.position(line => line.contains("for q in neighbors"))
  #code-panel(lines.slice(start,start+6).map(line=>line.slice(12)).join("\n"))
  #v(2.5mm)
  The heap stores the estimated total, remaining estimate and position. The variable #code[k] is the estimate for the neighbor. The test above it keeps only improvements. Read the complete loop in #code(a.program) and run it from the repository root.
  #v(2mm)
  #code-panel("python "+a.program)
  #v(3mm)
  #strip([Grid result], [#str(trace.steps.len()) processed   /   #str(trace.cost) moves   /   #str(trace.path.len()) cells on the route],fill:teal)
  #v(3mm)
  #pair([
    #task("03","Take away the guess")[
      Give every square an estimate of zero. This turns the search into uniform-cost search. On this grid it processes #str(trace.uniform_visits) entries, compared with #str(trace.steps.len()) for A\*. Both find the same cost. The difference depends on the map and the tie rule.
    ]
  ],[
    #panel([Exercise   /   One opening],fill:rgb("#ffd9ae"))[
      Open (4, 3) in a copy. Predict the cost before running it. You can now go straight to the second barrier. The trip up and back still adds four moves to the nine horizontal ones. Check for a total of thirteen.
    ]
  ])
]

#pagebreak(weak:true)
#leaf[
  #lesson([From robot paths to chip routing],size:26pt)
  #intro[Imagine a second map floating just above the first. Where would you pay to change floors?]
  #v(4mm)
  #let demo = json("../assets/classroom/layers.json")
  #let board(layer,trip) = {
    let unit = 6.6mm
    block(width:66mm,height:46.2mm)[
      #for y in range(7) {
        for x in range(10) {
          let k = (x,y)
          let via = k in demo.portals
          let taken = (x,y,layer) in trip.path
          let occupied = layer==0 and k in trace.walls
          let c = if occupied {ink} else if taken {if layer==0 {teal} else {rgb("#ef8131")}} else {rgb("#d1e8e3")}
          point(x*6.6,y*6.6,rect(width:unit - .35mm,height:unit - .35mm,fill:c,inset:0pt,
            align(center+horizon,if via {circle(radius:1.6mm,fill:white,stroke:1.2pt+ink)}
              else if layer==0 and k==trace.path.first(){label([S],color:white)} else if layer==0 and k==trace.path.last(){label([G],color:white)})))
        }
      }
    ]
  }
  #let trip = demo.runs.first()
  #pair(board(0,trip),board(1,trip))
  #caption([E   /   Computed projection],color:teal)[The lower sheet has the original walls. The upper one is clear. Rings at (2, 3) and (8, 3) are the only legal sites for a via in this puzzle.]
  #v(5mm)
  #pair([
    #task("04","Add a coordinate")[
      A rover at (2, 3) used to be in exactly one place. Give the route a layer number and suddenly (2, 3, 0) and (2, 3, 1) describe different states. The points share a drawing coordinate. To connect them you have to pay a vertical step.

      Start on layer zero, walk two spaces, go up, cross six spaces and come back down. One more horizontal step reaches the target. Count the two vias separately.
    ]
  ],[
    #task("05","Price the shortcut")[
      Give a planar move a cost of one. Each layer change now costs #trip.price. Our search finds #trip.moves planar moves and #trip.vias.len() changes. Their combined cost is #trip.cost. Compare that with #trace.cost on the original map.

      The Manhattan estimate still works here. Even on the other layer, reaching the destination requires at least the remaining horizontal and vertical distance in the plane.
    ]
  ])
  #v(1fr)
  #panel([A second traveler],fill:rgb("#ffd9ae"))[
    Put a second line on the same upper track. If the track has capacity for one signal, decide which net keeps it. The individual shortest paths now compete for the same resource.
  ]
]
#pagebreak(weak:true)
#leaf[
  #lesson([When a detour wins])
  #let demo = json("../assets/classroom/layers.json")
  #let trip = demo.runs.last()
  #pair([
    #maze(trace.steps.len(),route:true)
    #caption([F   /   One layer],color:teal)[The original path remains available in the two-layer puzzle.]
  ],[
    #task("06","Raise the price")[
      Each via now costs #trip.price. A direct run across the top would cost 9 + 2 × #trip.price. That exceeds the price of walking around the walls. The least expensive path stays on layer zero.

      Try a price of four. Here the detour and shortcut tie. The particular route printed by the heap can depend on its tie rule.
    ]
  ])
  #v(5mm)
  #table(columns:(1fr,1fr,1fr,1fr),stroke:none,inset:2mm,fill:(x,y)=>if y==0 {rgb("#b3e3d6")} else {white},
    [*Via price*],[*Planar steps*],[*Changes*],[*Cost*],
    ..demo.runs.map(t=>(str(t.price),str(t.moves),str(t.vias.len()),str(t.cost))).flatten())
  #v(4mm)
  #task("07","Replay it")[
    Run both cases, then ask for the tie. Each point in the printed path is an x coordinate, a y coordinate and a layer. A change of layer at the same x and y is a paid via.
  ]
  #v(2.5mm)
  #code-panel("python "+a.evidence.first()+"\npython "+a.evidence.first()+" --via 4")
  #v(1.5mm)
  #small[Source   /   #code(route-script.split("\n").find(l=>l.starts-with("PORTALS =")))]
  #v(4mm)
  #pair([
    #subhead([From a path to a net],color:teal)
    A real router must respect track directions, widths, spacing and legal via patterns. A net can have several sinks. The job may involve connecting a tree rather than finding a path between two endpoints.
  ],[
    #subhead([Find the evidence],color:teal)
    Our grid is an analogy. Turn to the #footlink("tools")[next story] for real geometry. Notice how the dense wires share a small area. Which of the toy rules would fail first if we tried to describe that picture?
  ])
  #links("flow","star")
]
