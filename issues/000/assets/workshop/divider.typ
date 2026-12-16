// Conceptual relationships, the sampled run is in trace.typ.
#import "../../layout.typ": point, label, ink
#let blue = rgb("#045977")
#let divider = block(width:136mm,height:33mm,fill:white)[
  #for (row,period) in (1,4).enumerate(){
    let y=10+row*14
    point(3,y - 3,label(if row==0 {"TICKS"} else {"LED"},color:blue))
    for i in range(16){
      let x=22+i*6.8
      if row==0 {
        point(x,y,line(end:(0mm,-6mm),stroke:1pt+ink))
        point(x,y - 6,line(length:3.4mm,stroke:1pt+ink))
        point(x+3.4,y - 6,line(end:(0mm,6mm),stroke:1pt+ink))
        point(x+3.4,y,line(length:3.4mm,stroke:1pt+ink))
      } else {
        let high=calc.odd(calc.floor((i+1)/period))
        let col=rgb("#ed613c")
        point(x,if high {y - 6} else {y},line(length:6.8mm,stroke:1.5pt+col))
        if calc.rem(i+1,period)==0 {
          point(x,y,line(end:(0mm,-6mm),stroke:1.5pt+col))
          point(x - .4,y+3,label(str(i+1),size:8pt,color:blue))
        }
      }
    }
  }
]
#let sample = block(width:136mm,height:23mm,fill:blue)[
  #point(7,11,line(length:122mm,stroke:.8pt+white))
  #for (x,t,l) in ((12,"Falling","Set reset"),(63,"Rising","Update"),(102,"+1 ns","Compare")) {
    point(x,4,label(t,color:white))
    point(x+3,9,circle(radius:2mm,fill:rgb("#7af3ff")))
    point(x,16,label(l,color:white))
  }
]
