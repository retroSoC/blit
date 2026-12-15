#import "../layout.typ": *
#let page = item("community")
#let revision = sys.inputs.at("revision",default: "manual proof")
#let fonts = json("/fonts/manifest.json").fonts
#let credits(ids) = credit.filter(a => ids.contains(a.id)).map(a => a.credit_text).join(", ")
#page-body(page.section, [Colophon], fill: ink, dark: true)[
  #set text(fill: white)
  #set par(leading: 6.6pt, spacing: 10pt)
  #place(top+right, dx: 3mm, dy: -1mm, image("../assets/blit.svg", width: 38mm, alt: "Blit"))
  #let title = title-parts(page, 2)
  #display(48pt, title.first(), color: white)
  #v(-.8mm)
  #display(48pt, title.last(), color: gold)
  #v(3mm)
  #text(size: 13pt, weight: 700)[What did you expect your circuit to do? What did it actually do? The distance between those answers can make a great story.]
  #v(4mm)
  #grid(columns: (1fr,1fr), gutter: 5mm, [
    #label([01   /   Bring a question], color: cyan, size: 11pt)
    #v(1.3mm)
    Pick a puzzle another maker could try. A counter that waits one clock too long or a board that wakes up with its LED on is plenty. Tell us what first caught your eye.
  ], [
    #label([02   /   Share the evidence], color: cyan, size: 11pt)
    #v(1.3mm)
    Include a small example, tool versions and a diagram. Separate simulated results from bench observations. Credit every borrowed asset and tell us how it can be reused.
  ])
  #v(4mm)
  #block(width: 100%, fill: gold, inset: 4mm, text(fill: ink)[
    #label([CONTRIBUTOR GUIDE], size: 10pt)
    #h(1fr)#display(11pt, link(issue.repository, issue.repository.replace("https://","")), color: ink, weight: 700)
    #v(1.4mm)
    See #code[CONTRIBUTING.md] in the source tree. For a first exercise, change the blink period on page 7 and explain how you verified it.
  ])
  #v(5mm)
  #line(length: 100%, stroke: .8pt+lilac)
  #v(2mm)
  #display(20pt, [PRODUCTION NOTES], color: white)
  #v(3mm)
  #grid(columns: (1fr,1fr), gutter: 5mm, [
    #label([ISSUE #issue.id   /   #issue.status], color: gold)
    #v(1mm)
    #issue.title#if issue.publication_date != none [ · #issue.publication_date]\
    #issue.authors.first().credit. #issue.authors.first().review.

    #text(fill: cyan)[Source]  #revision\
    #text(fill: cyan)[Typeset]  Typst #read("/.typst-version").trim()\
    #text(fill: cyan)[Format]  168 × 252 mm, digital proof

    #v(2mm)
    #label([Type   /   SIL OFL 1.1], color: gold)
    #v(1mm)
    #fonts.map(f => f.family).dedup().join(", "). Original notices and file hashes are in #code[fonts/manifest.json].
  ], [
    #label([Art and data], color: gold)
    #v(1mm)
    #text(fill: cyan)[Blit originals]\
    #credits(("wordmark","circuit","trace","atlas","stages","led") + (if proof { ("map",) } else { () })).

    #text(fill: cyan)[Waveform source]\
    #credit.find(a => a.id == "data").title (simulation).
    #v(1.5mm)
    #if proof [
      #text(fill: gold, weight: 700)[Local proof only.] #credits(("private-robot","private-die","private-board","private-pixels")). User-supplied. Creators and redistribution rights unconfirmed.
    ] else [
      #text(fill: gold, weight: 700)[Concept cover.] #credits(("robot","map","board","pixels")). Original Blit illustrations. The cover lines are sample copy.
    ]
  ])
  #v(4mm)
  #line(length: 100%, stroke: .6pt + lilac)
  #v(1.5mm)
  #text(size: 9pt)[Original Blit prose, captions and artwork use #text(weight: 700,fill: gold,link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0]). Credit the source and identify changes. Templates, scripts and executable examples use *MIT*. Third-party materials retain their own terms. See #code[LICENSING.md] and the issue credits for details.]
]
