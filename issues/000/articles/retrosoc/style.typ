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
    #doc(credit.first().last().source, [retroSoC / ECOS Team])
    #h(2mm)
    #if not captioned {for (i,f) in credit.filter(((i,p))=>p.id not in beside) {
      doc(f.source, text(weight:700,[Fig. #page-number(i + 1)]))
      h(1.8mm)
    }}
  ] else { doc("README.md",[retroSoC / ECOS Team]) }
  let chapter=if n<=6 {"FAMILY"}else if n<=12 {"TINY"}else if n<=18 {"APPLICATIONS"}else if n<=24 {"PACKAGE"}else if n<=28 {"MINI"}else if n<=32 {"SELECTION"}else if n<=34 {"FUTURE"}else{"BUILD"}
  let x=if calc.odd(n) {-13.2} else {146}
  let guide=[
    #place(top+left,dx:x*1mm,dy:if n==2 {126mm} else {106mm},rotate(-90deg,origin:left+top,reflow:true,
       text(font:mono,weight:600,fill:accent,size:8.6pt,[R1   /   #chapter    +    #page-number(n) OF 36])))
    #for i in range(6) {
      point(x,if n==2 {174+i*4.8} else {164+i*4.8},rect(width:2.9mm,height:3.5mm,fill:if i==calc.rem(n - 1,6){accent}else{if dark {rgb("#474649")}else{rgb("#dfdbe2")}}))
    }
    #body
  ]
  leaf(issue.id, head.section, name, guide, paper, accent, dark, sources,
    if reading != none {doc(reading.first(),reading.last())} else {[R1  /  #page-number(n)]},
    byline:if n == 1 {author-bio(head)})
}
#let chart(n, id, title, words, pro:false) = {
  let color = if pro {brass} else {violet}
  sheet-r(n,[Selection guide   /   #if pro [Professional Compute] else [Embedded & Edge]], metal:pro,beside:(id,),
    reading:("publications/datasheets/tiny/r1-specifications.json",[Planning draft   /   27 Nov 2026]), [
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
      #small[#fig(id,color:color)  *Planning key*  /  Maximums where given. Target means planned. TBD is undecided. None means absent.]
    ]
    #grid(columns: if pro {(1fr,77mm)} else {(77mm,1fr)},gutter:4.5mm,
          if pro {rail} else {plate}, if pro {plate} else {rail})
  ])
}
