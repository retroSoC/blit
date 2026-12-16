// An original conceptual feedback loop. All labels are editable text.
#import "../../layout.typ": point, label, display, ink, code
#let blue = rgb("#152c48")
#let ice = rgb("#46e1f1")
#let pipeline = block(width:136mm,height:93mm,fill:blue)[
  #for x in range(4,136,step:5) {
    for y in range(4,93,step:5) {point(x,y,circle(radius:.18mm,fill:rgb("#496579")))}
  }
  #let node(x,y,n,title,sub) = point(x,y,block(width:50mm,fill:rgb("#203e5b"),stroke:.65pt+ice,inset:2.3mm)[
    #label([#n   /   #title],color:ice,size:10pt)
    #v(1mm)
    #text(size:9pt,fill:white,sub)
  ])
  #let arrow(x,y,angle) = point(x,y,rotate(angle,origin:center+horizon,polygon(fill:ice,(0mm,0mm),(3mm,1.8mm),(0mm,3.6mm))))
  #for x in (33,103) {point(x,21,line(end:(0mm,55mm),stroke:1pt+ice))}
  #for y in (14,77) {point(56,y,line(length:24mm,stroke:1pt+ice))}
  #arrow(67,12.2,0deg)
  #arrow(67,75.2,180deg)
  #for y in (28,60) {
    arrow(101.5,y,90deg)
    arrow(31.5,y,-90deg)
  }
  #node(8,7,"01","Propose",[Edit a working copy])
  #node(78,7,"02","Compile",[Check the module])
  #node(78,38,"03","Run",[Drive a fixed stimulus])
  #node(78,70,"04","Compare",[Read the first mismatch])
  #node(8,70,"05","Report",[Keep inputs and evidence])
  #node(8,38,"06","Decide",[Revise or stop])
  #point(61,42,box(width:14mm,align(center,label("RTL",size:14pt,color:ice))))
]
#let divergence = block(width:136mm,height:45mm,fill:blue)[
  #for (i,cell) in ("EDGE","1","2","3","4","5").enumerate() {
    let x = if i == 0 {5} else {28+i*17}
    if i == 4 {point(x - 5,3,rect(width:15mm,height:39mm,fill:rgb("#7a3951")))}
    point(x,6,label(cell,color:ice))
    for (j,row) in (("Expected",0,0,0,1,1),("Late",0,0,0,0,1)).enumerate(){
      point(x,17+12*j,text(fill:white,code(str(row.at(i)))))
    }
  }
]
