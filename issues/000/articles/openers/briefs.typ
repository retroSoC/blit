// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#let a = item("briefs")
#let red = rgb("#ed3029")
#let blackish = rgb("#151510")
#let whiteish = rgb("#fffaed")
#let total = 135
#assert(read("../../assets/briefs/tiles.svg").contains(str(total)+" submissions"))
#let stamp = issue.editorial.news_as_of.split("-").map(int)
#let date = datetime(year:stamp.first(),month:stamp.at(1),day:stamp.last())
#poster(a,red,blackish)[
  #on(68,12,88,align(right,tt([NEWS DESK     /     08 DISPATCHES],blackish,size:10pt,weight:700)))
  #seg(12,21,156,21,blackish,thick:.6mm)
  #point(8.2,31,fit(71,"Barlow Semi Condensed",[IN],blackish,weight:900,track:-.045em))
  #for k in range(12) {
    point(98,62,rotate(k*15deg,origin:center+horizon,rect(width:58mm,height:4mm,fill:whiteish,stroke:none)))
  }
  #point(9.3,101,fit(147,"Barlow Semi Condensed",[BRIEF],blackish,weight:900,track:-.019em))
  #seg(12,153,156,153,blackish,thick:1mm)
  #point(12,158,tt(upper(date.display("[month repr:long] [year]")),whiteish,size:12pt,weight:700,track:.09em))
  #on(92,158,64,align(right,tt([BLIT   /   #issue.id],whiteish,size:12pt,weight:700)))
  #rect-at(0,179,168,48,whiteish)
  #point(12,186,tt([IN THIS ISSUE],blackish,size:9pt,weight:700))
  #point(11.5,198,jump(a,fit(101,"Barlow Semi Condensed",a.title,blackish,weight:900)))
  #point(124,188,jump(a,fit(31,"Barlow Semi Condensed",num(a),blackish,weight:900,track:-.03em)))
  #seg(12,217,110,217,blackish,thick:.4mm)
  #seg(106,214,110,217,blackish,thick:.4mm)
  #seg(106,220,110,217,blackish,thick:.4mm)
]
#pagebreak(weak:true)
// Each rotating mark represents one submission. Equal area carries no die dimensions.
#plate(a,whiteish,blackish)[
  #for k in range(total) {
    let row = calc.floor(k/9)
    let col = calc.rem(k,9)
    let phi = row*10deg - col*13deg
    let tone = if calc.sin(phi - 32deg) > .87 {blackish} else if calc.sin(phi - 32deg) < -.7 {rgb("#ffac92")} else {red}
    point(6.5+col*18.1,7.4+row*11.3,rotate(41deg*calc.sin(phi), origin:center+horizon,
      polygon(fill:tone,(0mm,0mm),(9.65mm,0mm),(9.65mm,4.2mm),(6.3mm,7.1mm),(0mm,7.1mm))))
  }
  #seg(12,177.5,156,177.5,blackish,thick:1mm)
  #point(10.6,184,fit(42,"Barlow Semi Condensed",str(total),red,weight:900,track:-.015em))
  #point(12,214,display(14pt,[DESIGNS],color:blackish))
  #point(12,221,tt([ONE SHUTTLE],blackish,size:9pt,weight:700))
  #point(66,184,copy(a,90,blackish,s:12.2pt,leading:5.8pt))
  #seg(12,232,156,232,blackish)
  #point(12,238,source("brief-map",tt([TTGF26g   /   TINY TAPEOUT    +    GRAPHIC BY BLIT],blackish,size:8.5pt)))
]
