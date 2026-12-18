#import "../layout.typ": *
#let a = item("spacemit")
#let lime = rgb("#b5e600")
#let blackboard = rgb("#080b09")
#let silver = rgb("#c8d2c9")
#let leaf = page-body.with([Company profile], [#strong(a.section)   /   #a.title], fill: blackboard, dark: true, tint: lime)
#let cite-sp(id, body) = source(id, text(fill: lime, weight: 700, body))
#let line-sp(n, name) = profile-line(n,name,lime)
#let number(n, name) = {
  display(25pt, n, color:lime)
  v(1.5mm)
  label(name, size:10pt, color:white)
}
// The two original files have different amounts of black space above the package.
// The window removes only empty black margins. Keep the entire reflection.
#let hero(model, id, title, deck, size, w, shift) = {
  block(width:100%,height:66mm)[
    #point(-16,0,block(width:trim.width,height:66mm,fill:black,clip:true)[
      #place(top+left,dx:119mm - w / 2,dy:shift,box(width:w,height:w*1.125,picture(id,width:w,height:w*1.125)))
      #point(16,6,block(width:70mm)[
        #big("Anton",size,model,color:lime)
        #v(4mm)
        #display(26pt,title,color:white)
        #v(.6mm)
        #display(26pt,deck,color:white)
      ])
      #point(16,60,vendor-credit(id,silver))
    ])
  ]
  v(3mm)
}
#let architecture(model,id) = {
  big("Anton",34pt,upper([Inside the #model]),color:white)
  v(2mm)
  let w = 140mm
  let f = find-art(id)
  block(width:frame,height:w*f.dimensions.last()/f.dimensions.first())[
    #point(-2,0,block(width:w,fill:white,picture(id,width:w)))
  ]
  v(1.6mm)
  vendor-credit(id,silver)
  h(1fr)
  text(size:caption-size,fill:silver,link(f.source_url)[English product brief   /   03])
  v(2.5mm)
}
#let key(title) = subhead(title,color:lime,size:11pt)

#pdf.attach("Apache-2.0.txt", read("/" + find-art("sp-notice").path, encoding: none),
  mime-type: "text/plain", description: "Original license and copyright notice for the K3-CoM260 detail.")
#leaf[
  #bookmark(a)
  #set text(fill:white)
  #line-sp("01",[Key Stone   /   Edge AI])
  #hero("K3","k3-render",[AI COMPUTING],[AT THE EDGE],93pt,96mm,-44mm)
  #grid(columns:(91mm,1fr),gutter:5mm,align:horizon,
    picture("k3-kit",width:91mm),[
      #number([8 × X100],[CPU cores])
      #v(4mm)
      #rule(color:lime)
      #v(4mm)
      #number([8 × A100],[AI cores])
    ])
  #v(1.6mm)
  #small[#text(fill:silver)[K3-CoM260 carrier and interface labels. Photo from ]#photo-credit("k3-kit",color:silver)]
  #v(4mm)
  #pair([
    A robot spots a cup. Before its gripper can close, software has to collect a frame, locate the rim and decide whether to move. Which parts of that job can run in parallel?

    #cite-sp("sp-site")[SpacemiT] designs RISC-V processors and software for AI systems. Its #cite-sp("sp-k3")[Key Stone K3] puts two kinds of computing core on the same chip. Eight X100 cores handle general computing. Eight A100 cores tackle parallel AI work.
  ],[
    Think of the camera loop as a relay. A CPU can arrange the frames, an AI kernel can search each one for objects, and control software can act on the result. Time spent moving a frame between stages counts toward every decision.

    SpacemiT targets AI PCs, robotics and edge devices. To explore the hardware, look for the module socket in the photo and compare the carrier with the connectors in the kit guide.
  ])
  #v(1fr)
  #profile-foot(lime,silver,[#cite-sp("sp-brief")[K3 product brief] #h(3mm) #cite-sp("sp-kit")[Developer kit]])
]
#pagebreak(weak:true)
#leaf[
  #set text(fill:white)
  #line-sp("02",[System map   /   Edge AI])
  #architecture([K3],"k3-architecture")
  #pair([
    #key([Follow a frame])
    Imagine buffering a MIPI camera frame in DDR memory for AI processing. Find X100 clusters A and B above the green coherent bus and A100 clusters C and D below it.
  ],[
    #key([Find the controller])
    The K3x series map groups a real-time core and control interfaces in the RCPU block. Look below for DDR and high-speed I/O. A driver trace would locate actual pixel transfers.
  ])
  #v(1fr)
  #profile-foot(lime,silver,[#cite-sp("sp-k3")[Explore K3] #h(3mm) #cite-sp("sp-brief")[Read the original diagram]])
]
#pagebreak(weak:true)
#leaf[
  #set text(fill:white)
  #line-sp("03",[Vital Stone   /   Server CPU])
  #hero("V100","v100-render",[RISC-V AT],[SERVER SCALE],80pt,82mm,-27.5mm)
  #block(width:100%,fill:rgb("#111a16"),inset:(x:4mm,y:3mm))[
    #label([Two designs   /   One core count],color:silver)
    #v(2mm)
    #grid(columns:(46mm,1fr),gutter:5mm,[
      #display(27pt,[06],color:lime)
      #v(1mm)
      #label([Kunminghu V2R2],color:white)
      #v(2.6mm)
      #grid(columns:(1fr,)*6,gutter:1.2mm,..range(6).map(i=>rect(width:100%,height:11.6mm,fill:lime)))
    ],[
      #display(27pt,[40],color:white)
      #v(1mm)
      #label([X100],color:white)
      #v(2.6mm)
      #grid(columns:(1fr,)*10,gutter:.8mm,..range(40).map(i=>rect(width:100%,height:2.3mm,stroke:.55pt+lime)))
    ])
  ]
  #v(1.5mm)
  #small[#text(fill:silver)[Blit count key  /  Each mark represents one core in the #cite-sp("sp-v100")[published configuration].\ This is a count, not a floorplan.]]
  #v(2mm)
  #display(25pt,[46],color:lime) #label([RISC-V cores],color:white,size:10pt)
  #h(1fr)#code[6 × Kunminghu V2R2   +   40 × X100]
  #v(3mm)
  #pair([
    Follow a request into a data center. A server might be reading blocks from storage, preparing an input for a model or sending results to many clients. A single request can spend much of its life waiting for data.

    The #cite-sp("sp-v100")[Vital Stone V100] brings two RISC-V core designs to that setting. SpacemiT pairs six XiangShan Kunminghu V2R2 cores with forty of its own X100 cores and specifies the RVA23 application profile.
  ],[
    Would a service benefit more from shortening one request or from handling more at once? For a storage server, track queues and I/O. For AI inference, compare a single response with a batch. Core counts alone cannot settle it.

    SpacemiT announced a Red Hat Enterprise Linux 10.2 developer preview for V100. Use that milestone to check which libraries your service still needs.
  ])
  #v(1fr)
  #profile-foot(lime,silver,[#cite-sp("sp-rhel")[RHEL preview] #h(3mm) #cite-sp("sp-v100")[V100 specifications]])
]
#pagebreak(weak:true)
#leaf[
  #set text(fill:white)
  #line-sp("04",[System map   /   Server CPU])
  #architecture([V100],"v100-architecture")
  #pair([
    #key([Count the clusters])
    Ten clusters numbered 0 to 9 contain four X100 cores each. Below them, clusters 10 to 15 each contain one Kunminghu core. Find the separate management block at left.
  ],[
    #key([Look to the edges])
    Find DDR5 channels A to H on both sides, then the PCIe 5.0 controllers above and below. A storage transfer can use both. Check each interface before blaming a busy CPU.
  ])
  #v(1fr)
  #profile-foot(lime,silver,[#cite-sp("sp-site")[spacemit.com]],site:"sp-site",qr:"spacemit-qr")
]
