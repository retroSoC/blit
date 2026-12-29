#import "../picks.typ": *
#import "/templates/journal.typ": journal
#let page-body=journal.with("ledger")
#let tone=rgb("#1d392f")
#let soft=rgb("#38493e")
#let sprig=rgb("#dce9db")
#let mini(b,c:news)=text(fill:c,size:9.25pt,b)
#let fields=(11mm,32mm,32mm,29mm,32mm)
#let board-row(b) = {
  let (track-name,tone)=track(b)
  let band=rgb(tone)
  rule(color:rgb("#98ac9c"),weight:.5pt)
  see(b,block(width:frame,inset:(y:1.15mm))[
    #set par(leading:4pt)
    #grid(columns:fields,align:horizon,
      block(width:8.4mm,fill:band,inset:(y:1.1mm),align(center,display(10.4pt,str(board-page(b)),color:white))),
      [#display(11.8pt,b.name,color:news)\ #mini(b.chip,c:soft)],
      [#mini(b.ram)\ #mini(b.storage,c:soft)],
      [#mini(b.tools)\ #text(size:8.6pt,fill:soft,b.best)],
      mini(b.limit))
  ])
}
#page-body(selection.section,[Blit Picks 2026],tint:tone,fill:rgb("#f5f6ee"))[
  #bookmark(selection)
  #set text(fill:news)
  #giant([WHICH BOARD],s:34pt,c:news)
  #v(1mm)
  #giant([SHOULD YOU BUILD WITH?],s:34pt,c:tone)
  #v(3mm)
  #text(size:10.5pt,weight:600)[Follow a row to the full guide. The page tab identifies a starting point.]
  #v(2.3mm)
  #grid(columns:(1fr,1fr,1fr,1fr),gutter:2mm,
    ..(("lpi","Linux"),("k230","Vision + AI"),("longan","MCU + motion"),("xiao","Wireless")).map(((k,n))=>block(fill:rgb(track(get-board(k)).last()),inset:1.6mm,width:100%,align(center,label(n,color:white,size:9pt)))))
  #v(4mm)
  #block(width:frame,fill:volt,inset:(y:2.3mm))[
    #grid(columns:fields,..("P.","BOARD / CHIP","RAM / STORAGE","TOOLS / USE","CHECK FIRST").map(t=>label(t,size:9.1pt,color:news)))
  ]
  #for b in line-up {board-row(b)}
  #rule(color:tone,weight:1pt)
  #v(1fr)
  #grid(columns:(1fr,1fr),gutter:4mm,[
    #heading([Read the small print],tone)
    #small[Memory options vary. Confirm the order code, carrier and storage interface. ¹ Duo S eMMC is optional. See each board guide for the exact configuration.]
  ],[
    #heading([Read the record],tone)
    #small[#source("picks-matrix",strong[RuyiSDK]) results concern a specific OS image. A port or build target tells a different story. Verify the features your project depends on.]
  ])
]
#pagebreak(weak:true)
#let routes = ("longan","pico2","xiao","mosaico","duo","k230","vf-lite","lpi","bpi","k3")
#page-body(selection.section,[Blit Picks 2026],fill:gradient.linear(linen,dew,angle:40deg),tint:tone)[
  #set text(fill:news)
  #giant([WHAT WILL YOU MAKE?],s:35pt)
  #v(2.3mm)
  #text(size:12.3pt,weight:700)[Pick one small experiment. Take away a file, a trace or a result you can show someone else.]
  #v(4.3mm)
  #for (idx,key) in routes.enumerate() {
    let b = get-board(key)
    let result=("A visible count","A RISC-V ELF","A timestamp","A gesture log","A sensor reading","A lighting test","A console trace","A boot record","A verified copy","Two predictions").at(idx)
    rule(color:rgb("#879a8b"),weight:.55pt)
    v(1.25mm)
    see(b,grid(columns:(11mm,1fr,36mm),column-gutter:3mm,align:horizon,
      display(17pt,str(board-page(b)),color:shade(b)),
      [
        #display(13.2pt,b.goal,color:news)
        #v(1.3mm)
        #text(size:9.45pt,b.project)
      ],
      align(right)[
        #display(12pt,b.name,color:shade(b))
        #v(1.4mm)
        #text(size:9pt,weight:650,fill:tone,result)
      ]))
    v(1.3mm)
  }
  #v(1fr)
  #block(fill:tone,inset:3mm,width:frame)[
    #text(size:10pt,weight:700,fill:white)[Stuck on the first run? Record the board revision, software version and the last step that worked.]
    #v(2mm)
    #to(guide.page,label([Back to Blit Picks  /  #guide.page],color:volt,size:10pt))#h(1fr)
    #to(selection.page,label([Compare all ten  /  #selection.page],color:volt,size:10pt))
  ]
]
