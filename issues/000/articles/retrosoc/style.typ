#import "/templates/reading.typ": article-page
#import "../../layout.typ": *
#import "/templates/sections/spotlight.typ": *
#let head = item("retrosoc")
#let chapter-mark(offset,body) = {
  let section = supplement.chapters.find(x=>x.offset==offset)
  landmark(section.title,body,level:if offset==0 {1} else {2})
}
#let repo = supplement.repository
#let permalink = repo + "/blob/" + supplement.commit + "/"
#let art(id) = supplement.figures.find(a=>a.id==id)
#let pic(id, w: 100%) = {
  let f = art(id)
  image("/" + f.path, alt:f.title, width:w)
}
#let detail(id,x,y,w,h,wide) = window(art(id),x,y,w,h,wide)
#let portrait(i, width) = detail("tiny-r1-product-line",if i < 3 {8.1} else {97.2},
  26.9 + calc.rem(i,3)*35.75,26.5,26.5,width)
#let doc(path,words) = link(permalink + path, words)
// Keep the numbered jump next to the image, with the same source and leaf index.
#let fig(id,color:violet) = {
  let k=supplement.figures.position(f=>f.id==id)
  doc(art(id).source,box(fill:color,inset:(x:1.25mm,y:.55mm),
    display(8.55pt,[Fig. #page-number(k+1)],color:white,weight:700)))
}
#let local(n,body) = link((page:head.page + n - 1, x:0pt,y:0pt),body)
#let tag(n,body) = local(n,[#body  /  #str(head.page + n - 1)])
#let sheet-r(n, name, body, dark:false, fill:none, metal:false, reading:none, captioned:false, beside:()) = {
  let credit = supplement.figures.enumerate().filter(((i,f))=>n in f.leaves)
  let paper = if fill != none {fill} else if dark {charcoal} else {white}
  let accent = if dark {if metal {honey} else {orchid}} else if metal {brass} else {violet}
  let sources = if credit.len() > 0 [
    #doc(credit.first().last().source, box[retroSoC / ECOS Team])
    #if not captioned {for (i,f) in credit.filter(((i,p))=>p.id not in beside) {
      h(1.6mm)
      doc(f.source, box[Fig. #page-number(i + 1)])
    }}
  ] else { doc("README.md",[retroSoC / ECOS Team]) }
  let credits=text(size:8.4pt,weight:650,fill:accent)[
    #sources#if reading!=none [#h(1mm)· #doc(reading.first(),box(reading.last()))]
  ]
  pagebreak(weak:true)
  let section-name=if n<=6 {"Family"} else if n<=12 {"TINY"} else if n<=18 {"Applications"} else if n<=24 {"Package"} else if n<=28 {"MINI"} else if n<=32 {"Specifications"} else if n<=34 {"Roadmap"} else {"First build"}
  article-page(head.section,[retroSoC R1 · #section-name],short:[retroSoC R1],fill:paper,tint:accent,dark:dark)[
    #set text(fill:if dark {white} else {charcoal},hyphenate:false)
    #set par(leading:5pt,spacing:6pt)
    #body(credits)
    #if n==1 {v(1fr);author-bio(head)}
  ]
}
#let chart(n, id, title, words, pro:false) = {
  let color = if pro {brass} else {violet}
  sheet-r(n,[Specifications], metal:pro,beside:(id,),
    reading:("publications/datasheets/tiny/r1-specifications.json",[Planning draft   /   27 Nov 2026]), credits=>[
    #grid(columns:(12mm,1fr),gutter:3mm,align:horizon,
      block(width:12mm,height:10mm,fill:color,align(center+horizon,display(16pt,if pro {"B"}else{"A"},color:white))),
      context {let w=measure(deck(title,size:27pt),width:300mm).width;deck(title,size:calc.min(27pt,27pt*(120mm/w)))})
    #v(3mm)
    #let plate = detail(id, if pro {90.8} else {3.8},23.8,85.4,205.4,77mm)
    #let rail = block(width:100%)[
      #set par(leading:4.7pt, spacing:5pt)
      #words
      #v(2mm)
      #rule(color:color)
      #v(1.5mm)
      #small[#fig(id,color:color)  *Planning key*  /  Maximums where given. Target means planned. TBD is undecided. None means absent. #credits]
    ]
    #grid(columns: if pro {(1fr,77mm)} else {(77mm,1fr)},gutter:4.5mm,
          if pro {rail} else {plate}, if pro {plate} else {rail})
  ])
}
