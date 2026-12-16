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
