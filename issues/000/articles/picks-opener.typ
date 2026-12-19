#import "../picks.typ": *
#let notices = (
  "Blit Picks 2026 / Image credits and permissions",
  "The images retain their source licenses. ShareAlike crops remain under CC BY-SA 4.0.",
  "The separate Apache-2.0.txt attachment accompanies the K3 and BPI-F3 images.",
  "The two SparkFun photographs are comparisons only. No endorsement is implied.",
  "",
  ..photographs.map(f => (f.title + " / " + f.credit_text + " / " + f.license,
    f.source_url, f.license_url, f.modifications, "")).flatten(),
  read("/" + find-art("picks-notices").path),
)
#pdf.attach("Picks-notices.txt", bytes(notices.join("\n")), mime-type: "text/plain",
  description: "Blit Picks 2026 / image credits and license notices")
#set page(fill:gradient.linear(linen,dew,angle:35deg),margin:0mm)
#set text(fill:news)
#bookmark(guide)
// The opener uses a common projected scale and grid. Centre positions come
// from the PCB axes in the credit records.
#let flatlay-piece(k) = {
  let layer = photo-view(k)
  let p = layer.geometry
  let h = p.width / layer.ratio
  let silhouette = bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='"+layer.canvas+"'><path fill-rule='evenodd' fill='#261906' fill-opacity='.018' d='"+layer.outline+"'/></svg>")
  // Cast the same soft shadow down and right from every actual edge.
  for i in range(16) {
    let a = i*137.508deg
    let radius = .88 * calc.sqrt((i+0.5)/16)
    place(top+left,
      dx:(p.x - p.width/2 + .56 + radius*calc.cos(a))*1mm,
      dy:(p.y - h/2 + 1.04 + radius*calc.sin(a))*1mm,
      rotate(p.angle*1deg, image(silhouette, width:p.width*1mm)))
  }
  on-desk(k,p.x,p.y,p.width,p.angle*1deg,shade:false)
}
#for key in ("lite","duo","thing","pico","pro","rp") { flatlay-piece(key) }
#point(12,17,editor-pick(large:true,light:true))
#point(12,33,giant([BLIT PICKS],s:38pt))
#point(11.5,47,giant([2026],s:76pt))
#point(12,75,display(27pt,[RISC-V CHIPS],color:news))
#point(12,83.8,display(27pt,[& BOARDS],color:news))
#point(0,219,block(width:168mm,height:33mm,fill:rgb("#f9f9eef6"),inset:(x:12mm,y:3.3mm))[
  #grid(columns:(1fr,auto),align:horizon,
    display(13pt,[Selected by the Blit Editorial Team],color:news),
    letter([#page-number(guide.page)   /   BLIT PICKS],s:9pt))
  #v(1.9mm)
  #rule(color:news,weight:.65pt)
  #v(1.8mm)
  #set par(leading:3.55pt)
  #text(size:8.3pt)[
    VisionFive 2 Lite · #f-credit("lite-top")#h(1fr)Duo S · #f-credit("duo") \
    Pico 2 + RP2350A · #f-credit("pico")#h(1fr)#link(find-art("pick-thing").source_url)[Thing Plus] + #link(find-art("pick-pro").source_url)[Pro Micro] · #f-credit("pro") \
    #v(.55mm)
    Photographed from above. Boards and packages shown at 1.1× actual size. \
    The two SparkFun boards are shown for comparison only.
  ]
])
#pagebreak(weak:true)
#page-body(guide.section,[The editor’s selection],tint:news)[
  #set text(fill:news)
  #giant([WHAT MAKES],s:39pt)
  #v(1.45mm)
  #giant([A BOARD WORTH],s:39pt)
  #v(1.45mm)
  #giant([BUILDING WITH?],s:39pt)
  #v(4mm)
  #text(size:13pt,weight:700)[We want a good first project, a way to see what went wrong and a community to turn to when the first boot stalls.]
  #v(3mm)
  #text(size:10pt)[*Nine boards. Two processor families. A year of open computing.* Our focus is on Chinese makers. Some boards have been around for years. A working software trail still earns them space on our bench.]
  #v(4.2mm)
  #let way(n,phrase,body) = to(n,block(width:100%)[
    #block(width:100%,fill:volt,inset:2.3mm)[#display(24pt,page-number(n),color:news)]
    #v(2mm)
    #display(13.5pt,phrase,color:news)
    #v(1.6mm)
    #body
  ])
  #grid(columns:(1fr,1fr,1fr),gutter:3mm,
   way(item("spacemit").page,[Explore the chips],[SpacemiT’s K3 and V100, then XuanTie C950 processor IP.]),
   way(cards.page,[Choose a board],[Three longer tours and six shorter picks, from desktops to sensors.]),
   way(selection.page,[Find your first project],[Compare memory, storage, software and the catch with each choice.]))
  #v(4mm)
  #rule(color:news,weight:1.3pt)
  #v(2.1mm)
  #label([Four questions we asked],color:news,size:11.5pt)
  #v(2.5mm)
  #set par(leading:4.6pt)
  #let question(n,title,body) = [
    #letter(n,s:9.7pt)#h(2mm)#display(13pt,title,color:news)
    #v(1mm)
    #body
  ]
  #grid(columns:(1fr,1fr),column-gutter:5mm,row-gutter:3mm,
   question("01",[Hardware],[What can you connect and what else must you buy to make it useful?]),
   question("02",[Software],[Can you find a board target or image that matches your exact revision?]),
   question("03",[Community],[Has another group published a test report, port or reproducible example?]),
   question("04",[Build potential],[Can a newcomer try one idea, change a variable and see the difference?]))
  #v(4.5mm)
  #rule(color:news,weight:1pt)
  #v(2.4mm)
  #grid(columns:(1fr,1fr,1fr),column-gutter:3.2mm,row-gutter:2.5mm,
    ..line-up.map(b=>see(b,box[
      #letter(str(board-page(b)),s:9.2pt,c:shade(b))#h(1.6mm)#display(10.4pt,b.name,color:news)
    ])))
  #v(1fr)
  #block(fill:news,inset:3.3mm,width:100%)[
    #label([Reading the evidence   /   19 DEC 2026],color:volt,size:10.6pt)
    #v(1.6mm)
    #text(fill:white,size:9.5pt)[This is an editorial selection based on documentation. We did not bench-test the nine boards. #source("picks-matrix",text(fill:volt,weight:700)[RuyiSDK]) grades apply to the named system and date. Board targets indicate software support. Earlier dates mark a public announcement, manual or sale.]
  ]
]
