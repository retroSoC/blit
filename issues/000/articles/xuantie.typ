#import "../layout.typ": *
#let a = item("xuantie")
#let violet = rgb("#6126b9")
#let paper = rgb("#f6f5fa")
#let haze = rgb("#cfc0ec")
#let leaf = page-body.with([Processor profile], [#strong(a.section)   /   #a.title], fill: paper, tint: violet)
#let cite-xt(id, body) = source(id, text(fill: violet, weight: 700, body))
#let spec(value, label-text) = [
  #display(25pt, value, color: violet)
  #v(1.4mm)
  #code[#label-text]
]

#leaf[
  #bookmark(a)
  #big("Anton", 134pt, [C950], color: violet)
  #v(2mm)
  #display(26pt, [The Architecture of Performance])
  #v(4mm)
  #block(width:100%,fill:violet,inset:5mm)[
    #label([Instruction decode   /   One cycle],color:white,size:11pt)
    #v(4mm)
    #grid(columns:(1fr,)*8,gutter:1.5mm,..range(8).map(n=>
      block(width:100%,inset:(y:4mm),fill:paper,align(center,display(21pt,page-number(n+1),color:violet)))))
    #v(3.5mm)
    #text(fill:white,size:11pt)[Up to eight instructions can enter decode. The program decides how much work can proceed in parallel.]
  ]
  #v(1.5mm)
  #small[Blit illustration from the #cite-xt("xt-950")[C950 description]. Each position denotes decode capacity. It does not represent an execution unit.]
  #v(4mm)
  #grid(columns: (1fr,1fr,1fr), gutter: gutter,
    spec([64-bit],[RISC-V CPU IP]), spec([8-wide],[Instruction decode]), spec([RVA23],[Application profile]))
  #v(3mm)
  #rule(color: violet, weight: .9pt)
  #v(2mm)
  #pair([
    In a server, a stream of instructions arrives at the front of a processor. How many of those instructions can the machine make sense of at once?

    #cite-xt("xt-about")[XuanTie], a processor brand of Alibaba’s DAMO Academy, supplies CPU designs, SoC design tools and software. Its flagship #cite-xt("xt-950")[C950] is 64-bit multicore intellectual property (IP) for cloud and AI servers. A chip designer integrates that IP into a larger system.
  ],[
    The C950 can decode up to eight instructions per cycle. Its superscalar engine can send multiple operations to execution units. Out-of-order scheduling lets ready work move ahead while an older instruction waits for data.

    Add two pairs of numbers, then add their sums. Only the first two additions can overlap. A vector instruction can apply one operation to several values, but the final addition still needs both sums.
  ])
  #v(1fr)
  #profile-foot(violet, ink, [#cite-xt("xt-about")[About XuanTie] #h(3mm) #cite-xt("xt-950")[C950 specifications]])
]
#pagebreak(weak:true)
#leaf[
  #display(35pt,[One Architecture.])
  #v(-.5mm)
  #display(35pt,[Different Design Goals.],color:violet)
  #v(4mm)
  #intro(size: 12.5pt)[How many instructions can a core decode at once? How much data fits in one vector register? Read the two numbers separately.]
  #v(5mm)
  #let columns = (45mm, 49mm, 1fr)
  #grid(columns: columns, label([CPU IP],color:violet), label([Decode width],color:violet), label([Vector register],color:violet))
  #v(1.5mm)
  #for (model, use, width, bits) in (
    ("925","Efficient edge computing",4,128),
    ("930","High performance",6,256),
    ("950","Server computing",8,256)
  ) {
    rule(color:haze)
    v(2.3mm)
    grid(columns:columns,align:horizon,
      [#source("xt-" + model, big("Anton",24pt,"C" + model,color:violet))
       #v(1.2mm)
       #small[#use]],
      [#display(23pt, [#width]) #h(1.4mm)#text(fill:violet,weight:900, stretch:87.5%, size:21pt, tracking:1.8pt, "I"*width)],
      [#display(23pt, [#bits])#h(1mm)#code[bits]])
    v(2.8mm)
  }
  #rule(color:violet,weight:1pt)
  #v(3mm)
  #pair([
    #subhead([Read the front end],color:violet)
    Count the marks in each row. Each represents one instruction the decoder could accept in a cycle. A four-wide design and an eight-wide design running the same program may both stall on the same missing cache line.
  ],[
    #subhead([Read the data path],color:violet)
    A 128-bit vector register holds four 32-bit values. A 256-bit register holds eight. The C930 and C950 match on this measure even though their decode widths differ. Neither column predicts elapsed time.
  ])
  #v(4mm)
  #grid(columns:(39mm,1fr),gutter:4mm,[
    #picture("th1520",width:39mm,height:32mm,fit:"cover")
    #v(1mm)
    #photo-credit("th1520")
  ],[
    #subhead([From IP to silicon],color:violet)
    The #cite-xt("xt-soc")[TH1520] shown here contains four C910-based CPU cores. It illustrates what a manufacturer can build around a processor design.

    To read RTL, try #cite-xt("xt-c910")[OpenC910] or #cite-xt("xt-e906")[OpenE906]. Those public implementations are separate from the three commercial IP products above. For a new design, check compiler, SDK and simulator support for the exact core you select.
  ])
  #v(1fr)
  #profile-foot(violet, ink, [#cite-xt("xt-site")[Developer resources   /   xrvm.com]],site:"xt-site",qr:"xuantie-qr")
]
