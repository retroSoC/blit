// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#let a = item("classroom")
#let map = json("../../assets/classroom/search.json")
#let pine = rgb("#004b47")
#let mint = rgb("#dff8ec")
#let chalk = rgb("#f1fff1")
#let hot = rgb("#ff6426")
#let cel = rgb("#a5e2cb")
#let inked = rgb("#112d35")
#let route(x,y,r,tag) = {
  disc(x,y,r,hot)
  on(x - r,y - 2.55,r*2,align(center,big("Kodchasan",20pt,tag,color:inked,weight:700)))
}
#poster(a,mint,pine)[
  #for x in range(0,169,step:12) { seg(x,0,x,252,rgb("#b8e9d5"),thick:.2mm) }
  #for y in range(0,253,step:12) { seg(0,y,168,y,rgb("#b8e9d5"),thick:.2mm) }
  #on(74,12,82,align(right,tt([GRAPH SEARCH    /    LESSON 01],pine,size:9pt)))
  #rect-at(0,25,168,39,pine)
  #point(12,32,tt([ALGORITHMS],cel,track:.12em,weight:700))
  #point(11.4,43,jump(a,fit(103,"Kodchasan",a.title,chalk,weight:700)))
  #disc(139,44,15.6,hot)
  #on(123.6,40.2,31,align(center,jump(a,big("Kodchasan",32pt,num(a),color:inked,weight:700))))
  #point(0,48,block(width:168mm)[
  #for i in range(5) {
    for j in range(6) {
      if i+j < 5 {disc(132+i*6,39 - j*3.6,.97,pine)}
    }
  }
  #point(0,0,line(start:(18mm,45mm),end:(18mm,90mm),stroke:(paint:hot,thickness:1.6mm)))
  #seg(18,90,150,90,hot,thick:1.6mm)
  #seg(150,90,150,138,hot,thick:1.6mm)
  #seg(150,138,78,138,hot,thick:1.6mm)
  #seg(78,138,78,162,hot,thick:1.6mm)
  #seg(78,162,126,162,hot,thick:1.6mm)
  #for (x,y) in ((18,90),(150,90),(150,138),(78,138),(78,162)) {disc(x,y,.8,hot)}
  #route(18,45,9,[S])
  #route(126,162,9,[G])
  #point(31,51,fit(122,"Kodchasan",[CLASS],pine,weight:700,track:-.055em))
  #point(10,98,fit(125,"Kodchasan",[ROOM],inked,weight:700,track:-.06em))
  #for i in range(4) {
    rect-at(13+i*12,145,10,10,pine)
    rect-at(13+i*12,157,10,10,pine)
  }
  ])
]
#pagebreak(weak:true)
// Rotate the original 10 by 7 map rigidly by a quarter turn.
#let step = 17.6
#let xy(p) = (31.2+p.last()*step,174 - p.first()*step)
#plate(a,pine,chalk)[
  #let explored = map.steps.map(it => it.cell)
  #for i in range(10) {
    for j in range(7) {
      let (x,y) = xy((i,j))
      let wall = (i,j) in map.walls
      let shown = (i,j) in explored
      rect-at(x - 8.5,y - 8.5,17,17,if wall {inked} else if shown {cel} else {mint})
      if wall {
        for k in range(4) {seg(x - 5,y - 2.6+k*2.5,x+5,y - 5+k*2.5,pine,thick:.66mm)}
      } else if shown {disc(x,y,1,pine)}
    }
  }
  #for (i,p) in map.path.enumerate() {
    let (x,y) = xy(p)
    if i>0 {
      let (xx,yy) = xy(map.path.at(i - 1))
      seg(xx,yy,x,y,hot,thick:2.5mm)
    }
    disc(x,y,1.25,hot)
  }
  #for (p,n) in ((map.path.first(),"S"),(map.path.last(),"G")) {
    let (x,y)=xy(p)
    route(x,y,7.4,n)
  }
  #point(7,30,rotate(-90deg,reflow:true,tt([GOAL],cel,size:9pt,track:.16em)))
  #point(7,159,rotate(-90deg,reflow:true,tt([START],cel,size:9pt,track:.16em)))
  #point(156,65,rotate(90deg,reflow:true,tt([#map.cost STEPS     /     A\*],chalk,size:11pt)))
  #point(21.8,192,copy(a,125,chalk,s:14pt,leading:6.6pt))
  #point(21,238,tt([BLIT   /   A\* SEARCH    +    #map.steps.len() VISITS],cel,size:8.3pt))
]
