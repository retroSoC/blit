// The two panels share locations. Only the path changes.
#import "../../layout.typ": point, label, ink, gold
#let route(routed:false) = block(width:66mm,height:43mm,fill:ink)[
  #for i in range(5) {
    for j in range(7) {
      point(5+8*j,10+6*i,rect(width:7mm,height:4.5mm,fill:rgb("#49455a")))
    }
  }
  #point(26,13,rect(width:16mm,height:19mm,fill:rgb("#af609a"),inset:0pt,align(center+top,pad(top:2mm,label("block",color:white)))))
  #for x in (7,57) {point(x,21,circle(radius:1.6mm,fill:gold))}
  #if routed {
    point(8.6,22.6,curve(stroke:1.5pt+gold,curve.move((0mm,0mm)),curve.line((13mm,0mm)),curve.line((13mm,-13.6mm)),curve.line((37mm,-13.6mm)),curve.line((37mm,0mm)),curve.line((50mm,0mm))))
  } else {
    point(8.6,22.6,line(length:50mm,stroke:(paint:gold,thickness:1.2pt,dash:"dashed")))
  }
  #point(4,3,label(if routed {"02   /   Detour"} else {"01   /   Endpoints"},color:white))
]
