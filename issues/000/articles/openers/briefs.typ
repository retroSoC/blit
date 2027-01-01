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
#let peach = rgb("#ffac92")
#let condensed = "Barlow Semi Condensed"

// One colour sequence for the circular arrangement and the facing grid.
#let phase(k) = calc.quo(k,9)*10deg - calc.rem(k,9)*13deg
#let tones = range(total).map(k => {
  let wave = calc.sin(phase(k) - 32deg)
  if wave > .87 { blackish } else if wave < -.7 { peach } else { red }
})
#let chip(x,y,w,angle,tone) = {
  let h = w*7.1/9.65
  point(x - w/2,y - h/2,rotate(angle,origin:center+horizon,
    polygon(fill:tone,stroke:none,(0mm,0mm),(w*1mm,0mm),(w*1mm,h*4.2/7.1*1mm),
      (w*6.3/9.65*1mm,h*1mm),(0mm,h*1mm))))
}
#let orbit(cx,cy) = {
  // One centre and six rings, each with its own angular offset.
  let slots = ((x:0,y:0,t:0deg),)
  let rings = ((8,6.7,10deg),(14,12,-1deg),(20,17.3,-12deg),
               (26,22.6,-23deg),(30,27.9,-34deg),(36,33.2,-45deg))
  for (n,r,offset) in rings {
    for k in range(n) {
      let t = k*360deg/n + offset
      slots.push((x:r*calc.cos(t),y:r*calc.sin(t),t:t))
    }
  }
  assert(slots.len()==tones.len(),message:"Check the In Brief submission count")
  let wave = slots.sorted(key:q => q.y - .41*q.x + 4*calc.sin(q.t*2))
  let colors = tones.sorted(key:c => if c==peach {0} else if c==red {1} else {2})
  for (k,q) in wave.enumerate() {
    chip(cx+q.x,cy+q.y,3.95,q.t+45deg,colors.at(k))
  }
}
#poster(a,whiteish,blackish)[
  #on(52,11.9,104,align(right,tt(upper(date.display("[month repr:long] [year]")),
    blackish,size:10pt,weight:600,track:.08em)))
  #seg(12,21,156,21,blackish,thick:.34mm)
  #point(8.15,40,fit(71,condensed,[IN],blackish,weight:900,track:-.045em))
  #point(9.3,115.4,fit(147,condensed,[BRIEF],red,weight:900,track:-.019em))
  #orbit(120,71)
  #seg(12,177.5,156,177.5,blackish,thick:1mm)
  #point(12,185,tt([08 DISPATCHES],blackish,size:10pt,weight:700,track:.07em))
  #point(11.4,195.4,jump(a,fit(101,condensed,a.title,blackish,weight:900,track:-.012em)))
  #point(123,184,jump(a,fit(33.5,condensed,num(a),red,weight:900,track:-.015em)))
  #seg(12,216.4,112,216.4,blackish,thick:.5mm)
  #seg(108,212.4,112,216.4,blackish,thick:.5mm)
  #seg(108,220.4,112,216.4,blackish,thick:.5mm)
  #seg(12,232,156,232,blackish)
  #on(86,238,70,align(right,tt([BLIT / #issue.id],blackish,size:9pt,track:.08em)))
]
#pagebreak(weak:true)
// Each rotating mark represents one submission. Equal area carries no die dimensions.
#plate(a,whiteish,blackish)[
  #for k in range(total) {
    let row = calc.floor(k/9)
    let col = calc.rem(k,9)
    let phi = phase(k)
    let tone = tones.at(k)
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
