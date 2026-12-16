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
