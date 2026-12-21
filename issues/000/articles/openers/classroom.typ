// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#import "../../assets/classroom/city-map.typ": atlas, landmark, needle
#let a = item("physical-design")
#let stops = json("../../course-outline.json").stops
#let group = stories.filter(r => r.at("toc_group",default:none) == a.template)
#let pine = rgb("#004945")
#let chalk = rgb("#fffbed")
#let mint = rgb("#dff8ec")
#let hot = rgb("#ff702c")
#let spot(x,y,n,w) = {
  disc(x,y,w*.56,pine)
  disc(x,y,w*.53,chalk)
  point(x - w/2,y - w*.48,landmark(stops.at(n), w*1mm))
}
#let stop-sign(x,y,n,w) = {
  let s = stops.at(n)
  on(x - w/2,y,w,block(width:100%,fill:pine,inset:(y:1.25mm),
    align(center,tt(upper(s.landmark),chalk,size:8.5pt,weight:700,track:.09em))))
}
#poster(a,mint,pine)[
  #point(0,0,atlas(0))
  #rect-at(0,0,168,60,mint)
  #on(55,12,100,align(right,tt([CITY PLAN    /    INTERACTIVE SERIES],pine,weight:700)))
  #seg(12,20,155,20,pine)
  #point(11,26,fit(145,"Kodchasan","CLASSROOM",pine,weight:700,track:-.06em))
  #rect-at(12,51,143,1.15,hot)
  #spot(42,90,0,27)
  #stop-sign(42,102,0,22)
  #spot(91,132,1,29)
  #stop-sign(91,145,1,24)
  #rect-at(0,169,168,83,pine)
  #rect-at(0,169,168,2.2,hot)
  #point(12,179,tt([TWO STOPS   /   SELECT A STORY],mint,size:9pt,weight:700,track:.09em))
  #for (j,s) in group.enumerate() {
    let y = 199+24*j
    seg(12,y - 11.5,155,y - 11.5,rgb("#72ad9d"),thick:.22mm)
    point(12,y - 8,link((page:s.page,x:0pt,y:0pt),
      circle(radius:8mm,fill:hot,inset:0pt,align(center+horizon,display(19pt,num(s),color:pine)))))
    point(34,y - 6.9,tt(if j==0 {"SERIES PREVIEW"} else {"GRAPH SEARCH    /    LESSON 01"},rgb("#ace3ca"),size:8.4pt,weight:700))
    point(33.5,y - 1.2,jump(s,fit(120,"Kodchasan",s.title,chalk,weight:700,limit:21pt)))
  }
  #rect-at(0,234,168,18,mint)
]
#pagebreak(weak:true)
#plate(a,mint,pine)[
  #point(0,0,atlas(1))
  #spot(47,38,2,26)
  #stop-sign(47,50,2,24)
  #spot(45,122,3,32)
  #stop-sign(45,137,3,20)
  #spot(125,86,4,29)
  #stop-sign(125,99,4,22)
  #point(140,13,needle)
  #rect-at(0,169,168,65,pine)
  #rect-at(0,169,168,2.2,hot)
  #point(14,179,tt([FROM THE EDITORS],mint,size:9pt,weight:700,track:.09em))
  #seg(14,187.5,155,187.5,rgb("#72ad9d"),thick:.22mm)
  #point(14,194,copy(a,140,chalk,s:14.5pt,leading:6.55pt))
  #point(14,238,tt([BLIT    /    AN IMAGINARY CITY],pine,size:8.5pt,weight:700))
]
