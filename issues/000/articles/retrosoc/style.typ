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
#let local(n,body) = link((page:head.page + n - 1, x:0pt,y:0pt),body)
#let tag(n,body) = local(n,[#body  /  #str(head.page + n - 1)])
#let sheet-r(n, name, body, dark:false, fill:none, metal:false, reading:none) = {
  let credit = supplement.figures.enumerate().filter(((i,f))=>n in f.leaves)
  let paper = if fill != none {fill} else if dark {charcoal} else {white}
  let accent = if dark {if metal {honey} else {orchid}} else if metal {brass} else {violet}
  let sources = if credit.len() > 0 [
    #doc(credit.first().last().source, [retroSoC / ECOS Team])
    #h(2mm)
    #for (i,f) in credit {
      doc(f.source, text(weight:700,[Fig. #page-number(i + 1)]))
      h(1.8mm)
    }
  ] else { doc("README.md",[retroSoC / ECOS Team]) }
  leaf(issue.id, head.section, name, body, paper, accent, dark, sources,
    if reading != none {doc(reading.first(),reading.last())} else {[R1  /  #page-number(n)]},
    byline:if n == 1 {author-bio(head)})
}
#let chart(n, id, title, words, pro:false) = {
  let color = if pro {brass} else {violet}
  sheet-r(n,[Selection guide   /   #if pro [Professional Compute] else [Embedded & Edge]], metal:pro,
    reading:("publications/datasheets/tiny/r1-specifications.json",[Planning draft   /   27 Nov 2026]), [
    #deck(title,size:27pt)
    #v(3mm)
    #let plate = detail(id, if pro {90.8} else {3.8},23.8,85.4,205.4,77mm)
    #let rail = block(width:100%)[
      #set par(leading:4.7pt, spacing:5pt)
      #words
      #v(2mm)
      #rule(color:color)
      #v(1.2mm)
      #small[*Planning key*  /  Maximums where defined. Target means planned. TBD is undecided. None means absent.]
    ]
    #grid(columns: if pro {(1fr,77mm)} else {(77mm,1fr)},gutter:4.5mm,
          if pro {rail} else {plate}, if pro {plate} else {rail})
  ])
}
