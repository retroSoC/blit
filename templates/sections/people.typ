// SPDX-License-Identifier: MIT
#import "../components.typ": *

// Identity data and picture lookup come from the issue, never from a live profile.
#let if-linked(url, body) = if url == none { body } else { link(url, body) }
#let directory-avatar(person, picture, size) = {
  let empty = person.avatar_type == "skeleton"
  let letters = person.avatar_type == "initials"
  block(width:size, height:size, radius:size * 0.135, clip:true,
        above:0pt, below:0pt, breakable:false, fill:if letters {rgb(person.avatar_color)} else if empty {rgb("#e4e4e7")} else {none})[
    #if letters {
      align(center+horizon,display(size*.52,person.initials,color:rgb("#FAF9F4")))
    } else if empty {
      let tone = rgb("#babac4")
      place(top + center, dy:size * 0.18, circle(radius:size * 0.17, fill:tone))
      place(top + center, dy:size * 0.585, ellipse(width:size * 0.74, height:size * 0.64, fill:tone))
    } else {
      place(top + left, picture(person.avatar, width:size, height:size, fit:"contain"))
    }
  ]
}
#let person-entry(person, picture) = {
  let staff = person.group == "editor"
  let size = if staff {30mm} else {19.5mm}
  let face = directory-avatar(person, picture, size)
  let name = text(font:sans, weight:700, size:if staff {13pt} else {10.5pt},
      fill:black, top-edge:"cap-height", bottom-edge:"baseline", person.name)
  let detail(body, tone:ink) = text(font:sans, fill:tone,
      size:if staff {9pt} else {8.3pt}, top-edge:"cap-height", bottom-edge:"baseline", body)
  block(width:100%, breakable:false, above:0pt, below:0pt)[
    #set align(center)
    #set par(leading:3pt, spacing:0pt)
    #if-linked(person.github, face)
    #v(if staff {3mm} else {2.2mm})
    #if-linked(person.github, name)
    #v(if staff {2.3mm} else {1.9mm})
    #detail(person.role)
    #v(if staff {1.6mm} else {1.35mm})
    #if staff {
      let parts = person.organization.split(" Technology, ")
      if parts.len() == 2 {
        detail(parts.at(0), tone:plum)
        linebreak()
        detail("Technology, " + parts.at(1), tone:plum)
      } else {
        detail(person.organization, tone:plum)
      }
    } else {
      detail(person.organization, tone:plum)
    }
    #if "credit" in person {
      v(1.4mm)
      if-linked(person.github,detail([GitHub · #person.credit],tone:plum))
    }
  ]
}

#let directory(entries, picture, columns: 3) = grid(
  columns:(1fr,) * columns, column-gutter: if columns == 3 {4mm} else {2.5mm},
  row-gutter:7.5mm, align:center + top,
  ..entries.map(person => person-entry(person, picture)))

#let directory-label(title, n, lime) = grid(
  columns:(auto,1fr,auto),column-gutter:3mm,align:horizon,
  display(16pt,upper(title),color:black),
  rect(width:100%,height:2.2mm,stroke:none,fill:lime),
  text(font:mono,weight:700,fill:black,size:11pt,top-edge:"cap-height",bottom-edge:"baseline",page-number(n)))
