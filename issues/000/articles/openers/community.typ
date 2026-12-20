// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#let a = item("community")
#let tape = json("../../assets/community/frames.json")
#let plum = rgb("#1c0d35")
#let night = rgb("#100b21")
#let candy = rgb("#ff45a1")
#let frost = rgb("#46fddb")
#let vanilla = rgb("#ffeccc")
#let grape = rgb("#503168")
// Five-column display lettering. Each row of a glyph is a five-bit mask.
#let glyphs = (
  C:(15,16,16,16,16,16,15), O:(14,17,17,17,17,17,14), M:(17,27,21,21,17,17,17),
  U:(17,17,17,17,17,17,14), N:(17,25,25,21,19,19,17), I:(31,4,4,4,4,4,31),
  T:(31,4,4,4,4,4,4), Y:(17,17,10,4,4,4,4), B:(30,17,17,30,17,17,30),
  L:(16,16,16,16,16,16,31), D:(30,17,17,17,17,17,30), S:(15,16,16,14,1,1,30))
#let raster(word,x,y,w,c) = {
  let dot=w / (word.len()*6 - 1)
  for (i,key) in word.clusters().enumerate() {
    for (k,mask) in glyphs.at(key).enumerate() {
      for j in range(5) {
        if calc.rem(calc.floor(mask/calc.pow(2,4 - j)),2)==1 {
          rect-at(x+dot*(i*6+j),y+dot*k,dot+.012,dot+.012,c)
        }
      }
    }
  }
}
#let face(mood,x,y,p,c) = {
  for (i,row) in tape.frames.at(mood).enumerate() {
    for (j,pixel) in row.clusters().enumerate() {
      if pixel=="1" {rect-at(x+j*p,y+i*p,p*.916,p*.916,c)}
    }
  }
}
#let star(x,y,r,c) = {
  rect-at(x - 1.5*r,y - r/2,3*r,r,c)
  rect-at(x - r/2,y - 1.5*r,r,3*r,c)
}
#poster(a,plum,vanilla)[
  #for n in range(35) {
    let y = n*2
    let len=2*calc.sqrt(45*45 - (44 - y)*(44 - y))
    rect-at(84 - len/2,85+y,len,1.9 - n*.032,color.mix((candy,34 - n),(rgb("#ffb35b"),n)))
  }
  #for (x,y,r) in ((16,32,1.25),(113,20,.9),(142,114,1.9),(34,108,1),(66,19,1.6),(17,135,1.65),(127,100,.8),(45,31,.8),(50,98,.7)) {
    star(x,y,r,frost)
  }
  #for i in range(12) {rect-at(125+i*2.6,11,1.6,3.5,if i < 8 {frost} else {grape})}
  #raster("COMMUNITY",14,42,143,candy)
  #raster("COMMUNITY",12,39.8,143,vanilla)
  #raster("BUILDS",14.5,70,143,rgb("#9321a0"))
  #raster("BUILDS",12,66.8,143,frost)
  #face("happy",36,90,2,night)
  #rect-at(0,150,168,102,night)
  #for i in range(-8,9) {seg(84+i*11,150,84+i*25,200,grape,thick:.36mm)}
  #for y in (150,153,157.5,164,173,185) {seg(0,y,168,y,grape,thick:.35mm)}
  #seg(0,150,168,150,candy,thick:1mm)
  #rect-at(0,190,168,62,night)
  #point(23,195,jump(a,fit(122,"Bungee",upper(a.title),vanilla,track:-.012em)))
  #on(24,217,120,align(center,jump(a,tt([PRESS START   /   #num(a)],frost,size:14pt,weight:700,track:.08em))))
]
#pagebreak(weak:true)
#plate(a,night,frost)[
  #for (n,t) in tape.timeline.enumerate() {
    let y=44.5*n
    let fg = (frost,candy,frost,vanilla).at(n)
    let bg = (night,plum,night,plum).at(n)
    rect-at(0,y,168,44.5,bg)
    let px = if t.first()=="curious" {1.60} else {2.05}
    let cy = if t.first()=="curious" {15.5} else {18.5}
    face(t.first(),84 - px*tape.width/2,y+22.25 - px*cy,px,fg)
    point(10,y+8,tt("0"+str(n+1),fg,size:11pt,weight:700))
    on(125,y+32,33,align(right,tt(str(t.last())+" ms",fg,size:9pt)))
  }
  #rect-at(0,178,168,49,frost)
  #point(12,186,copy(a,144,night,s:12.5pt,font:"Kodchasan",wt:700,leading:6.5pt))
  #point(12,238,tt([BLIT   /   SOFTWARE FRAMES   +   #tape.width × #tape.height PX],frost,size:8.6pt))
]
