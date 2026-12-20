// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#let a = item("blink")
#let cream = rgb("#fff5da")
#let blue = rgb("#1746ae")
#let pencil = rgb("#112b61")
#let vermilion = rgb("#df4233")
#let pen(word,size:17pt,c:blue) = big("Kalam",size,word,color:c,weight:700)
#let scratch(x,y,pts,c:blue,weight:.72mm) = point(x,y,polygon(
  fill:none,stroke:(paint:c,thickness:weight,join:"round",cap:"round"),
  ..pts, ..pts.rev()))
#let underline(x,y,w) = point(x,y,curve(stroke:(paint:vermilion,thickness:1.1mm,cap:"round"),
  curve.move((0mm,2mm)),curve.cubic((32mm,-2mm),(w - 33mm,1mm),(w,-1mm))))
#poster(a,cream,blue)[
  #for y in range(24,232,step:9) {seg(0,y,168,y,rgb("#b2c7d8"),thick:.23mm)}
  #seg(24,22,24,252,rgb("#f59a8d"))
  #for y in (45,126,207) {
    disc(9,y,3.6,rgb("#e2d9bb"))
    disc(9,y+.55,3.15,white)
  }
  #point(104,10,pen([lab notes / 01],size:15pt))
  #point(24,42,rotate(-7deg,fit(124,"Kalam",[Work],blue,weight:700)))
  #point(46,92,rotate(-7deg,fit(100,"Kalam",[shop],blue,weight:700)))
  #underline(42,142,106mm)
  #underline(69,144,73mm)
  #point(143,28,rotate(12deg,pen([+],size:33pt,c:vermilion)))
  #point(30,101,rotate(-10deg,pen([\*],size:37pt,c:vermilion)))
  #scratch(30,161,((0mm,0mm),(6mm,-.2mm),(6.6mm,-10mm),(19mm,-10mm),(19.3mm,.5mm),(32mm,0mm),(32mm,-9.6mm),(45mm,-9.9mm),(45mm,.1mm),(55mm,.5mm)))
  #point(89,155,rotate(-5deg,pen([tick, tick…],size:15pt)))
  #on(29,179,74,block[
    #set par(leading:9pt)
    #jump(a,pen(a.title,size:22pt,c:pencil))
  ])
  #point(130,188,rotate(-8deg,jump(a,pen(num(a),size:36pt,c:vermilion))))
  #point(120,178,rotate(-7deg,ellipse(width:35mm,height:26mm,fill:none,stroke:vermilion+.85mm)))
  #point(28,216,pen([Verilog   /   First build],size:14pt))
]
#pagebreak(weak:true)
#plate(a,white,blue)[
  #point(5.5,9,picture("diode",width:157mm))
  #for (x,y,X,Y) in ((62,37,56,28),(71,31,68,17),(84,29,84,12),(96,31,100,17),(106,35,113,24),(112,44,124,37),(55,47,42,42)) {
    seg(x,y,X,Y,vermilion,thick:1.12mm)
  }
  #point(13,65,rotate(-9deg,pen([red lens],size:19pt)))
  #point(34,74,curve(stroke:(paint:blue,thickness:.72mm,cap:"round"),
    curve.move((0mm,0mm)),curve.cubic((5mm,7mm),(16mm,7mm),(24mm,0mm)),
    curve.line((18mm,-.2mm)),curve.move((24mm,0mm)),curve.line((22mm,5mm))))
  #point(108,139,rotate(6deg,pen([two leads],size:17pt)))
  #point(99,134,curve(stroke:(paint:blue,thickness:.72mm,cap:"round"),
    curve.move((28mm,2mm)),curve.cubic((22mm,-8mm),(10mm,-7mm),(0mm,0mm)),
    curve.line((1.5mm,-5mm)),curve.move((0mm,0mm)),curve.line((5mm,1mm))))
  #rect-at(0,166,168,86,cream)
  #seg(0,166,168,166,blue,thick:.52mm)
  #point(15,178,copy(a,138,pencil,s:16pt,font:"Kalam",wt:700,leading:8pt))
  #point(15,238,photo-credit("diode",color:blue))
]
