// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let department(issue-id, story, body, dark: false, fill: auto) = sheet(
  issue-id, story.section, story.topics.first(), body, fill: if fill != auto {fill} else if dark {plum} else {white}, dark: dark)
#let opener(story) = {
  let (first, second) = title-parts(story, story.break_after)
  big("Anton", 64pt, first, color: white)
  v(1mm)
  big("Anton", 64pt, second, color: gold)
}
#let landmark(n, title, body) = [
  #display(19pt, n, color: gold) #h(1mm)#label(title, color: white, size: 10pt)
  #v(1mm)
  #text(size: 9pt, body)
]
#let loupe(art, x, y, w, h) = block(width: 66mm, height: 37mm, clip: true)[
  #place(top+left, dx: -x*w, dy: -y*h, art(width:w,height:h))
]
