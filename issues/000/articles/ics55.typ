#import "/templates/reading.typ": article-page
#import "../layout.typ": *
#let kit = item("ics55")
#let tomato = rgb("#ed5555")
#let cherry = rgb("#ad292f")
#let coal = rgb("#171717")
#let ash = rgb("#555158")
#let paper = rgb("#faf9f4")
#let rose = rgb("#ffe6e1")
#let leaf = article-page.with(kit.section, [ICsprout 55 nm · By #author-of(kit).name], short:[ICsprout 55 nm · By #author-of(kit).name], fill:paper, tint:cherry)
#let link-to(id, words) = source(id,text(weight:700,fill:cherry,words))
#let head(left, right:none) = {
  rule(color:tomato,weight:1pt)
  v(2.8mm)
  big("Anton",28pt,left,color:cherry)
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
    #text(size:8.45pt,fill:cherry,weight:700)[#source("ics55-post",[Fig. #n   /   © #f.credit_text])]
    #if legend != none {
      h(1fr)
      text(size:8.3pt,fill:ash,legend)
    }
  ]
}
#let sub(t) = subhead(t,size:12pt,color:cherry)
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
          let changed=j==2 and row.at(1)!=row.at(2)
          text(size:9.5pt,weight:if changed {700} else {500},fill:if changed {cherry} else {coal},cell)
        }))
    ]
  }
}
#leaf[
  #bookmark(kit)
  #map-return(cherry)
  #set text(fill:coal)
  #set par(leading:4.6pt,spacing:5pt)
  #head(kit.title)
  #print-plate("ics55-hero","01")
  #v(3.8mm)
  #pair([
    #sub[What is a PDK?]
    How far apart can metal tracks sit? How much room does an inverter need? A *process design kit* (PDK) gives tools the rules and data for one process.

    Verilog describes the inverter’s logic. Liberty supplies timing. LEF locates pins and GDS records detailed shapes. All four views describe the same cell.
  ],[
    #sub[The ICS55 story]
    ICsprout and Zhejiang University’s College of Integrated Circuits developed this kit. ECOS maintains it. The October 2025 release brought I/O and standard cells, technology LEF, CDL, Liberty and Verilog to ECOS ChipCompiler. GDS files and PDF manuals followed.
  ])
  #v(1fr)
  #rule(color:tomato,weight:1.2pt)
  #v(1.7mm)
  #block(width:frame)[
    #display(10pt,[ICS55LLULP   /   55 nm CMOS],color:cherry,weight:700)
    #h(1fr)#text(size:9.2pt,weight:600)[ICS55LLULPA   /   Core 1.2 V   /   I/O 2.5 V]
    #v(1.2mm)
    #text(size:8.7pt,fill:ash)[Low leakage, ultra-low power    /    *1P6M*    One polysilicon layer, six copper layers (five thin, one thick).]
  ]
  #author-bio(kit)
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
  #text(size:9.4pt)[ICsprout and its partners completed new I/O and standard-cell libraries in September 2026. At equal routing pitch, a 9-track cell is taller. Choose the pad voltage for your library generation.]
  #v(3.9mm)
  #pair([
    #sub[The author’s adaptation]
    Yuyang Miao describes a personal setup with PLL, RAM and ROM support, LibreLane, the FOSSi PDK format and Ciel. The new homepage links to task-based guides and the library manuals.
  ],[
    #sub[Which version should I use?]
    The #link-to("ecos-pdk")[official repository] puts #link-to("ics55-version")[ics55-v2] on main and 7T on ics55-v1. It is a #link-to("ics55-readme")[preview]. Miao specified 1.2 V / 2.5 V for the next shuttle. Check the #link-to("ics55-release")[official release] and the notice for your run.
  ])
]
