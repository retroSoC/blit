// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let teal = rgb("#007c71")
#let mint = rgb("#eff9f6")
#let department(issue-id, story, body) = sheet(issue-id,story.section,story.topics.first(), fill:mint,tint:teal, [
  #place(top + right, dy:-4mm, dx:12mm, block(width:43mm,height:3mm)[
    #for i in range(12) {point(i*3.4,0,circle(radius:.93mm,fill: (teal,rgb("#ff924f"),rgb("#8cd2c9")).at(calc.rem(i,3))))}
  ])
  #body
])
#let lesson(title, size: 31pt) = {
  big("Kodchasan",size,upper(title),color:teal,weight:700)
  v(3mm)
}
#let task(n, title, body) = [
  #label([#n   /   #title],color:teal,size:12pt)
  #v(1.2mm)
  #body
]

#let opener(story) = [
  #let halves = title-parts(story,story.break_after)
  #big("Kodchasan",40pt,halves.first(),color:teal,weight:700)
  #v(1mm)
  #big("Kodchasan",40pt,halves.last(),color:ink,weight:700)
  #v(2.5mm)
]
