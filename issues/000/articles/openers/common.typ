// SPDX-License-Identifier: MIT
#import "../../layout.typ": *
#let on(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,breakable:false,body))
#let rect-at(x,y,w,h,ink) = point(x,y,rect(width:w*1mm,height:h*1mm,fill:ink,stroke:none))
#let seg(x,y,x2,y2,c,thick:.35mm) = point(x,y,line(end:((x2 - x)*1mm,(y2 - y)*1mm),stroke:thick+c))
#let disc(x,y,r,c) = point(x - r,y - r,circle(radius:r*1mm,fill:c,stroke:none))
#let ring(x,y,r,c,thick:.3mm) = point(x - r,y - r,circle(radius:r*1mm,stroke:thick+c))
#let tt(body,tone,size:9pt,weight:500,track:0pt) = text(font:mono,size:size,fill:tone,
  top-edge:"cap-height",bottom-edge:"baseline",weight:weight,tracking:track,ligatures:false,body)
// Scale the point size to a measured line. Do not distort the letterforms.
#let fit(w,face,body,c,weight:400,track:0em,limit:300pt) = context {
  let compact = face == "Barlow Semi Condensed"
  let t(sz) = text(font:if compact {sans} else {face},stretch:if compact {87.5%} else {100%},size:sz,weight:weight,tracking:track,fill:c,
    top-edge:"cap-height",bottom-edge:"baseline",body)
  let ratio = w*1mm / measure(box(t(70pt))).width
  box(t(calc.min(70pt*ratio,limit)))
}
#let copy(a,w,c,s:13pt,leading:5.8pt,font:sans,wt:500) = block(width:w*1mm,breakable:false)[
  #set par(leading:leading,justify:false,spacing:0pt)
  #text(font:font,size:s,fill:c,weight:wt,hyphenate:false,a.opener.note)
]
#let badge(c) = {
  let svg = read("/"+find-art("wordmark").path).replace("fill=\"white\"","fill=\""+c.to-hex()+"\"")
  image(bytes(svg),format:"svg",width:13.4mm,alt:"Blit")
}
#let num(a) = page-number(a.page)
// The outline names the divider. Only the linked article owns a contents row.
#let poster(a,paper,ink,body) = {
  set page(fill:paper,margin:0mm)
  set text(fill:ink,hyphenate:false)
  set par(leading:0pt,spacing:0pt)
  bookmark((section:a.section,title:"Section opener"))
  body
  point(12,11,badge(ink))
  point(12,238,tt(page-number(a.page - 2),ink,size:10pt,weight:700))
}
#let plate(a,paper,ink,body) = {
  set page(fill:paper,margin:0mm)
  set par(leading:0pt,spacing:0pt)
  set text(fill:ink,hyphenate:false)
  body
  on(138,238,18,align(right,tt(page-number(a.page - 1),ink,size:10pt,weight:700)))
}
