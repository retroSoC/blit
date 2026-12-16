// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let marine = rgb("#005879")
#let mist = rgb("#e9f6fc")
#let department(issue-id,story,body) = sheet(issue-id,story.section,story.topics.first(),tint:marine,fill:mist,body)
#let brush(title,size:32pt,color:marine) = big("Kalam",size,upper(title),weight:700,color:color)
#let instruction(n,title) = {
  grid(columns:(9mm,1fr),gutter:2mm,align:horizon,
    circle(radius:4.5mm,fill:marine,inset:0pt,align(center+horizon,display(14pt,str(n),color:white))),
    brush(title,size:18pt))
  v(2mm)
}
#let kit(title,body) = block(fill:marine,inset:3.5mm,width:100%)[
  #label(title,color:rgb("#9afaff"),size:11pt)
  #v(2mm)
  #text(fill:white,body)
]

#let opener(story) = [
  #let parts = title-parts(story,story.break_after)
  #block(width:100%,fill:rgb("#152534"),inset:5mm)[
    #brush(parts.first(),size:41pt,color:white)
    #v(3mm)
    #brush(parts.last(),size:38pt,color:rgb("#67e2ff"))
  ]
  #v(3mm)
]
