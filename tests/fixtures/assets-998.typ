#import "/templates/theme.typ": *
#let issue = json("../issue.json")
#let assets = json("../credits.json").assets
#set document(title: issue.title)
#show: publication.with("en")
#sheet("998", "Asset trial", "Synthetic fixtures only", fill: rgb("#f8f6ff"))[
  #display(33pt, [Release calibration])
  #v(2.5mm)
  #text(size: 11pt)[Two generated test patterns for #link(issue.repository)[Blit]. No measurements.]
  #v(4mm)
  #for a in assets {
    image("/" + a.path, alt: a.title, width: 100%, height: 72mm, fit: "contain")
    v(1.5mm)
    display(12pt, a.title, color: plum)
    h(1fr)
    text(size: 9pt, weight: 700)[#link(a.source_url, a.credit_text) / #link(a.license_url, a.license)]
    v(1.2mm)
    code(a.release_tag + "   /   SHA-256 " + a.sha256.slice(0, 16))
    v(5mm)
  }
  #v(1fr)
  #text(size: 9pt)[Test issue 998   /   Typst #read("/.typst-version").trim()   /   #json("/fonts/manifest.json").fonts.len() fixed fonts   /   Local verification only.]
]
