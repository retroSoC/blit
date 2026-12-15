// SPDX-License-Identifier: MIT
#let publication(lang, body) = {
  set page(width: 168mm, height: 252mm, margin: 0mm)
  set text(font: ("Barlow", "Noto Sans SC"), size: 9.5pt, lang: lang, fill: rgb("#241c32"))
  set par(leading: 6pt, spacing: 6pt, justify: false)
  body
}
#let ink = rgb("#241c32")
#let plum = rgb("#4d3688")
#let lilac = rgb("#e0c9e7")
#let gold = rgb("#ffe367")
#let ivory = rgb("#fffaf0")
#let cyan = rgb("#48e0d0")
#let sea = rgb("#006461")
#let mono = "IBM Plex Mono"
#let display(size, body, color: ink, weight: 900) = text(font: "Barlow", stretch: 87.5%, weight: weight,
  size: size, fill: color, top-edge: "cap-height", bottom-edge: "baseline", body)
#let label(body, color: plum, size: 9pt) = display(size, upper(body), weight: 700, color: color)
#let code(body) = text(font: mono, size: 8.6pt, ligatures: false, body)
#let folio(issue-id, section, name, dark: false) = context {
  let page = counter(page).get().first()
  let even = calc.even(page)
  let color = if dark { white } else { ink }
  let accent = if dark { gold } else { plum }
  let mark = rect(fill: accent, width: 3.8mm, height: 3.8mm)
  place(top + left, dx: 16mm, dy: 7mm, block(width: 136mm)[
    #box(mark)#h(1.8mm)#label(section, size: 10pt, color: accent)
    #h(1mm)#text(size: 9pt, fill: color)[#"/"  #name]
    #h(1fr)#label([BLIT   /   #issue-id], color: accent)
  ])
  place(top + left, dx: 16mm, dy: 239mm, block(width: 136mm, text(fill: color)[
    #line(length: 100%, stroke: .75pt + color)
    #v(1mm)
    #let number = display(11pt, if page < 10 { "0" + str(page) } else { str(page) }, color: accent)
    #let foot = display(8.4pt, "Blit   /   OPEN SILICON MONTHLY", weight: 700, color: color)
    #if even {number; h(1fr); foot} else {foot; h(1fr); number}
  ]))
}
#let sheet(issue-id, section, name, body, fill: white, dark: false) = {
  set page(margin: (x: 16mm, top: 18mm, bottom: 18mm), fill: fill,
           background: folio(issue-id, section, name, dark: dark))
  body
}
