#import "../layout.typ": *
#let kit = item("ics55")
#let tomato = rgb("#ed5555")
#let cherry = rgb("#ad292f")
#let coal = rgb("#171717")
#let ash = rgb("#555158")
#let paper = rgb("#faf9f4")
#let rose = rgb("#ffe6e1")
#let leaf = page-body.with(kit.section, "By Blit Editorial Team", fill:paper, tint:cherry)
#let link-to(id, words) = source(id,text(weight:700,fill:cherry,words))
#let head(left, right:none) = {
  rule(color:tomato,weight:2pt)
  v(3mm)
  big("Anton",28pt,left,color:coal)
  if right != none {
    h(1fr)
    display(10.3pt,right,color:cherry,weight:700)
  }
  v(3.5mm)
}
// The JPEGs are complete LinkedIn gallery originals. Set only the height.
// No overlay, crop, redraw, recoloring or resampling is applied to either image.
#let print-plate(id,n,legend:none) = {
  let f = find-art(id)
  let tall = 107.5mm
  assert(tall * f.pixel_width / f.pixel_height <= frame)
  block(width:frame,fill:white,align(center,picture(id,height:tall)))
  v(1.55mm)
  block(width:frame)[
    #text(size:8.3pt,fill:ash)[#source("ics55-post",strong[Fig. #n   /   © #f.credit_text])]
    #if legend != none {
      h(1fr)
      text(size:8.3pt,fill:ash,legend)
    }
  ]
}
#let sub(t) = subhead(t,size:12pt,color:cherry)
#let spec(name,value) = [
  #text(font:mono,size:8.3pt,fill:ash,name)
  #v(1.35mm)
  #display(14pt,value,color:coal)
]
#let comparison() = {
  let rows = (
    ("LIBRARY", "EARLIER   /   v1", "UPDATED   /   v2"),
    ("Core supply","1.2 V","1.2 V"),
    ("I/O supply","3.3 V","2.5 V"),
    ("Cell height","7 tracks","9 tracks"),
    ("Threshold options","HVT / LVT / RVT","HVT / LVT / SVT"),
  )
  for (i,row) in rows.enumerate() {
    block(width:frame,above:0pt,below:0pt,inset:(x:2.4mm,y:1.6mm),
          fill:if i==0 {coal} else if calc.odd(i) {white} else {rose})[
      #grid(columns:(45mm,42mm,1fr),gutter:1mm,align:horizon,
        ..row.enumerate().map(((j,cell))=> if i==0 {
          label(cell,size:9.6pt,color:if j==2 {rgb("#ffada6")} else {white})
        } else {
          text(size:9.5pt,weight:if j==2 {700} else {500},fill:if j==2 {cherry} else {coal},cell)
        }))
    ]
  }
}
#leaf[
  #bookmark(kit)
  #set text(fill:coal)
  #set par(leading:4.6pt,spacing:5pt)
  #head(kit.title)
  #print-plate("ics55-hero","01")
  #v(3.8mm)
  #pair([
    #sub[What is a PDK?]
    Look back at the metal tracks on the previous spread. How far apart can two of them sit? How much space does a logic gate need? A *process design kit* (PDK) gives the tools a common description of the process behind those shapes.

    Take an inverter. Verilog describes what it does. Liberty tells a timing tool how long it takes. LEF shows the router where to find the pins. GDS holds the detailed shapes. All four views need to describe the same cell.
  ],[
    #sub[The ICS55 story]
    ICsprout and Zhejiang University’s College of Integrated Circuits developed this 55 nm kit. The ECOS Team maintains it. The October 2025 release paired I/O and standard-cell libraries with a technology LEF for routing.

    The first files included CDL circuit netlists, LEF, Liberty and Verilog for the ECOS ChipCompiler flow. ECOS later added GDS and PDF manuals. In September 2026, ICsprout and its partners completed new I/O and standard-cell libraries.
  ])
  #v(1fr)
  #rule(color:tomato,weight:1.4pt)
  #v(2.3mm)
  #label([Process at a glance   /   ICS55LLULP],color:cherry,size:10pt)
  #h(1fr)#text(size:8.5pt,fill:ash)[Low leakage, ultra-low power]
  #v(2.3mm)
  #grid(columns:(1fr,1fr,1.1fr),gutter:3mm,
        spec([PROCESS],[55 nm CMOS]),spec([VARIANT],[ICS55LLULPA]),spec([CORE / I/O],[1.2 V / 2.5 V]))
  #v(2mm)
  #small[*1P6M*   /   One polysilicon layer and six copper layers, five thin and one thick.]
]
#pagebreak(weak:true)
#leaf[
  #set text(fill:coal)
  #set par(leading:4.6pt,spacing:5pt)
  #head([INSIDE THE DESIGN KIT],right:[ICsprout   /   55 nm CMOS])
  #print-plate("ics55-overview","02",legend:[Project overview. The terminal is illustrative.])
  #set par(leading:4.7pt,spacing:4pt)
  #v(4.4mm)
  #display(17pt,[FROM 7 TRACKS TO 9],color:coal)
  #h(1fr)#text(size:8.6pt)[#link-to("ics55-post")[Original project overview]]
  #v(2.6mm)
  #comparison()
  #v(2.5mm)
  #text(size:9.4pt)[At the same routing pitch, a 9-track cell is taller than a 7-track cell. The overview lists both I/O voltages. Choose pads for your library generation.]
  #v(3.9mm)
  #pair([
    #sub[The author’s adaptation]
    Yuyang Miao describes a personal setup with PLL, RAM and ROM support, LibreLane, the FOSSi PDK format and Ciel. The new homepage links to task-based guides and the library manuals.
  ],[
    #sub[Which version should I use?]
    The #link-to("ecos-pdk")[official repository] puts #link-to("ics55-version")[ics55-v2] on main and 7T on ics55-v1. It is a #link-to("ics55-readme")[preview]. Miao specified 1.2 V / 2.5 V for the next shuttle. Check the #link-to("ics55-release")[official release] and the notice for your run.
  ])
]
