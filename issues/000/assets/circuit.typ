// Original concept schematic. Dimensions in the drawing are millimetres.
#import "../layout.typ": ink, plum, sea, gold, label, code
#let circuit = block(width: 136mm, height: 30mm, fill: rgb("#f3e8f3"))[
  #let at(x, y, body) = place(top + left, dx: x*1mm, dy: y*1mm, body)
  #let wire(..xy) = at(0, 0, curve(fill: none, stroke: 1.15pt + ink,
    ..xy.pos().enumerate().map(((i, p)) => if i==0 {curve.move((p.first()*1mm, p.last()*1mm))} else {curve.line((p.first()*1mm, p.last()*1mm))})))
  #at(5, 7, rect(width: 27mm, height: 16mm, inset: 0pt, fill: plum,
    align(center+horizon, label([OUTPUT], size: 11pt, color: white))))
  #wire((32,15), (50,15), (51.5,12.3), (54.5,17.7), (57.5,12.3), (60.5,17.7),
        (63.5,12.3), (66.5,17.7), (68,15), (113,15), (113,20))
  #wire((109,20),(117,20))
  #wire((110.5,21.5),(115.5,21.5))
  #wire((112,23),(114,23))
  #at(84, 11.5, polygon(fill: ink, (0mm,0mm), (7mm,3.5mm), (0mm,7mm)))
  #wire((91,11.5), (91,18.5))
  #for x in (87,90.5) {
    at(x, 9.5, line(end: (3.6mm,-3.6mm),stroke: 1pt+plum))
    at(x+3.6, 5.9, polygon(fill: plum, (0pt,0pt),(-2.1mm,0pt),(0pt,2.1mm)))
  }
  #at(36, 9.4, code("led"))
  #at(53, 5.7, label([LIMIT R]))
  #at(79, 19, label([A]))
  #at(87, 21, label([LED]))
  #at(95, 19, label([K]))
  #at(119, 19, label([GND]))
  #at(39, 14.1, circle(radius: 0.9mm, fill: ink))
]
