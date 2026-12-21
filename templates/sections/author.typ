// SPDX-License-Identifier: MIT
#import "../components.typ": *
#import "people.typ": directory-avatar, if-linked

// The opening page inherits a personal byline from the issue record.
// Surface, accent, and foreground follow the department's existing palette.
#let themes = (
  layout:        ("#202320", "#D9FC21", "#FAF9F4"),
  ics55:         ("#FBE7E3", "#AD292F", "#302329"),
  retrosoc:      ("#2B2234", "#D7ACFF", "#FAF9F4"),
  physical-design: ("#E3F1E8", "#006461", "#203F43"),
  classroom:     ("#D7F0E8", "#006461", "#12332F"),
  tools:         ("#17191B", "#FFCC29", "#FAF9F4"),
  agent-harness: ("#0C203C", "#45DFE8", "#FAF9F4"),
  blink:         ("#D2EAF5", "#075B81", "#122D40"),
  hardware:      ("#102843", "#D9FC21", "#FAF9F4"),
  community:     ("#102820", "#67ECC3", "#FAF9F4"),
)

#let author-strip(story, person, picture, art) = {
  let row = person.bylines.at(story.id)
  let full = row.format == "full"
  let (ground, accent, ink-color) = themes.at(story.id).map(c => rgb(c))
  let side = if full {18.5mm} else {15mm}
  let inset = if full {3mm} else {2.25mm}
  let name-size = if full {12pt} else {11pt}
  let profile = person.github
  let face = directory-avatar(person, picture, side)
  let detail = [
    #set text(font:sans, weight:400, size:9pt, stretch:100%, fill:ink-color, top-edge:"cap-height", bottom-edge:"baseline", hyphenate:false)
    #set par(leading:3.4pt,spacing:0pt,justify:false)
    // Keep capital YA searchable as one name in PDF readers.
    #if-linked(profile,text(kerning:false,display(name-size,upper(person.name),color:accent)))
    #if profile != none {
      h(1fr)
      link(profile,text(font:mono,size:8.3pt,fill:accent,art(person.avatar).credit_text))
    }
    #v(if full {1.45mm} else {1.15mm})
    #text(size:if full {9pt} else {8.8pt},weight:600)[#person.role #h(.65mm)·#h(.65mm) #person.organization]
    #v(if full {1.75mm} else {1.4mm})
    #text(size:if full {9.4pt} else {9pt},row.text)
  ]
  block(width:frame,breakable:false,above:2.5mm,below:0pt,fill:ground,
    inset:(x:3mm,y:inset),stroke:(top:.72pt+accent),
    grid(columns:(side,1fr),column-gutter:3.3mm,align:left+horizon,
      if-linked(profile,face),detail))
}
