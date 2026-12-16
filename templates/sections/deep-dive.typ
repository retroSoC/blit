// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let navy = rgb("#152c48")
#let signal = rgb("#23c4d9")
#let department(issue-id,story,body,night:false) = sheet(issue-id,story.section,[#story.topics.join("   /   ")],
  tint:if night {signal} else {navy},fill:if night {navy} else {white},dark:night,body)
#let chapter(n,title) = {
  label([#n   /   #title],color:navy,size:13pt)
  v(1.6mm)
}
#let band(title,body) = block(width:100%,fill:rgb("#daf3f7"),inset:3.6mm)[
  #subhead(title,color:navy)
  #body
]

#let opener(story) = [
  #let headline = title-parts(story,story.break_after)
  #display(39pt,headline.first(),color:white)
  #v(1mm)
  #display(39pt,headline.last(),color:signal)
  #v(3mm)
]
