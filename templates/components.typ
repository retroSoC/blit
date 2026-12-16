// SPDX-License-Identifier: MIT
#import "theme.typ": *
#let cap(marker, body) = grid(columns: (5mm, 1fr), gutter: 1.2mm, align: horizon,
  circle(radius: 2.5mm, fill: plum, inset: 0pt, display(9pt, marker, color: white)),
  text(size: caption-size, body))
#let step(n, body) = {
  grid(columns: (8mm, 1fr), gutter: 1.6mm, align: horizon,
    rect(width: 8mm, height: 7mm, fill: plum, inset: 0pt,
      align(center + horizon, display(14pt, str(n), color: gold))),
    display(14pt, upper(body)))
  v(1.4mm)
}

// Callers choose the editorial break, size and optical gap for each page.
#let headline(parts, size, gap: -1mm, dark: false) = {
  display(size, parts.first(), color: if dark { white } else { ink })
  v(gap)
  display(size, parts.last(), color: if dark { gold } else { plum })
}

#let sidebar(title, body, fill: lilac, inset: 3mm, gap: 1mm) = block(
  width: 100%, fill: fill, inset: inset, breakable: false, {
    label(title)
    if gap == auto { parbreak() } else { v(gap) }
    body
  })

#let code-panel(source, title: none) = block(
  fill: ink, width: 100%, breakable: false,
  inset: if title == none { 3mm } else { (x: 3.2mm, y: 3.6mm) }, {
    if title != none {
      label(title, color: gold)
      v(1.3mm)
    }
    set par(leading: 5.75pt, spacing: 0pt)
    set text(font: mono, size: code-size, ligatures: false, fill: white)
    for row in source.split("\n") { box(row); linebreak() }
  })

// Six baseline columns. A two-column story uses two groups of three.
#let span(n) = n * ((frame + gutter) / 6) - gutter
#let pair(left, right, widths: (1fr, 1fr)) = grid(columns: widths, gutter: gutter, left, right)
#let big(face, size, title, color: ink, weight: 400) = text(
  font: face, size: size, fill: color, weight: weight,
  top-edge: "cap-height", bottom-edge: "baseline", title)
#let intro(body, size: 13pt) = text(size: size, weight: 700, body)
#let subhead(title, color: plum, size: 12pt) = {
  label(title, size: size, color: color)
  v(1.35mm)
}
#let rule(color: ink, weight: .75pt) = line(length: 100%, stroke: weight + color)
#let small(body) = text(size: caption-size, body)
#let caption(id, body, color: plum) = {
  v(1.2mm)
  text(size: caption-size)[#label(id, color: color, size: caption-size) #h(1mm)#body]
}
#let point(x, y, body) = place(top + left, dx: x*1mm, dy: y*1mm, body)
#let dot-number(n, color: plum) = circle(radius: 3mm, fill: color, inset: 0pt,
  align(center + horizon, display(10pt, str(n), color: white)))
#let strip(title, note, fill: ink, color: white) = block(width: 100%, inset: (x: 3mm,y: 2mm), fill: fill)[
  #label(title, color: color, size: 10pt)#h(1fr)#text(size: 9pt, fill: color, note)
]
#let panel(title, body, fill: lilac, accent: ink) = block(width: 100%, fill: fill, inset: 3.5mm, breakable: false)[
  #subhead(title, color: accent, size: 11pt)
  #body
]

#let title-parts(entry, n) = {
  let words = upper(entry.title).split(" ")
  (words.slice(0, n).join(" "), words.slice(n).join(" "))
}
