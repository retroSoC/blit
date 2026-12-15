// A deliberately minimal connectivity model. Only a via joins M1 and M2.
#import "../layout.typ": ink, plum, lilac, cyan, gold, label, code
#let cross(via: false) = block(width: 66mm, height: 38mm, fill: ink)[
  #let at(x,y,obj) = place(top+left,dx:x*1mm,dy:y*1mm,obj)
  #at(3,3,label(if via {"02  /  WITH VIA"} else {"01  /  CROSSING"}, color: white))
  #at(8,20,rect(width:50mm,height:6mm,fill:gold))
  #at(30,10,rect(width:6mm,height:24mm,fill:cyan))
  #at(30,20,rect(width:6mm,height:6mm,fill:rgb("#bbd894")))
  #at(10,21.7,code("M1"))
  #at(39,10.6,text(fill:cyan,code("M2")))
  #if via {
    at(31,21,rect(width:4mm,height:4mm,fill:plum,stroke:.85pt+white))
    at(35,25,line(end:(5mm,5mm),stroke:.75pt+white))
    at(41,29,text(fill:white,code("V1")))
  }
]
