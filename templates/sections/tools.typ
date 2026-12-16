// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let yellow = rgb("#ffd347")
#let carbon = rgb("#25272b")
#let department(issue-id,story,body,dark:false) = sheet(issue-id,story.section,story.topics.first(),fill:if dark {carbon} else {white},dark:dark,tint:if dark {yellow} else {ink},[
  #if dark {set text(fill:white); body} else {body}
])
#let tool(n, title, filename) = {
  strip([Station #n], code(filename), fill: yellow,color:carbon)
  v(3mm)
  big("Bungee", 31pt, title)
  v(3mm)
}
#let takeaway(title, body) = panel(title,body,fill:rgb("#fff2bd"))

#let opener(story) = [
  #let parts = title-parts(story,story.break_after)
  #big("Bungee",38pt,parts.first(),color:yellow)
  #v(1.4mm)
  #big("Bungee",38pt,parts.last(),color:white)
  #v(4mm)
]
