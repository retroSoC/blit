// SPDX-License-Identifier: MIT
#import "../components.typ": *

#let red = rgb("#d93636")
#let department(issue-id, story, body) = sheet(issue-id, story.section, [News desk   /   Dated highlights], body, tint: red)
#let dated(date, category) = {
  rule(color: red,weight: 2pt)
  v(1mm)
  label(date, color: red, size: 10pt)
  h(1fr)
  label(category, color: ink)
  v(2mm)
}
#let bulletin(date, headline, source-line, body) = [
  #rule(color: red,weight: 1.6pt)
  #v(1.2mm)
  #label(date, color: red)
  #v(2mm)
  #display(16pt, upper(headline))
  #v(1.8mm)
  #body
  #v(2mm)
  #source-line
]

#let opener(story) = [
  #display(36pt,upper(story.title))
]
