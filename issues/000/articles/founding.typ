#import "../layout.typ": *
#let a = item("founding")
#import "/templates/journal.typ": journal
#let page-body=journal.with("letter")
#page-body(a.section,[A letter from the editors],dark:true,fill:black,tint:acid)[
  #bookmark(a)
  #big("Anton",70pt,[WHY BLIT?],color:acid)
  #v(4mm)
  #text(fill:white,size:15pt,weight:700)[An open silicon magazine for people who want to build.]
  #v(4mm)
  #block(width:136mm,height:101mm,clip:true)[
    #place(top+left,dx:3mm,dy:1mm,rotate(-8deg,picture("ecos-board",width:108mm)))
    #place(bottom+right,block(width:59mm,stroke:1pt+white,picture("ecos-pixel-art",width:59mm)))
  ]
  #text(fill:white,size:8.5pt)[From a board to a greeting in pixels. #ecos("board")[Board © ECOS]   /   #ecos("pixel-art")[Pixel artwork © ECOS].]
  #v(5mm)
  #set text(fill:white)
  #pair([
    #label([Dear reader,],color:acid,size:12pt)
    #v(2mm)
    Look at the board above. Pick a push button. What happens between your finger moving that switch and a pixel changing on a screen?

    A photograph gets you as far as the switch. For the next few millimeters you might need a schematic. Soon you will want a register description, a few lines of code and a way to check what happened on a particular clock edge.
  ],[
    We started this issue with a question about publishing. How much of that journey can we put in a magazine that you can take apart?

    When we call a story open, we want you to have a way back to the evidence. That could mean the source of a figure, the command behind a result or the name of a test we still need. You should be able to tell which one you are looking at.
  ])
]
#pagebreak(weak:true)
#page-body(a.section,[The first experiment],tint:black)[
  #big("Kalam",29pt,[A small change you can see],weight:700,color:plum)
  #v(5mm)
  #grid(columns:(94mm,36mm),gutter:6mm,[
    #set text(size:10.3pt)
    #set par(leading:4.5pt,spacing:7pt)
    #text(weight:650,size:12.3pt)[The name Blit comes from graphics. Copy a patch of bits to a screen and something visible happens. We like experiments that give you that kind of feedback.]
    #v(4mm)
          Try finding one of the repeated rectangles with a fingertip. Now cover its label. How much can you still say about it? This is the first habit we hope you take away. Learn to separate an observation from the explanation somebody has attached to it.

      ECOS supplied the layout, board and robot imagery. The retroSoC project opens another door by publishing designs, software and technical manuals. In these pages we move between a picture you can inspect and a family of designs you can study. A link between any particular die and a product needs its own record.

      If you have never written hardware, turn to the blinking light. Change one number. Watch the spacing between transitions change. Then see what happens when we deliberately get the comparison wrong.


          Someone with a little more time can follow the counter through a chip design flow. What survives synthesis? How far does the clock have to travel? Which parts of a drawing came from your program, and which arrived with the technology library?

      We also want to hear from people who find a different answer. A short note with the exact inputs, one unexpected observation and a reproducible test can teach as much as a polished project.

      In future issues we plan to follow individual designs from front end to back end, revisit embedded boards as software changes and ask what a robot needs from its controller. We welcome corrections to the pages you are reading now.
    #v(4mm)
      ],[
    #rule(color:plum,weight:2pt)
    #v(4mm)
    #label([From the editors],color:plum)
    #v(8mm)
    #big("Kalam",20pt,[What changes between the switch and the screen?],weight:700,color:plum)
    #v(14mm)
    #rule(color:ink)
    #v(3mm)
    #label([At the bench],color:ink)
    #v(3mm)
    Start with the cover. Follow one result. Then change one thing and send us what you find.
    #v(12mm)
    #text(weight:700,editorial)
    #v(1mm)
    #small[Issue #issue.id   /   Inaugural special]
  ])
  #v(1fr)
  #v(1fr)
  #grid(columns:(1fr,1fr,1fr),gutter:3mm,
    ..(("layout","Read a die"),("tools","Route a block"),("community","Draw a face")).map(((k,t))=>
      jump(item(k),block(width:100%)[
        #rule(color:black,weight:1pt)
        #v(1.3mm)
        #display(18pt,page-number(item(k).page),color:plum)
        #h(1mm)#label(t,color:black)
      ])))
  #v(4mm)
  #block(fill:acid,width:100%,inset:4mm)[
    #label([Send us the experiment],color:black,size:12pt)
    #v(1.8mm)
    #link(issue.editorial.contribute,strong[Contribution guide])   /   #link(issue.editorial.corrections,strong[Corrections and questions])
    #v(1mm)
    #small[Name the article and page, tell us what you tried and include only material you may share. Credits and review scope appear on page #page-ref("credits").]
  ]
]
