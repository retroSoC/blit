#import "../layout.typ": *
#let a = item("spacemit")
#let lime = rgb("#b5e600")
#let blackboard = rgb("#080b09")
#let silver = rgb("#c8d2c9")
#let leaf = page-body.with([Company profile], [#strong(a.section)   /   #a.title], fill: blackboard, dark: true, tint: lime)
#let number(n, name) = {
  display(26pt, n, color: lime)
  h(1.6mm)
  label(name, size: 10pt, color: white)
}
#let ribbon(model, top, bottom, size) = {
  grid(columns: (auto,1fr), gutter: 4mm, align: horizon,
    big("Anton", size, model, color: lime),
    align(right)[
      #display(31pt, top, color: white)
      #v(-.7mm)
      #display(31pt, bottom, color: white)
    ])
  v(4mm)
}
#let photo-strip(content) = {
  block(width: 100%, height: 86mm)[
    #place(top+left, dx: -side, block(width: trim.width, height: 86mm, clip: true, content))
    #place(bottom+left, dx: -side, line(length: trim.width, stroke: 1.4pt + lime))
  ]
  v(1.4mm)
}
#let cite-sp(id, body) = source(id, text(fill: lime, weight: 700, body))

#pdf.attach("Apache-2.0.txt", read("/" + find-art("sp-notice").path, encoding: none),
  mime-type: "text/plain", description: "Original license and copyright notice for the K3-CoM260 detail.")
#leaf[
  #bookmark(a)
  #set text(fill: white, size: 9.8pt)
  #ribbon([K3], [AI COMPUTING], [AT THE EDGE], 84pt)
  #photo-strip[
    #block(width:168mm,height:86mm,fill:white)[
      #place(top+left,dx:7.6mm,dy:0mm,picture("k3-kit",width:152.8mm))
    ]
  ]
  #small[#text(fill: silver)[K3-CoM260 carrier and interface labels. Photo from  ]#photo-credit("k3-kit", color: silver)]
  #v(3.4mm)
  #pair(number([8 × X100], [CPU cores]), number([8 × A100], [AI cores]))
  #v(2.8mm)
  #pair([
    A robot spots a cup. Before its gripper can close, software has to collect a frame, locate the rim and decide whether to move. Which parts of that job can run in parallel?

    #cite-sp("sp-site")[SpacemiT] designs RISC-V processors and software for AI systems. Its #cite-sp("sp-k3")[Key Stone K3] puts two kinds of computing core on the same chip. Eight X100 cores handle general computing. Eight A100 cores tackle parallel AI work.
  ],[
    Think of the camera loop as a relay. A CPU can arrange the frames, an AI kernel can search each one for objects, and control software can act on the result. Time spent moving a frame between stages counts toward every decision.

    SpacemiT targets AI PCs, robotics and edge devices. To explore the hardware, look for the module socket in the photo and compare the carrier with the connectors in the kit guide.
  ])
  #v(1fr)
  #profile-foot(lime, silver, [
    #cite-sp("sp-brief")[K3 product brief] #h(3mm) #cite-sp("sp-kit")[Developer kit]
  ])
]
#pagebreak(weak:true)
#leaf[
  #set text(fill: white, size: 9.8pt)
  #ribbon([V100], [RISC-V AT], [SERVER SCALE], 84pt)
  #photo-strip[
    #block(width:168mm,height:86mm,fill:rgb("#111a16"),inset:(x:16mm,y:6mm))[
      #label([Two designs   /   One core count],color:silver)
      #v(5mm)
      #grid(columns:(29mm,1fr),gutter:4mm,align:horizon,
        display(39pt,[06],color:lime),[
          #display(22pt,[KUNMINGHU V2R2],color:white)
          #v(2mm)
          #grid(columns:(10mm,)*6,gutter:2mm,..range(6).map(i=>rect(width:10mm,height:9mm,fill:lime)))
        ],
        display(39pt,[40],color:white),[
          #display(22pt,[X100],color:white)
          #v(2mm)
          #grid(columns:(8mm,)*10,gutter:1.6mm,..range(40).map(i=>rect(width:8mm,height:4mm,stroke:.7pt+lime)))
        ])
    ]
  ]
  #small[#text(fill:silver)[Blit count key   /   Each mark represents one core in the #cite-sp("sp-v100")[published configuration]. This is a count, not a floorplan.]]
  #v(3.4mm)
  #number([46], [RISC-V cores])
  #h(1fr)#code[6 × Kunminghu V2R2   +   40 × X100]
  #v(2.8mm)
  #pair([
    Follow a request into a data center. A server might be reading blocks from storage, preparing an input for a model or sending results to many clients. A single request can spend much of its life waiting for data.

    The #cite-sp("sp-v100")[Vital Stone V100] brings two RISC-V core designs to that setting. SpacemiT pairs six XiangShan Kunminghu V2R2 cores with forty of its own X100 cores and specifies the RVA23 application profile.
  ],[
    Would a service benefit more from shortening one request or from handling more at once? For a storage server, track queues and I/O. For AI inference, compare a single response with a batch. Core counts alone cannot settle it.

    SpacemiT announced a Red Hat Enterprise Linux 10.2 developer preview for V100. Use that milestone to check which libraries your service still needs.
  ])
  #v(1fr)
  #profile-foot(lime, silver, [
    #cite-sp("sp-rhel")[RHEL preview] #h(3mm) #cite-sp("sp-site")[spacemit.com]
  ], site: "sp-site", qr: "spacemit-qr")
]
