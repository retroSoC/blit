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
#let card = (page:a.page,opener:a.prelude)
// Rotate the original 10 by 7 map rigidly by a quarter turn.
#let step = 17.6
#let xy(p) = (31.2+p.last()*step,174 - p.first()*step)
#plate(card,pine,chalk)[
  #counter("standalone-plate").step()
  #bookmark((section:a.section,title:a.prelude.title))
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
  #point(21.8,192,copy(card,125,chalk,s:14pt,leading:6.6pt))
  #point(21,238,tt([BLIT   /   A\* SEARCH    +    #map.steps.len() VISITS],cel,size:8.3pt))
  // The route itself opens the original six-page lesson.
  #point(21.8,7,jump(a,block(width:124.4mm,height:176.6mm)))
]
