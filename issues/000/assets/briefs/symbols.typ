// Three editorial symbols for documents, compilers and signal traces.
#import "../../layout.typ": point, ink
#let stamp(n, hue) = block(width: 100%, height: 31mm, fill: ink)[
  #let bar(x,y,w,h,paint) = point(x,y,rect(width:w*1mm,height:h*1mm,fill:paint))
  #if n == 1 {
    for i in range(3) {
      bar(8+i*4,4+i*2,16,18, if i==2 {white} else if i==1 {hue} else {rgb("#ffd2c9")})
    }
    for i in range(3) { bar(19,12+i*3,10,1,ink) }
  } else if n == 2 {
    for i in range(3) {
      bar(5,6+i*8,9,3,white)
      point(14,7.5+i*8,line(end:(12mm,(8-i*8)*1mm),stroke:1.1pt+white))
    }
    bar(26,11,10,9,hue)
  } else {
    for i in range(4) {
      bar(4+i*9,7,4.5,1,white)
      bar(8+i*9,7,.7,7,white)
      bar(8+i*9,13,5,1,white)
      if i < 3 {bar(12.5+i*9,7,.7,7,white)}
    }
    bar(4,23,18,1,hue)
    bar(21.5,18,.8,6,hue)
    bar(22,18,16,1,hue)
  }
]
