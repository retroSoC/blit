// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#let a = item("hardware")
#let blue = rgb("#103967")
#let cool = rgb("#dcecf7")
#let pale = rgb("#86cde7")
#let dim = rgb("#35658d")
#let bright = rgb("#f6f9ff")
#let cross(x,y,w,tone) = {
  seg(x - w,y,x+w,y,tone,thick:.26mm)
  seg(x,y - w,x,y+w,tone,thick:.26mm)
}
#let indices(tone) = {
  for i in range(5) {
    let y = 42+i*33
    seg(0,y,6,y,tone,thick:.3mm)
    point(2,y+4,tt(("A","B","C","D","E").at(i),tone,size:8pt))
  }
}
#poster(a,blue,bright)[
  #indices(pale)
  #point(105,12,tt([FIELD GUIDE  /  PCB],pale,size:10pt))
  #point(11,23,rect(width:146mm,height:202mm,stroke:pale+.38mm,fill:none))
  #for j in range(7) {
    seg(11,28+15*j,157,28+15*j,dim,thick:.18mm)
  }
  #for i in range(11) {seg(14+14*i,23,14+14*i,131,dim,thick:.18mm)}
  #point(20,35,tt([H1    /    PAD DETAIL],bright,size:12pt,weight:700,track:.09em))
  #point(19,56,rect(width:130mm,height:40mm,fill:none,stroke:bright+.7mm))
  #for i in range(4) {
    let x=37+i*31.3
    if i==0 {
      point(x - 12.4,63.6,rect(width:24.8mm,height:24.8mm,stroke:bright+.65mm,fill:dim))
    } else {
      disc(x,76,12.4,dim)
      ring(x,76,12.4,bright,thick:.65mm)
    }
    disc(x,76,8.3,blue)
    ring(x,76,8.3,pale)
    cross(x,76,16,pale)
  }
  #seg(37,88.5,37,108,pale)
  #seg(37,108,49,113,pale)
  #point(52,112,tt([SQUARE PAD],bright,size:9pt,weight:700))
  #seg(131,63.5,131,40,pale)
  #seg(131,40,120,36,pale)
  #point(94,34,tt([ROUND PAD],bright,size:9pt,weight:700))
  #seg(11,131,157,131,pale)
  #point(15,138,fit(137,"Barlow Semi Condensed",[HARDWARE],bright,weight:700,track:.01em))
  #point(15,166,fit(78,"Barlow Semi Condensed",[TOUR],bright,weight:700,track:.04em))
  #point(105,173,tt([REF. / H1],pale,size:10pt))
  #point(105,181,tt([STUDY   01],pale,size:10pt))
  #seg(11,196,157,196,pale)
  #seg(117,196,117,225,pale)
  #point(16,202,tt([IDENTIFICATION],pale,size:8pt,track:.12em))
  #point(16,211,jump(a,fit(97,"Barlow Semi Condensed",a.title,white,weight:700)))
  #on(119,206,36,align(center,jump(a,tt(num(a),bright,size:32pt,weight:700))))
  #point(60,238,tt([GRAPHIC STUDY    /    NOT TO SCALE],pale,size:8pt))
]
#pagebreak(weak:true)
#plate(a,cool,blue)[
  #for i in range(15) {seg(12*i,0,12*i,181,rgb("#c3d8e7"),thick:.16mm)}
  #for j in range(16) {seg(0,12*j,168,12*j,rgb("#c3d8e7"),thick:.16mm)}
  #point(12,12,tt([ECOS      /      TOP VIEW],blue,size:10pt,weight:700))
  #on(103,12,53,align(right,tt([FIG.  01],blue,size:10pt)))
  #point(2,34,picture("ecos-board",width:164mm))
  #for (x,t) in ((46,"H1"),(105,"USB"),(139,"SW9")) {
    point(x - 2,22,tt(t,blue,size:9pt,weight:700))
    seg(x,26.8,x,33,blue,thick:.28mm)
    disc(x,33,.9,blue)
  }
  #rect-at(0,181,168,46,blue)
  #point(12,188,copy(a,144,bright,s:13pt,leading:6pt))
  #point(12,238,ecos("board",tt([DEVELOPMENT BOARD   /   PHOTO © ECOS],blue,size:8.4pt)))
]
