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

#let tab(n,title) = profile-line(n,title,violet,light:true)
#let head(t) = subhead(t,color:violet,size:11pt)
#let desc = [#cite-xt("xt-about")[About XuanTie] #h(3mm) #cite-xt("xt-950")[C950 specifications]]

#leaf[
  #bookmark(a)
  #tab("01",[C series   /   CPU IP])
  #big("Anton",114pt,[C950],color:violet)
  #v(2.4mm)
  #display(26pt,[The Architecture of Performance])
  #v(4mm)
  #block(height:38.5mm,width:100%)[
    #point(-16,0,picture("c950-render",width:168mm))
  ]
  #v(1.7mm)
  #vendor-credit("c950-render",violet)
  #v(4mm)
  #grid(columns:(1fr,1fr,1fr),gutter:gutter,
    spec([64-bit],[RISC-V CPU IP]),spec([8-wide],[Instruction decode]),spec([RVA23],[Application profile]))
  #v(3mm)
  #rule(color:violet,weight:.9pt)
  #v(3.5mm)
  #pair([
    #head([The design behind the name])
    In a server, a stream of instructions arrives at the front of a processor. How many of those instructions can the machine make sense of at once?

    #cite-xt("xt-about")[XuanTie], a processor brand of Alibaba’s DAMO Academy, supplies CPU designs, SoC design tools and software. Its flagship #cite-xt("xt-950")[C950] is 64-bit multicore intellectual property (IP) for cloud and AI servers. A chip designer integrates that IP into a larger system.
  ],[
    #head([What does a designer add?])
    Start with a workload that scans a large array. Where will the data live? A system designer has to connect the cores to memory and choose how data will enter and leave the chip. A fast arithmetic unit can sit idle while it waits for the next block.

    The package in the rendering is a way to present the IP. The diagram opposite shows what the supplier describes. We have no test results from a physical C950 device.
  ])
  #v(1fr)
  #profile-foot(violet,ink,desc)
]
#pagebreak(weak:true)
#leaf[
  #set par(leading:5pt)
  #tab("02",[System map   /   CPU IP])
  #big("Anton",35pt,[INSIDE THE C950],color:violet)
  #v(3mm)
  #align(center,picture("c950-architecture",width:128mm))
  #v(1.4mm)
  #vendor-credit("c950-architecture",violet)
  #v(3.2mm)
  #rule(color:violet)
  #v(2.5mm)
  #pair([
    #head([01   /   Inside a core])
    Find the vector and floating-point units in Core \#0. Which operations might a separate matrix unit take on?

    #v(2.8mm)
    #head([02   /   Check an address])
    The MMU translates virtual addresses. PMP checks access to physical regions. Look for both beside the L1 data cache.
  ],[
    #head([03   /   Cross the boundary])
    Each core has separate L1 caches and a private L2. Below the core stack, find L3, the SCU and the shared bus interface.

    #v(2.8mm)
    #head([04   /   Stop and inspect])
    At the top, AIA handles interrupts. Debug and Nexus Trace give developers a way to inspect execution.
  ])
  #v(1fr)
  #profile-foot(violet,ink,[#cite-xt("xt-950")[Explore the original block diagram]])
]
#pagebreak(weak:true)
#leaf[
  #tab("03",[Execution   /   Read the front end])
  #big("Anton",49pt,[EIGHT AT A TIME],color:violet)
  #v(4mm)
  #intro[If eight instructions arrive together, what could keep the last one waiting?]
  #v(5mm)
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
  #v(5mm)
  #pair([
    #head([Look for ready work])
    The C950 can decode up to eight instructions per cycle. Its superscalar engine can send multiple operations to execution units. Out-of-order scheduling lets ready work move ahead while an older instruction waits for data.

    Add two pairs of numbers, then add their sums. Only the first two additions can overlap. A vector instruction can apply one operation to several values, but the final addition still needs both sums.
  ],[
    #head([Try it on paper])
    #code-panel("left  = a + b" + "\n" + "right = c + d" + "\n" + "total = left + right",title:[Three sums   /   Pseudocode])
    #v(3mm)
    Cover the value of #code[b]. You can still compute #code[right]. Uncover it and finish #code[left]. Only now can you complete #code[total]. A scheduler can change the order in which ready work starts. It cannot conjure up the missing value.
  ])
  #v(1fr)
  #block(width:100%,fill:rgb("#e6ddf7"),inset:4mm)[
    #head([A second experiment])
    Replace the two independent pairs with a running total. Each addition consumes the previous answer. Draw a line from every result to the next operation that needs it. The longest chain reveals a limit that adding more decode slots cannot remove.
  ]
  #v(1fr)
  #profile-foot(violet,ink,[#cite-xt("xt-950")[C950 microarchitecture]])
]
#pagebreak(weak:true)
#leaf[
  #set par(leading:5pt,spacing:4pt)
  #tab("04",[C series   /   Comparison])
  #display(31pt,[One Architecture.])
  #v(-.5mm)
  #display(31pt,[Different Design Goals.],color:violet)
  #v(3mm)
  #intro(size: 11.9pt)[How many instructions can a core decode at once? How much data fits in one vector register? Read the two numbers separately.]
  #v(3mm)
  #let columns = (45mm, 49mm, 1fr)
  #grid(columns: columns, label([CPU IP],color:violet), label([Decode width],color:violet), label([Vector register],color:violet))
  #v(1.5mm)
  #for (model, use, width, bits) in (
    ("925","Efficient edge computing",4,128),
    ("930","High performance",6,256),
    ("950","Server computing",8,256)
  ) {
    rule(color:haze)
    v(1.75mm)
    grid(columns:columns,align:horizon,
      [#source("xt-" + model, big("Anton",24pt,"C" + model,color:violet))
       #v(1.2mm)
       #small[#use]],
      [#display(23pt, [#width]) #h(1.4mm)#text(fill:violet,weight:900, stretch:87.5%, size:21pt, tracking:1.8pt, "I"*width)],
      [#display(23pt, [#bits])#h(1mm)#code[bits]])
    v(1.9mm)
  }
  #rule(color:violet,weight:1pt)
  #v(2.6mm)
  #pair([
    #subhead([Read the front end],color:violet)
    Count the marks in each row. Each represents one instruction the decoder could accept in a cycle. A four-wide design and an eight-wide design running the same program may both stall on the same missing cache line.
  ],[
    #subhead([Read the data path],color:violet)
    A 128-bit vector register holds four 32-bit values. A 256-bit register holds eight. The C930 and C950 match on this measure even though their decode widths differ. Neither column predicts elapsed time.
  ])
  #v(3mm)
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
