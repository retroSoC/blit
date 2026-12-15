// Three views of a hypothetical design. Shapes illustrate the tools' roles.
#import "../layout.typ": plum, ink, gold, lilac, cyan, label
#let stage(n) = block(width: 32mm, height: 30mm, fill: ink)[
  #let at(x,y,obj) = place(top+left,dx: x*1mm,dy: y*1mm,obj)
  #let line-to(x,y,w,h, col) = at(x,y,line(end: (w*1mm,h*1mm),stroke: .95pt+col))
  #if n == 1 {
    for (a,b) in ((6,8), (6,18), (16,8), (16,18), (26,13)) {
      if a < 25 { line-to(a,b,10,if a==6 {0} else {13-b},white) }
    }
    line-to(6,8,10,10,white)
    for (a,b) in ((6,8), (6,18), (26,13)) {at(a - 1.7,b - 1.7,circle(radius: 1.7mm,fill: cyan))}
    for b in (8,18) {at(14,b - 2,rect(width:4mm,height:4mm,fill:gold))}
  } else if n == 2 {
    for r in range(5) {
      for c in range(5) {
        at(4+c*4.9,3.5+r*3.8,rect(fill: if calc.even(c+r) {plum} else {lilac},width:4mm,height:3mm))
      }
    }
    line-to(5,5,11,0, gold)
    line-to(16,5,0,15,gold)
    line-to(16,20,10,0,gold)
    line-to(10,16,15,0,cyan)
    line-to(25,16,0,-11,cyan)
  } else {
    for (y, col) in ((18,cyan),(12,lilac),(6,gold)) {
      at(4,y,polygon(fill:col,(0mm,0mm),(12mm,-3.5mm),(24mm,0mm),(12mm,3.5mm)))
    }
  }
  #at(0,24,box(width: 32mm, align(center, label(("NETLIST","ROUTING","LAYERS").at(n - 1), color:white, size: 8.4pt))))
]
