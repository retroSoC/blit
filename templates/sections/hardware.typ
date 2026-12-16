// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let green = rgb("#14774b")
#let nblue = rgb("#183458")
#let department(issue-id,story,body) = sheet(issue-id,story.section, story.topics.first(),tint:green,[
  #strip([Field guide   /   #upper(story.topics.first())], [#story.title],fill:nblue)
  #v(3mm)
  #body
])
#let heading(title) = {
  display(30pt, upper(title), color:green)
  v(3mm)
}
#let key(n,name,body) = grid(columns:(6mm,1fr),gutter:1.7mm,dot-number(n,color:green),[
  #label(name,color:green,size:10pt)
  #v(1mm)
  #text(size:9.5pt,body)
])

#let opener(story) = [
  #let parts = title-parts(story,story.break_after)
  #big("Bungee",32pt,parts.first(),color:green)
  #v(1.5mm)
  #big("Bungee",34pt,parts.last(),color:nblue)
  #v(3mm)
]
