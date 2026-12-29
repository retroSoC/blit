// SPDX-License-Identifier: MIT
#import "../components.typ": *
#import "../journal.typ": journal
#let charcoal = rgb("#171717")
#let violet = rgb("#7630b7")
#let orchid = rgb("#d7acff")
#let mist = rgb("#f6f0fa")
#let brass = rgb("#866017")
#let honey = rgb("#ffdb85")
#let wheat = rgb("#faf4e6")

// All image coordinates are in the original export's millimetres.
#let window(figure,x,y,w,h,wide) = {
  let k = wide / w
  let natural = figure.width * 25.4 / 72
  block(width:wide,height:h*k,clip:true,above:0pt,below:0pt)[
    #place(top+left,dx:-x*k,dy:-y*k,image("/"+figure.path,width:natural*k,height:figure.height*25.4/72*k,fit:"contain",alt:figure.title))
  ]
}
#let deck(body,size:31pt,color:charcoal) = {
  set par(leading:4.5pt)
  big("Anton",size,body,color:color)
}
#let signpost(body,color:violet) = {
  label(body,color:color,size:10.5pt)
  v(1.7mm)
}
#let landmark(title, body, level:1) = {
  show heading: it => body
  heading(level:level, outlined:true,bookmarked:true,title)
}
#let leaf(id, section, name, body, paper, accent, dark, sources, note, byline:none) = {
  pagebreak(weak:true)
  journal("r1",section,name,fill:paper,dark:dark,tint:accent)[
    #set text(fill:if dark {white} else {charcoal},hyphenate:false)
    #set par(leading:5pt,spacing:6pt)
    #body
    #v(1fr)
    #if byline != none {byline; v(2.1mm)}
    #block(width:100%,breakable:false,above:1.6mm)[
    #text(size:8.4pt,fill:accent,weight:700)[#sources#h(1fr)#note]
    ]
  ]
}
#let lift(title, words, color:violet) = {
  rule(color:color,weight:1.3pt)
  v(2mm)
  signpost(title,color:color)
  words
}
#let note(body) = {
  v(1.3mm)
  text(size:8.5pt,body)
}
