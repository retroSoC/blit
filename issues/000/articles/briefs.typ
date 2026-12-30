#import "../layout.typ": *
#import "../picks.typ": get-board, board-page, see, cut
#let a = item("briefs")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "/templates/reading.typ": reading-page
#let carbon = rgb("#19191e")
#let pop = rgb("#b7222b")
#let mist = rgb("#f6f4ef")
#let ash = rgb("#49474d")
#let record(key) = issue.sources.find(s=>s.id=="brief-"+key)
#let stamp(key) = {
  let t=record(key).date.split("-").map(int)
  upper(datetime(year:t.at(0),month:t.at(1),day:t.at(2)).display("[day] [month repr:short] [year]"))
}
#let go(k,body,tone:pop) = source("brief-"+k,text(fill:tone,weight:700,body))
#let face(body,size:34pt) = big("Anton",size,body,color:carbon)
#let flag(t) = subhead(t,size:12.5pt,color:pop)
#let art(k,w) = picture("brief-"+k,width:w)
#let credit(t) = text(size:8.4pt,fill:ash,t)
#let when(k,topic) = {
  block(width:136mm,above:0pt,below:0pt)[
    #grid(columns:(54mm,1fr),gutter:5mm,
      block(fill:pop,inset:(x:2.5mm,y:1.4mm),width:100%,label(stamp(k),color:white,size:10pt)),
      block(width:100%,stroke:(top:.8pt+pop),inset:(top:1.4mm),label(topic,color:carbon,size:10pt)))
  ]
}
#let dispatch(k,topic,title,figure,cap,story) = {
  when(k,topic)
  v(2.5mm)
  let visual=[
    #align(left,art(figure,52.5mm))
    #v(1.3mm)
    #align(left,credit(cap))
  ]
  let copy=[
    #display(15.35pt,upper(title),color:carbon)
    #v(1.65mm)
    #set par(leading:4.85pt,spacing:6.4pt)
    #story
  ]
  grid(columns:(54mm,1fr),gutter:5mm,visual,copy)
}
#let news-page=reading-page.with(a.section,a.title,fg:carbon,accent:pop)
#let replay(id,t,words)=go(id,box[#words #text(size:8.9pt,t)])
#news-page[
  #bookmark(a)
  #set text(fill:carbon)
  #grid(columns:(100mm,33mm),gutter:3mm,picture("brief-usp",width:100mm),art("bench",33mm))
  #v(1.75mm)
  #credit[MakerUSP, São Paulo   /   #byline("brief-usp")#h(1fr)Process sketch   /   Blit]
  #v(4mm)
  #when("video",[Workshop replay#h(1fr)Blit Editorial Team])
  #v(4mm)
  #face([A PUPPY THAT RUNS ZEPHYR],size:35pt)
  #v(4mm)
    #intro([A traffic light changes. A tiny barrier moves. Somewhere between those two events, a program made a decision.],size:12.3pt)
  #v(7mm)
  #set text(size:10.95pt)
  #set par(leading:6pt,spacing:12.8pt)
  #pair([
    #flag[At the crossing]
    If the light changes but the arm stays put, where would you look first? Start with two clues you can see. Does the signal change on cue? Does the arm move at the same point in every cycle?

    At a November workshop in São Paulo, visitors tried a miniature crossing controlled by Poodle Toy. The team at the University of São Paulo built the board around its own Puppy V2 RISC-V microcontroller. The #go("usp")[university’s report] describes seven experimental units. The photo shows that session. Look for the red lights beside the jumper wires and trace the cable to the gate.
  ],[
    #flag[At the keyboard]
    In a separate RISC-V International #go("video")[workshop recording] from RISC-V Summit Europe, Marcelo Zuffo and Laisa Costa De Biase show how to run Zephyr on Puppy. Follow the #replay("flow","08:05",[workflow]), look for #replay("hello","10:01",[Hello World]) on the console, then move on to #replay("lab","52:10",[sensors and actuators]).

    Try a small debugging exercise as you watch. Mark the point where the program reads an input, then the point where it asks an output to change. What could a console message at each point tell you about a stalled gate?
  ])
]
#pagebreak(weak:true)
#news-page[
  #set text(size:10.5pt,fill:carbon)
  #dispatch("isolde",[Project report],[Europe opens its IP toolbox],"ip",[Approximate totals · Blit],[
    What can you plug into a processor? At the close of #go("isolde")[ISOLDE], the European RISC-V consortium reported about 100 reusable IP blocks on a shared platform. Roughly 70 carried a release label.

    ISOLDE also used CV-X-IF 1.0 to connect processors to 35 validated blocks. Those counts answer different questions. Before adopting a block, check its release status, the interface it expects and the tests that come with it.
  ])
  #v(1fr)
  #dispatch("tape",[Submissions closed],[135 designs, one shuttle],"tiles",[Design count · Blit],[
    #go("tape")[Tiny Tapeout] closed submissions for TTGF26g with 135 designs. A shuttle lets many small projects share a trip to the foundry. The closing date tells you when the design list stopped growing. A design can still be months away from a bench test when that window closes.

    Open the #go("map")[project map]. Find a design you could test with a switch and an LED. What would you expect the output to do after reset?
  ])
  #v(1fr)
  #dispatch("model",[Public review deadline],[From draft to decision],"review",[Review milestones · Blit],[
    Is a frozen specification final? Consider what happens next. RISC-V International set November 25 as the deadline for #go("model")[public comments] on version 0.9.3 of its Security Model.

    The group froze that draft so reviewers could point to the same words. After reviewing comments, a committee can recommend ratification. Approval takes a separate decision. When citing a requirement, record both the version and its status.
  ])
  #v(5mm)
]
#pagebreak(weak:true)
#news-page[
  #set text(fill:carbon)
  #let k1=get-board("bpi")
  #let k3=get-board("k3")
  #let follow(b,body) = see(b,text(size:9pt,fill:pop,weight:700)[#body  /  #board-page(b)])
  #let plate(id,b,chip,profile,body) = [
    #block(width:100%,height:45mm,fill:white,align(horizon+center,body))
    #v(2mm)
    #display(14pt,[#chip  /  #profile],color:carbon)
    #h(1fr)#follow(b,b.name)
    #v(1.9mm)
    #photo-credit(id,color:ash)
  ]

    #pair(
    plate("pick-bpi",k1,"K1","RVA22",detail-window("pick-bpi",(.50,.16),57.4mm,41.8mm,132mm)),
    plate("pick-com",k3,"K3","RVA23",cut("com",48mm)))
  #v(5mm)
  #when("yocto",[Yocto Project   /   RISC-V profiles])
  #v(2.6mm)
  #face([ONE LINE, A DIFFERENT RISC-V TARGET],size:26.5pt)
  #v(4mm)
    #intro([Both boards run 64-bit RISC-V code. So why would you build a Linux software package twice?],size:13pt)
  #v(4mm)
  #set par(leading:4.8pt,spacing:4.45pt)
  #pair([
    #flag[01   /   The compiler]
    A compiler has to decide which instructions it may put in a program. Aim at a very broad target and it may leave useful instructions on the table. Assume an extension the board lacks and the program could stop at an illegal instruction.

    A RISC-V profile names a set of requirements that software can count on across compatible processors. In its #go("yocto")[December update], the Yocto Project reports that OpenEmbedded-Core now has configurations for RVA20, RVA22 and RVA23.
  ],[
    #flag[02   /   The board]
    The project pairs SpacemiT’s K1 with RVA22 and K3 with RVA23. Board support packages (BSPs) describe the two machines. A tuning choice tells the build system which instructions it can use for packages. The K1 and K3 tunings account for X60 and X100 cores, respectively.

    Compare two builds of one small program. Keep the source and compiler fixed. Save the compiler flags and compare the disassembly of a hot loop. Can you find a difference that you could test on the matching board?
  ])
  #v(1fr)
  #block(width:frame,fill:rgb("#fee6df"),inset:(x:3mm,y:2.7mm))[
    #text(font:mono,size:11pt,weight:700,"DEFAULTTUNE = \"rva23u64\"")#h(1fr)#text(size:9pt)[#go("yocto")[Yocto   /   local.conf]]
    #v(1.8mm)
    #text(size:9.3pt)[The Yocto example uses a workspace with RVA23 support. Set the tune in local.conf and keep the board’s own machine definition, firmware and kernel.]
  ]
  #art("tune",136mm)
  #v(1.6mm)
  #credit[Board details · Build sequence by Blit.]
]
#pagebreak(weak:true)
#news-page[
  #set text(fill:carbon)

  #dispatch("qemu",[Emulation],[A RISC-V board inside your PC],"virtual",[Blit   /   Two levels of support.],[
    #go("qemu")[QEMU 11.2.0] adds a machine model for the Milk-V Duo. It also adds models of the K230 DDR controller and its physical interface (PHY). Those are two parts of a memory subsystem.

    Our board guide features the Duo S. Before choosing an image, list the machines in your QEMU build. Check the model name and devices against the board the image expects.
  ])
  #v(1fr)
  #dispatch("kicad",[PCB design],[Check the Gerbers again],"arc",[Blit   /   Geometry check.],[
    A curve can look convincing on screen and still let you down at fabrication time. #go("kicad")[KiCad 10.0.9] addresses an edge case in which an arc with an infinite diameter could disrupt the editor or corrupt manufacturing output.

    Plot the Gerbers for a board you know. Open the files in a separate viewer. Follow one curved track between two pads and check its ends against the board design.
  ])
  #v(1fr)
  #dispatch("vlt",[Simulation],[Did both branches run?],"branch",[Blit   /   Teaching example.],[
    Take this line in a clocked counter.
    #v(1mm)
    #code("if (en) q <= q + 1; else q <= q;")
    #v(1mm)
    Hold enable high and you visit the decision every cycle without once testing the hold path.

    #go("vlt")[Verilator 5.054] separates #code("--coverage-branch") from #code("--coverage-line"). Check your flags, then drive enable both ways. Do you see both outcomes in the report? Check the count on each edge, too.
  ])
  #v(3mm)
  #credit[Reporting cutoff · #issue.editorial.news_as_of]
]
