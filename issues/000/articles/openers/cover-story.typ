// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "common.typ": *
#let a = item("layout")
#let lime = rgb("#D9FC21")
#let aqua = rgb("#55ECE6")
#let chalk = rgb("#FFFDF4")
#let sight(x,y,d) = {
  seg(x - d,y,x+d,y,aqua,thick:.38mm)
  seg(x,y - d,x,y+d,aqua,thick:.38mm)
}
#let upright(w,words,c) = rotate(-90deg,reflow:true,fit(w,"Anton",words,c,track:.021em))
#poster(a,black,chalk)[
  #for i in range(7) {
    ring(156,92,26+i*5,rgb("#48604c"),thick:.22mm)
  }
  #seg(108,92,168,92,lime)
  #seg(156,0,156,153,lime)
  #disc(156,92,3.4,lime)
  #sight(16,35,3.6)
  #sight(131,35,3.6)
  #point(9,46,upright(132,[COVER],chalk))
  #point(71,46,upright(132,[STORY],lime))
  #sight(16,190,3.6)
  #sight(131,190,3.6)
  #point(12,203,jump(a,display(25pt,a.title,color:chalk,weight:700)))
  #on(112,201,44,align(right,jump(a,tt(num(a),lime,size:30pt,weight:700))))
  #seg(12,222,156,222,chalk,thick:.22mm)
]
#pagebreak(weak:true)
#plate(a,black,chalk)[
  #point(12,12,tt([ECOS     /     EDGE STUDIES],lime,size:9pt,track:.08em))
  #on(96,12,60,align(right,tt([STRIPS  01–05],aqua)))
  #for i in range(61) {
    let x = 9+i*2.5
    let h = if calc.rem(i,10)==0 {4} else if calc.rem(i,5)==0 {2.5} else {.95}
    seg(x,25 - h,x,25,rgb("#9ba1a4"),thick:.17mm)
    seg(x,183,x,183+h,rgb("#9ba1a4"),thick:.17mm)
  }
  // Vertical windows across the source in left-to-right order. Leave the seams visible.
  #for (i,x) in (0, .217, .41, .622, .802).enumerate() {
    let shift = (0, 5.6, 2.8, 8.4, 1.4).at(i)
    point(8.5+i*30.7,29+shift,detail-window(cover-art.die,(x,0),28.2mm,140.6mm,151mm))
  }
  #sight(5,26,2)
  #sight(163,26,2)
  #sight(5,182,2)
  #sight(163,182,2)
  #point(12,194,copy(a,141,chalk,s:14pt,leading:7pt))
  #point(12,238,cover-credit(tt([LAYOUT  ©  ECOS   /   FIVE DETAILS IN ORIGINAL COLORS],aqua,size:8.5pt)))
]
