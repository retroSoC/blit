#import "../layout.typ": *
#let a = item("classroom")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "/templates/journal.typ": journal
#let leaf=journal.with("class",a.section,a.topics.first(),fill:mint,tint:teal)
#import "../assets/classroom/maps.typ": trace, maze
#let program = read("/"+a.program)
#let route-script = read("/"+a.evidence.first())
#leaf[
  #bookmark(a)
  #label([Lesson 01     /     Graph search],color:teal,size:12pt)
  #v(3mm)
  #opener(a)
  #intro[A wall blocks the rover’s route from S to G. How much of the map must it explore to find a shortest path?]
  #v(4mm)
  #maze(0,unit:13.6)
  #caption("A   /   The floor plan",color:teal)[Dark squares are walls. A step goes north, south, east or west. Each move costs one. Count columns from zero at the left and rows from zero at the top.]
  #v(4mm)
  #pair([
    #subhead([First move   /   Try it on paper],color:teal)
    Draw a route east from the left edge. Three moves bring you to the wall. Go up, down or back?

    You can see both ends. The search can only ask which neighbors it can reach from its current square.
  ],[
    #subhead([Then check with Python],color:teal)
    Rank the next squares, recover a route and check its cost.

    You’ll need coordinates, addition and Python 3.11 or later. The example uses only the standard library.
  ])
  #v(1fr)
  #author-bio(a)
]
#pagebreak(weak:true)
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
    G sits at (9, 3). At (3, 3) you have spent three steps. Six columns still separate you from G.

    Walls can only lengthen that walk. Under these rules, the estimate never overstates the cost.
  ])
  #v(4mm)
  #let sample=trace.steps.find(p=>p.cell==(3,3))
  #block(width:100%,fill:rgb("#004c49"),inset:(x:4mm,y:3mm))[
    #grid(columns:(1fr,1fr),gutter:4mm,
      [
        #label([Rank the frontier],color:white)
        #v(2mm)
        #big("Kodchasan",23pt,[f = g + h],weight:700,color:white)
      ],[
        #label([At (3, 3)   /   Lower bound],color:white)
        #v(2mm)
        #big("Kodchasan",23pt,[#(sample.g+sample.h) = #sample.g + #sample.h],weight:700,color:rgb("#ffbc78"))
      ])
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
  #subhead([Check your estimate],color:teal)
  #table(columns: (1fr,1fr,1fr,1fr),stroke:none,inset:1.4mm,fill: (x,y)=>if y==0 {rgb("#b3e3d6")} else if calc.odd(y) {white},
    [*Square*],[*Spent • g*],[*Estimate • h*],[*Score • f*],
    ..trace.steps.slice(2,6).map(t=>(str(t.cell.first())+", "+str(t.cell.last()),str(t.g),str(t.h),str(t.g+t.h))).flatten())
  #links("star","nx")
]
#pagebreak(weak: true)
#leaf[
  #lesson([Which turn next?],size:25pt)
  #set par(leading:4.65pt)
  #let frame-at(n, title, words) = [
    #let p=trace.steps.at(n - 1)
    #grid(columns:(11mm,1fr,auto),gutter:2mm,align:horizon,
      rect(width:11mm,fill:teal,inset:1.4mm,align(center,display(14pt,str(n),color:white))),
      label(title,size:11.6pt,color:teal),text(font:mono,size:8.65pt,fill:ink,[f = #(p.g+p.h)]))
    #v(2mm)
    #maze(n)
    #v(2mm)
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
  #grid(columns:(1fr,32mm),align:horizon,big("Kodchasan",21pt,[WALK IT BACKWARD],color:teal,weight:700),align(right,big("Kodchasan",24pt,[G to S],weight:700,color:teal)))
  #v(4mm)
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
  #grid(columns:(1fr,1fr,1fr),gutter:3mm,..((trace.steps.len(),"PROCESSED"),(trace.cost,"MOVES"),(trace.path.len(),"PATH CELLS")).map(z=>block[
    #rule(color:teal,weight:1.1pt)
    #v(1.4mm)
    #display(19pt,str(z.first()),color:teal) #h(1mm)#label(z.last(),color:ink)
  ]))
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
#import "/templates/pilot.typ": words, put, slab, pen, ribbon, mark, banner
#let demo = json("../assets/classroom/layers.json")
#let express = demo.runs.first()
#let detour = demo.runs.last()
#let tie = calc.quo(detour.cost - express.moves,express.vias.len())
#let fare(price) = express.moves + express.vias.len()*price
#assert(fare(tie)==detour.cost and detour.cost==trace.cost)
#let harbor=rgb("#004c49")
#let apricot=rgb("#ff9b4a")
#let pair-head(kicker,title) = {
  ribbon(0,0,11pt,teal,upper(kicker))
  banner(-.6,6,136,30pt,harbor,upper(title),face:"Kodchasan",wt:700)
}
#let exercise(x,y,w,h,k,t,copy) = {
  ribbon(x,y,12.6pt,teal,[#k   /   #upper(t)])
  words(x,y+6,w,h - 6,10pt,ink,[#set par(spacing:8.5pt)
    #copy],lead:.54em)
}
// A side elevation of the computed shortcut, read left to right along row 3.
#let elevation = block(width:frame,height:37mm,above:0pt,below:0pt,fill:harbor)[
  #mark(3,3,white,[E    SIDE VIEW   /   ROW 3])
  #mark(92,3,rgb("#a8ede1"),[9 MOVES + 2 VIAS])
  #let loc(p) = (8+p.first()*13.3,27 - 12*p.last())
  #for (j,p) in express.path.enumerate() {
    if j>0 {
      let q=express.path.at(j - 1)
      let (x,y)=loc(q)
      let (x1,y1)=loc(p)
      pen(x,y,x1,y1,if y!=y1 {white} else if p.last()==1 {apricot}else{rgb("#79daca")},t:2.5pt)
    }
  }
  #for p in express.path {
    let (x,y)=loc(p)
    let hub=p.slice(0,2) in demo.portals
    let rad=if hub {1.48}else{.84}
    point(x - rad,y - rad,circle(radius:rad*1mm,fill:if hub {white}else{harbor},stroke:1pt+white))
  }
  #for p in demo.portals {
    let (x,y)=loc(p+(0,))
    put(x - 10,31,20,align(center,label([(#p.first(), #p.last())],size:8.4pt,color:white)))
  }
  #ribbon(6.9,31,9pt,white,[S])
  #ribbon(126.5,31,9pt,white,[G])
  #ribbon(39,19.3,10.5pt,white,[UP])
  #ribbon(100,19.3,10.5pt,white,[DOWN])
  #put(48,9,53,align(center,label([6 steps above the walls],color:apricot,size:9pt)))
  #ribbon(4,14,9.2pt,apricot,[Layer 1])
  #put(51,26,44,align(center,label([Layer 0],color:rgb("#9fe6db"))))
]
#leaf[
  #block(width:frame,height:215.8mm,above:0pt,below:0pt)[
  #pair-head([Two layers   /   A routing puzzle],[Pay for a shortcut?])
  #words(0,18,136,10,12.2pt,ink,[Imagine a second map floating above the first. Where would you pay to change floors?],wt:650)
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
  #for (i,t) in ([Layer 0   /   Original walls],[Layer 1   /   Clear]).enumerate(){
    ribbon(i*70,31,10.3pt,teal,upper(t))
    point(i*70,36,board(i,express))
  }
  #words(0,85,136,10,8.9pt,ink,[#label([E   /   Computed projection],color:teal)   A ring marks a via. Only (2, 3) and (8, 3) connect the two layers. Follow the route below from the side.],lead:.48em)
  #point(0,97,elevation)
  #exercise(0,141,65,49,"04","Add a coordinate",[
    At (2, 3), the rover can be on either floor. The states (2, 3, 0) and (2, 3, 1) share a position on the map. A via connects them.

    From S, take two steps, go up, cross six spaces and come down. One last step takes you to G.
  ])
  #exercise(70,141,66,49,"05","Price the shortcut",[
    Each planar step costs one. At #express.price per via, the #express.moves planar steps and two changes cost #express.cost. Compare that with #trace.cost on the original map.

    The Manhattan estimate still works. Changing layers cannot reduce the distance you must travel along the two axes of the grid.
  ])
  #put(0,193,136,panel([A second traveler],fill:rgb("#ffdeb6"))[
    Two signals want the same upper track. It has room for one. Which net keeps it? The two shortest paths now compete for a single resource.
  ])
  ]
]
#pagebreak(weak:true)
#leaf[
  #block(width:frame,height:215.8mm,above:0pt,below:0pt)[
    #pair-head([Two layers   /   Compare the routes],[What did you pay?])
    #words(0,18,136,10,12.2pt,ink,[Raise the price of a via. At what point does the longer walk become the cheaper one?],wt:650)
    #point(0,32,maze(trace.steps.len(),route:true))
    #words(0,81,66,10,8.75pt,ink,[#label([F   /   One layer],color:teal)   Take the original path around both walls. No layer changes.])
    #exercise(70,32,66,59,"06","Raise the price",[
      The #detour.moves steps in F always cost #detour.cost. Route E takes #express.moves planar steps and pays for #express.vias.len() vias. At #detour.price per via, E costs #fare(detour.price). The cheaper path stays on layer zero.

      At #tie per via the two routes tie. The heap’s ordering can decide which one you see. Compare costs before comparing shapes.
    ])
    #slab(0,95,136,9,harbor)
    #let cols=(3,32,76,106)
    #for (i,t) in ("Via price","E   /   Two vias","F   /   Detour","Cheaper").enumerate(){ribbon(cols.at(i),98,9pt,white,upper(t))}
    #for (i,p) in (express.price,tie,detour.price).enumerate(){
      let y=104+i*10
      slab(0,y,136,10,if p==tie {rgb("#ffdeb6")}else{white})
      let line=(str(p),[#express.moves + #express.vias.len() × #p = #fare(p)],str(detour.cost),if p==tie {"TIE"}else if fare(p) < detour.cost {"E"}else{"F"})
      for (j,s) in line.enumerate(){
        if j==3 {ribbon(cols.at(j),y+3,11pt,harbor,s)}
        else {mark(cols.at(j),y+3,ink,s,sz:9.2pt)}
      }
    }
    #words(0,136.6,136,6,8.7pt,harbor,[Costs for both available routes, with each planar step priced at one.],wt:550)
    #exercise(0,146,136,16,"07","Replay it",[
      Run both prices, then ask for the tie. Read each printed point as (x, y, layer). A change of layer at the same x and y is a paid via.
    ])
    #put(0,162,136,code-panel("python "+a.evidence.first()+"\npython "+a.evidence.first()+" --via "+str(tie)))
    #words(0,178,136,5,8.3pt,ink,[Source   /   #code(route-script.split("\n").find(l=>l.starts-with("PORTALS =")))])
    #ribbon(0,186,10.7pt,teal,[FROM A PATH TO A NET])
    #words(0,191.5,136,15,9.6pt,ink,[A real router must respect track directions, widths, spacing and legal via patterns. Several sinks can turn one path into a tree. Open the #footlink("tools")[next story] to inspect real wires. Which rule of this puzzle would you change first?],lead:.51em)
    #point(0,207.5,block(width:frame,height:8.3mm,links("flow","star")))
  ]
]
