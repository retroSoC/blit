// SPDX-License-Identifier: MIT
#import "../components.typ": *
#let parchment = rgb("#F6F1E7")
#let carbon = rgb("#302A25")
#let pencil = rgb("#51463B")
#let burnt = rgb("#A64212")
#let tangerine = rgb("#D96A28")
#let peach = rgb("#E3A66C")
#let lake = rgb("#355D70")
#let tape-blue = rgb("#94B9D3")
#let cm = rgb("#D3C4B1")
#let unit(x,y) = (x*1mm,y*1mm)
#let base(size,body,tone:carbon,bold:400) = text(font:sans,weight:bold,size:size,fill:tone,top-edge:"cap-height", bottom-edge:"baseline",body)
#let type(size,body,tone:pencil) = text(font:mono,size:size,fill:tone,top-edge:"cap-height",bottom-edge:"baseline",body)
#let hand(size,body,tone:burnt) = text(font:"Kalam",weight:700,size:size,top-edge:"cap-height",bottom-edge:"baseline",fill:tone,body)
#let stroke(color,weight) = (paint:color,thickness:weight,join:"round",cap:"round")
#let sketch(..parts,tone:carbon,weight:.55mm,inside:none) = curve(..parts.pos(),stroke:stroke(tone,weight),fill:inside)
#let dash(x,y,w,tone:peach,weight:.35mm) = point(x,y,sketch(
  curve.move(unit(0,.5)),curve.cubic(unit(w*.25,-.24),unit(w*.72,.82),unit(w,.12)),tone:tone,weight:weight))
#let texture = {
  // Fixed coordinates keep the paper grain identical on repeat exports.
  for k in range(650) {
    let x=calc.rem(k*8237+k*k*13,16671)/100 - 16
    let y=calc.rem(k*5381+k*k*19,25051)/100 - 18
    let d=calc.rem(31*k,23)
    point(x,y,line(end:unit(.12+d*.027,(d - 11)*.035),stroke:(.035mm+d*.003mm)+rgb("#80563420")))
  }
}
#let tape(x,y,w,angle) = point(x,y,rotate(angle, polygon(
  unit(.37,0), unit(w,0), unit(w - .23,.75),unit(w,1.35),unit(w - .26,2),unit(w,2.8),unit(w - .26,3.7),
  unit(0,3.79),unit(.2,3.21),unit(0,2.32),unit(.3,1.72),unit(0,.83),fill:tape-blue.transparentize(18.8%))))
#let ring(w,h,ink:tangerine,weight:.38mm) = sketch(
  curve.move(unit(h*.48,.12)),
  curve.cubic(unit(w*.34,-.10),unit(w*.73,.09),unit(w - h*.5,.02)),
  curve.cubic(unit(w+.17,.05),unit(w+.24,h - .05),unit(w - h*.49,h)),
  curve.cubic(unit(w*.7,h+.1),unit(w*.24,h - .03),unit(.48*h,h)),
  curve.cubic(unit(-.15,h),unit(-.1,.05),unit(h*.52,.08)),
  curve.line(unit(h*.92,-.06)),tone:ink,weight:weight,inside:parchment)
#let dated(e) = {
  let parts = e.date.split("-")
  let months=("JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC")
  parts.last()+" "+months.at(int(parts.at(1))-1)+" "+parts.first()
}
#let stamp(e,w:31,h:7.9) = box(width:w*1mm,height:h*1mm)[
  #point(0,0,ring(w,h))
  #place(top+left,dy:.2mm,block(width:w*1mm,height:h*1mm,align(center+horizon,hand(11.4pt,dated(e)))))
]
#let head-size(title,limit,bodywidth) = {
  let w=measure(display(limit,title,color:carbon)).width
  calc.min(limit,limit*(bodywidth/w))
}
#let trail(n) = {
 for i in range(13){
   point(3.52*i,0, circle(radius:if i==n - 1 {1.04mm}else{.66mm},fill:if i < n{tangerine}else{rgb("#D7C9B7")}))
 }
}
#let border-scribble(w,h,pen:carbon) = sketch(curve.move(unit(0,1)),curve.cubic(unit(-.3,h*.3),unit(.6,h*.75),unit(.1,h)),
 curve.line(unit(w,h - .16)),curve.line(unit(w+.14,0)),curve.cubic(unit(w*.6,.27),unit(w*.4,-.34),unit(-.35,.13)),curve.line(unit(.13,2.2)),weight:.48mm,tone:pen)
