// SPDX-License-Identifier: MIT
#let ink = rgb("#241c32")
#let plum = rgb("#4d3688")
#let lilac = rgb("#e0c9e7")
#let gold = rgb("#ffe367")
#let ivory = rgb("#fffaf0")
#let cyan = rgb("#48e0d0")
#let sea = rgb("#006461")
#let sans = "Barlow"
#let mono = "IBM Plex Mono"
#let trim = (width: 168mm, height: 252mm)
#let side = 16mm
#let frame = trim.width - 2 * side
#let gutter = 4mm
#let body-size = 9.5pt
#let caption-size = 8.3pt
#let code-size = 8.6pt

#let publication(lang, body) = {
  set page(..trim, margin: 0mm)
  set text(font: sans, size: body-size, lang: lang, fill: ink)
  set par(leading: 6pt, spacing: 6pt, justify: false)
  body
}
#let display(size, body, color: ink, weight: 900) = text(font: sans, stretch: 87.5%, weight: weight,
  size: size, fill: color, top-edge: "cap-height", bottom-edge: "baseline", body)
#let label(body, color: plum, size: 9pt) = display(size, upper(body), weight: 700, color: color)
#let code(body) = text(font: mono, size: code-size, ligatures: false, body)

// Pad single digits only, including in the contents.
#let page-number(n) = if n < 10 { "0" + str(n) } else { str(n) }
#let folio(issue-id, section, name, dark: false, tint: none) = context {
  let page = counter(page).get().first()
  let even = calc.even(page - counter("standalone-plate").get().first())
  let color = if dark { white } else { ink }
  let accent = if tint != none { tint } else if dark { gold } else { plum }
  let mark = rect(fill: accent, width: 3.2mm, height: 3.2mm)
  place(left + top, polygon(fill: accent, (0pt,0pt),(12mm,0pt),(0pt,12mm)))
  place(top + left, dx: side, dy: 7mm, block(width: frame)[
    #box(mark)#h(1.8mm)#label(section, size: 10pt, color: accent)
    #h(1mm)#text(size: 9pt, fill: color)[#"/"  #name]
    #h(1fr)#label([BLIT   /   #issue-id], color: accent)
  ])
  place(top + left, dx: side, dy: trim.height - 13mm, block(width: frame, text(fill: color)[
    #line(length: 100%, stroke: .75pt + color)
    #v(1mm)
    #let number = display(11pt, page-number(page), color: accent)
    #let foot = display(8.4pt, "Blit   /   OPEN SILICON MONTHLY", weight: 700, color: color)
    #if even {number; h(1fr); foot} else {foot; h(1fr); number}
  ]))
}
#let sheet(issue-id, section, name, body, fill: white, dark: false, tint: none) = {
  set page(margin: (x: side, top: 18mm, bottom: 18mm), fill: fill,
           background: folio(issue-id, section, name, dark: dark, tint: tint))
  body
}
