// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let night = rgb("#191d19")
#let clover = rgb("#42d79e")
#let department(issue-id,story,body) = sheet(issue-id,story.section,story.topics.first(),dark:true,tint:clover,fill:night,[
  #set text(fill:white)
  #body
])
#let maker(n,title,src) = {
  rule(color:clover,weight:1.3pt)
  v(1.6mm)
  display(21pt,[#n   #upper(title)],color:clover)
  h(1fr)
  small(src)
  v(2mm)
}

#let opener(story) = [
  #let words = title-parts(story,story.break_after)
  #display(47pt,words.first(),color:white)
  #v(.5mm)
  #display(47pt,words.last(),color:clover)
  #v(3mm)
]
