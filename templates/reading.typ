// SPDX-License-Identifier: MIT
// One running title per spread. Full-bleed stories can place the head
// directly in a caption band, independently of the outer folio.
#import "components.typ": *
#let reading-head(section, title, accent, fg) = box[
  #display(11pt, upper(section), color:accent)
  #h(2.1mm)#text(font:sans,size:9.7pt,weight:500,fill:fg,title)
]
#let reading-foot(short, fg, accent, inset:16) = context {
  let n=counter(page).get().first()
  let left-page=calc.even(n - counter("standalone-plate").get().first())
  let width=168 - 2*inset
  let number=display(12pt,page-number(n),color:accent)
  let imprint=display(10.4pt,[Blit],color:fg)
  point(inset,237.7,line(length:width*1mm,stroke:.5pt+fg.transparentize(64%)))
  point(if left-page {inset} else {168 - inset - 7},237.7,
    line(length:7mm,stroke:1.6pt+accent))
  let copy=if left-page [#number#h(2.3mm)#imprint] else [
    #imprint#h(1.5mm)#text(fill:accent,weight:700)[·]#h(1.5mm)
    #text(font:sans,size:9.2pt,weight:550,fill:fg,short)#h(2.8mm)#number
  ]
  point(inset,241.5,block(width:width*1mm,above:0pt,below:0pt,
    align(if left-page {left}else{right},copy)))
}
#let reading-page(section,title,body,short:none,fill:white,fg:ink,accent:ink) = {
  let margin-art = context {
    if calc.even(counter(page).get().first() - counter("standalone-plate").get().first()) {
      point(16,7.1,reading-head(section,title,accent,fg))
    }
    reading-foot(if short==none {title} else {short},fg,accent)
  }
  set page(margin:(x:16mm,top:18mm,bottom:18mm),fill:fill,background:margin-art)
  body
}
#let anchor(body, color) = text(fill:color,weight:600,
  underline(offset:1.35pt,stroke:.38pt+color,body))

// Flow pages and fixed artwork share the same trim, outer folios and title.
#let article-page(section,title,body,short:none,fill:white,dark:false,tint:none) = {
  let fg=if dark {white} else {rgb("#15272d")}
  reading-page(section,title,body,short:short,fill:fill,fg:fg,
    accent:if tint==none {fg} else {tint})
}
