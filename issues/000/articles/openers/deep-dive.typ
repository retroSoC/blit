// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#let a=item("agent-harness")
#let data=json("../../assets/tools/bench.json")
#let indigo=rgb("#101431")
#let blue=rgb("#63f3f7")
#let lilac=rgb("#bcacff")
#let violet=rgb("#6958e8")
#poster(a,indigo,blue)[
  #on(68,12,88,align(right,tt([VERIFICATION      /      RTL],lilac,size:9pt,track:.15em)))
  #for i in range(43) {
    let f=i/42
    let w=227*calc.pow(.927,i)+3
    let h=81*calc.pow(.937,i)+1.2
    let x=84+13*calc.sin(f*300deg)
    let y=101 - 11*f
    point(x - w/2,y - h/2,rotate(-18deg+f*117deg,origin:center+horizon,
      ellipse(width:w*1mm,height:h*1mm,fill:none,stroke:(.22 + f*.29)*1mm+color.mix((blue,1 - f),(violet,f)))))
  }
  #point(14,29,fit(140,"Barlow Semi Condensed",[DEEP],white,weight:900,track:.055em))
  #point(12,129,fit(144,"Barlow Semi Condensed",[DIVE],lilac,weight:900,track:.08em))
  #point(13,184,tt([READ  /  ],blue,weight:700,size:10pt))
  #point(29,184,jump(a,tt(num(a),blue,weight:700,size:10pt)))
  #on(13,197,125,block[
    #set par(leading:10pt)
    #jump(a,display(26pt,a.title,color:white,weight:700))
  ])
]
#pagebreak(weak:true)
#plate(a,lilac,indigo)[
  #point(11.5,12,tt([A SINGLE EDIT],indigo,size:11pt,weight:700,track:.22em))
  #on(85,12,71,align(right,tt([HALF = 4],indigo,size:11pt)))
  #seg(12,22,156,22,indigo,thick:.35mm)
  #for j in range(1,9) {
    let i=9 - j
    let z=if i==1 {indigo} else {color.mix((violet,9 - i),(lilac,i))}
    rect-at(28+2*i,72+1.6*i,50,19,z)
    point(80+2*i,30+1.6*i,fit(79,"Barlow Semi Condensed",[1],z,weight:900,limit:389pt))
  }
  #rect-at(0,149,168,34,indigo)
  #for (j,b) in ((0,data.original),(1,data.mutation)) {
    let y=155+j*13
    point(12,y+.8,tt(if j==0 {[ORIGINAL]} else {[MUTATION]},lilac,size:9.5pt))
    point(53,y,tt(b,if j==0 {blue} else {white},size:16pt,weight:700))
  }
  #point(12,192,copy(a,143,indigo,s:13.5pt,leading:6pt))
  #point(12,238,tt([BLIT    /    CONTROLLED FAULT    +    ICARUS #data.iverilog],indigo,size:8.4pt))
]
