#import "../layout.typ": *
#let index = item("contents")
#page-body([Front Matter], index.section, fill: rgb("#f6edf8"))[
  #display(58pt, upper(index.title))#h(1fr)#display(34pt, issue.id, color: plum)
  #v(3mm)
  #let feature = item("layout")
  #jump(feature, block(width: 100%, height: 54mm, fill: plum, clip: true)[
    #place(left + top, dx: 58mm, dy: -6mm, rotate(-14deg,
      image("../assets/die.svg", width: 90mm, alt: "Detail of the conceptual floorplan on page " + str(page-of(feature)))))
    #place(left + top, dx: 4mm, dy: 4mm)[
      #label(feature.section, color: gold, size: 10pt)
      #v(2mm)
      #display(48pt, page-number(page-of(feature)), color: white)
      #v(2mm)
      #text(fill: white, size: 10pt, weight: 700)[What can you tell\ from a pattern?]
    ]
  ])
  #v(2.1mm)
  #let split-title(entry) = {
    let words = entry.title.split(" ")
    let split = (layout: 4, blink: 3).at(entry.id, default: none)
    if split == none { return entry.title }
    words.slice(0,split).join(" ") + linebreak() + words.slice(split).join(" ")
  }
  #for entry in issue.articles.filter(a => a.page > 2) {
    line(length: 100%, stroke: .65pt+plum)
    v(1.5mm)
    jump(entry, grid(columns: (14mm, 52mm, 1fr), gutter: 3mm, align: horizon,
      display(23pt, page-number(page-of(entry)), color: plum),
      display(14.6pt, split-title(entry)),
      text(size: 9.3pt, entry.deck)))
    v(2.6mm)
  }
  #line(length: 100%, stroke: .65pt+plum)
  #v(3mm)
  #set text(size: 9.7pt)
  #set par(leading: 6.2pt, spacing: 9.4pt)
  #grid(columns: (1fr,1fr), gutter: 5mm, [
    #display(17pt,upper(index.section))
    #v(1.5mm)
    A square of colored lines can feel like a secret language. Start with a question small enough to answer. Where does this wire go? What changes when I hide a layer?

    Open silicon gives us a way to check our guesses. In these pages you can follow the files, inspect a crossing and test a circuit with a few lines of code. Next time a circuit surprises you, sketch what you expect before you run it.
  ], [
    #display(11pt, issue.title, color: plum)
    #v(1.5mm)
    *Open Silicon Monthly*\
    A free PDF magazine about open silicon and hands-on electronics for students and individual makers.\
    #issue.authors.first().credit.

    *Cover note*\
    The teasers, ECOS team line and “Issue 001” are layout placeholders. This index lists the actual contents of Issue #issue.id. The diagrams inside are teaching illustrations.
  ])
]
