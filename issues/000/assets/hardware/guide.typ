// Proportions reference the two views in the Ogidya photograph.
#import "../../layout.typ": point, dot-number, label, code, ink, picture
#let blue = rgb("#183458")
#let green = rgb("#11754a")
#let board = block(width:94.5mm,height:108mm)[
  #picture("pico",width:94.5mm,height:108mm)
  #for (n,x,y) in ((1,77,2),(2,53,22),(3,66,36),(4,54,50),(5,70,68),(6,17,21)){
    point(x,y,dot-number(n,color:green))
  }
]
#let architecture = block(width:136mm,height:65mm,fill:blue)[
  #let box-at(x,y,w,name) = point(x,y,block(width:w*1mm,height:10mm,fill:white,inset:0pt,align(center+horizon,label(name,color:blue,size:10pt))))
  #point(35,5,rect(width:66mm,height:55mm,stroke:.65pt+white))
  #point(39,9,label("RP2040",color:rgb("#70f0b7")))
  #for x in (53,83){point(x,24,line(end:(0mm,19mm),stroke:.9pt+white))}
  #point(16,23,line(length:31mm,stroke:1pt+white))
  #point(16,46,line(length:31mm,stroke:1pt+white))
  #point(53,34,line(length:30mm,stroke:1pt+white))
  #point(94,46,line(length:20mm,stroke:1pt+white))
  #point(114,23,line(end:(0mm,23mm),stroke:1pt+white))
  #box-at(4,18,24,"Flash")
  #box-at(4,41,24,"USB port")
  #box-at(40,18,26,"XIP / QSPI")
  #box-at(40,41,26,"USB")
  #box-at(70,18,25,"Cores x 2")
  #box-at(70,41,25,"I/O + PIO")
  #box-at(107,18,24,"LED")
  #box-at(107,41,24,"GPIO")
  #point(63,32,circle(radius:2mm,fill:rgb("#70f0b7")))
]
#let pins = [
  #table(columns:(1fr,1.2fr,1.1fr),stroke:none,inset:1.8mm,
    fill:(x,y)=>if y==0 {blue} else if calc.odd(y) {rgb("#dcefe4")},
    ..("SDK default","GPIO","Role").map(t=>label(t,color:white)),
    [UART0],[GP0 / GP1],[TX / RX],
    [I2C0],[GP4 / GP5],[SDA / SCL],
    [Indicator],[GP25],[Onboard LED])
]
