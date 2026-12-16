// Two generic silhouettes. The forms demonstrate motion, not product geometry.
#import "../../layout.typ": point, ink, gold
#let green = rgb("#39dfa0")
#let profile(arm:false) = block(width:58mm,height:57mm,fill:rgb("#243f39"))[
  #for i in range(3){point(5+i*7,4,rect(width:5mm,height:1mm,fill:green))}
  #point(6,49,line(length:46mm,stroke:1pt+green))
  #if arm {
    point(9,45,rect(width:18mm,height:4mm,fill:white))
    point(18,44,curve(stroke:(paint:white,thickness:4mm,join:"round"),curve.move((0mm,0mm)),curve.line((10mm,-15mm)),curve.line((-2mm,-30mm)),curve.line((21mm,-23mm)),curve.line((23mm,-14mm))))
    for (x,y) in ((18,44),(28,29),(16,14),(39,21)){point(x - 3.2,y - 3.2,circle(radius:3.2mm,fill:green,stroke:.9pt+ink))}
    point(39,30,line(end:(-2mm,5mm),stroke:2pt+gold))
    point(43,29,line(end:(4mm,4mm),stroke:2pt+gold))
    point(39,41,rect(width:8mm,height:8mm,fill:gold))
  } else {
    point(20,30,rect(width:18mm,height:16mm,radius:4mm,fill:green))
    point(13,44,rect(width:32mm,height:5mm,radius:1mm,fill:white))
    point(10,14,rotate(-9deg,rect(width:38mm,height:21mm,radius:7mm,fill:white)))
    for (x,y) in ((17,21),(32,18)) {
      point(x,y,circle(radius:4.4mm,fill:ink))
      point(x+3,y+1,circle(radius:1.8mm,fill:green))
    }
    point(21,19,line(end:(-5mm,-7mm),stroke:2pt+white))
    point(36,16,line(end:(4mm,-8mm),stroke:2pt+white))
    for (x,y) in ((14,10),(38,6)){point(x,y,circle(radius:2mm,fill:gold))}
  }
]
