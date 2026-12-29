#import "../layout.typ": *
#import "/templates/sections/people.typ": directory, directory-label
#let a = item("people")
#let roster = json("../people.json")
#let guide = a.chapters.last()
#let visit(offset, body) = link((page:page-of(a, offset:offset),x:0pt,y:0pt), body)
#let title-line(t, c:black, s:44pt) = big("Anton",s,t,color:c)

#page-body(a.section,[The editorial desk], fill:ivory, tint:black)[
  #bookmark(a)
  #title-line([TEAM &])
  #v(1.6mm)
  #title-line([CONTRIBUTORS])
  #v(7mm)
  #directory-label([Blit Editorial Team], roster.editors.len(), acid)
  #v(5mm)
  #directory(roster.editors, picture)
  #v(1fr)
  #directory-label([External Contributors], roster.contributors.len(), acid)
  #v(2.5mm)
  #let samples = roster.contributors.filter(p => p.placeholder)
  #if samples.len() == roster.contributors.len() {
    label([Sample contributor profiles for layout review only.],size:9pt,color:plum)
  } else if samples.len() > 0 {
    text(size:9pt,weight:500,fill:ink)[An asterisk marks a fictional layout sample.]
  }
  #v(5mm)
  #let entries = roster.contributors.map(p => {
    if p.placeholder and samples.len() < roster.contributors.len() {p.name += "*"}
    p
  })
  #directory(entries, picture, columns:5)
  #v(1fr)
  #rule(color:ink,weight:.65pt)
  #v(2.1mm)
  #text(size:8.6pt,fill:ink)[
    #let portrait = roster.editors.find(person => person.avatar_type == "github")
    #if portrait != none [
      Editor portrait · #link(portrait.github, strong[GitHub / #find-art(portrait.avatar).credit_text])
    ]
    #h(1fr)#visit(guide.offset, text(fill:plum,weight:700,size:9.5pt)[Write for Blit  /  #page-number(page-of(a,offset:guide.offset)) →])
  ]
]

#pagebreak(weak:true)
#let grape = rgb("#362368")
#let advice(n, title, body) = grid(
  columns:(37mm,1fr), column-gutter:5mm,
  [
    #big("Anton",25pt,n,color:acid)
    #v(2.4mm)
    #display(15.5pt,upper(title),color:white)
  ],
  [#set par(leading:4.9pt)
    #text(size:10.15pt,fill:white,body)
  ])
#let divider = line(length:100%,stroke:.6pt + rgb("#8674b4"))
#page-body([Get Involved],[Contributing to Blit], dark:true,fill:grape,tint:acid)[
  #bookmark((section:a.section,title:guide.title.split(" / ").last()))
  #set text(fill:white)
  #set par(leading:4.55pt,spacing:3pt)
  #title-line([WRITE], c:white, s:46pt)#h(3.7mm)#title-line([FOR BLIT], c:acid, s:46pt)
  #v(4mm)
  #text(size:13pt, weight:600)[Your next experiment could become \
    someone’s first chip project.]
  #v(1fr)
  #divider
  #v(3mm)
  #advice("01", [What can you share?])[
    Start with a question you had at the bench. Why did an FPGA miss a pulse? How did you get a RISC-V board to boot? We welcome chip designs, embedded projects, robots, EDA tutorials and classroom experiments. Pick a moment that changed your understanding. Walk us through your first guess, the clue you nearly missed and the test that settled it.
  ]
  #v(1fr)
  #divider
  #v(3mm)
  #advice("02", [Show your work])[
    Give us the smallest example that shows what happened. Include your board revision, tool versions, commands and expected output. Show what you actually saw. For a timing problem, a short trace with the failing edge marked can tell the story. Say what you measured on hardware, what you simulated and what is still an idea. Credit every image and explain how we may use it.
  ]
  #v(1fr)
  #divider
  #v(3mm)
  #advice("03", [Open a pull request])[
    Read the contribution guide. Fork the Blit repository, make a branch and send your English draft in a pull request. Tell us who it is for and what they can build. Link to source files and images you have permission to share. Keep photographs and private details out of Git. Respond to review comments with a revision or a new test.
  ]
  #v(1fr)
  #divider
  #v(3mm)
  #display(13pt,[YOUR CONTRIBUTOR PROFILE],color:acid)
  #v(2mm)
  #text(size:9.8pt)[
    In your PR, tell us which name, role and organization to print. Confirm whether we may save your GitHub avatar at the time of submission and include it in the PDF. We keep the agreed portrait with the issue so your credit stays the same when your GitHub profile changes.
  ]
  #v(1fr)
  #block(fill:acid,width:100%,inset:(x:4mm,y:3.5mm))[
    #set text(fill:black)
    #display(15pt,[START CONTRIBUTING],color:black)#h(1fr)#link(issue.repository, text(font:mono,size:9pt,weight:700)[github.com/retroSoC/blit])
    #v(1.9mm)
    #text(size:9.5pt,weight:700)[#link(issue.editorial.contribute)[Contribution guide]#h(4mm)/#h(4mm)#link(issue.editorial.corrections)[Corrections and questions]]
  ]
]
