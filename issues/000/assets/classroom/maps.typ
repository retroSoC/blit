// Distances, visited cells and routes all come from the Python trace.
#import "../../layout.typ": point, ink, label
#let trace = json("search.json")
#let grass = rgb("#008e83")
#let orange = rgb("#ff8c40")
#let maze(index, unit: 6.6, route: false) = {
  let scale = unit * 1mm
  let done = trace.steps.slice(0,index).map(t=>t.cell)
  let active = if index > 0 {trace.steps.at(index - 1).frontier} else {()}
  block(width: 10*scale, height: 7*scale, fill: white)[
    #for y in range(7) {
      for x in range(10) {
        let k = (x,y)
        let wall = k in trace.walls
        let icon = if k == trace.path.first() {"S"} else if k == trace.path.last() {"G"}
        let paint = if wall {ink} else if icon != none {grass} else if k in active {rgb("#ffd6ae")} else if k in done {rgb("#91dacc")} else {rgb("#e1efea")}
        point(x*unit,y*unit,rect(width:scale - .35mm,height:scale - .35mm,fill:paint,inset:0pt,
          align(center+horizon, if icon != none {label(icon,color:white,size:unit*1.35pt)}
          else if wall {line(start:(-scale*.22,scale*.2), end:(scale*.22,-scale*.2),stroke: .6pt+rgb("#63597b"))}
          else if k in active {circle(radius:.105*scale,fill:orange)}
          else if k in done and not route {circle(radius:.08*scale,fill:grass)})))
      }
    }
    #if route {
      for i in range(1,trace.path.len()) {
        let (x,y) = trace.path.at(i - 1)
        let (u,v) = trace.path.at(i)
        let d = if i==1 {.92} else {.49}
        let e = if i==trace.path.len() - 1 {.06} else {.49}
        point((x+d)*unit,(y+.49)*unit,line(end:((u+e - x - d)*scale,(v - y)*scale),stroke:(paint:orange,thickness:.19*scale,cap:"round")))
      }
    }
  ]
}
