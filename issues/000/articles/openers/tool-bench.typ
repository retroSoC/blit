// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#import "../../assets/tools/geometry.typ": chip,run
#let a = item("tools")
#let safety = rgb("#ffca28")
#let steel = rgb("#171a1e")
#let aluminum = rgb("#e6e4d9")
#let slate = rgb("#101923")
#let bolt(x,y) = {
  ring(x,y,1.65,steel,thick:.53mm)
  seg(x - .84,y+.84,x+.84,y - .84,steel,thick:.35mm)
}
#let hatch(y,c) = {
  for i in range(15) {
    point(11.2*i,y,polygon(fill:c,(0mm,0mm),(5.6mm,0mm),(0mm,8mm),(-5.6mm,8mm)))
  }
}
#poster(a,safety,steel)[
  #on(75,11,81,align(right,tt([BLINK     /     SKY130 HD],steel,size:10pt,weight:700,track:.1em)))
  #hatch(23,steel)
  #point(8,40,rect(width:152mm,height:131mm,stroke:.85mm+steel,fill:none,radius:2.3mm))
  #for x in (14,154) {for y in (46,165) {bolt(x,y)}}
  #point(25.5,45,tt([OPEN  EDA    /    DESIGN  FLOW],steel,size:9.5pt,weight:700))
  #seg(13,53,155,53,steel,thick:.5mm)
  #point(11.6,59,fit(145,"Bungee",[TOOL],steel,track:-.016em))
  #point(11.6,103,fit(145,"Bungee",[BENCH],steel,track:-.016em))
  #seg(13,141,155,141,steel,thick:.5mm)
  #point(15,147,tt([YOSYS     →     OPENROAD     →     KLAYOUT],steel,size:11.5pt,weight:700))
  #for i in range(49) {
    let h = if calc.rem(i,8)==0 {6} else if calc.rem(i,4)==0 {4.5} else {2.6}
    rect-at(23+i*2.54,166 - h,.55,h,steel)
  }
  #point(8,180,rect(width:152mm,height:40mm,fill:steel,radius:2mm))
  #point(15,187,tt([LAB NOTEBOOK   /   #upper(run.top)],aluminum,size:9pt))
  #point(14.6,199,jump(a,fit(94,"Barlow Semi Condensed",a.title,white,weight:900)))
  #seg(117,185,117,215,safety,thick:.52mm)
  #point(123,191,jump(a,fit(31,"Bungee",num(a),safety)))
  #hatch(225,steel)
]
#pagebreak(weak:true)
// The native GDS paths use a lower-left origin. This 2:3 viewport stays inside the die.
#plate(a,slate,white)[
  #point(0,0,chip(area:"5000 2200 16800 25200",width:168mm))
  #rect-at(0,0,168,19,steel)
  #point(10,7,tt([6_final.gds     /    METAL  1–5],safety,size:10pt,weight:700))
  #on(105,7,51,align(right,tt([#run.vias  VIAS],white,size:10pt)))
  #rect-at(10,170,148,57,steel)
  #rect-at(10,170,2,57,safety)
  #point(19,177,tt([#run.mapped MAPPED CELLS   /   #run.wire µm OF ROUTED WIRE],safety,size:9.2pt,weight:700))
  #point(19,187,copy(a,126,white,s:14pt,leading:6.4pt))
  #rect-at(0,232,168,20,steel)
  #point(12,238,tt([BLIT    /    ROUTED DETAIL     +     SKY130 HD],aluminum,size:8.3pt))
]
