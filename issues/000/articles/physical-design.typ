#import "/templates/reading.typ": article-page
// Original editorial design by Blit. SPDX-License-Identifier: CC-BY-4.0
#import "../layout.typ": *
#import "../assets/classroom/city-map.typ": landmark, vector
#let a = item("physical-design")
#let book = json("../course-outline.json")
#let stops = book.stops
#let home = (page:a.page+1,x:0mm,y:144mm)
#let paper = rgb("#FBF6EB")
#let deep = rgb("#203F43")
#let rust = rgb("#B74A24")
#let wash = rgb("#E2EEE1")
#let dim = rgb("#466661")
#let on(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,breakable:false,body))
#let pen(size,body,c:deep) = big("Kalam",size,body,color:c,weight:700)
#let micro(body,c:dim,sz:8.6pt) = text(font:mono,size:sz,weight:600,fill:c,ligatures:false,top-edge:"cap-height",bottom-edge:"baseline",body)
#let note(size,body,wt:400) = text(font:sans,weight:wt,size:size,fill:deep,top-edge:"cap-height",bottom-edge:"baseline",body)
#let line-at(y,c:dim) = point(0,y,line(length:136mm,stroke:.6pt+c))
#let leaf(body) = article-page(a.section,a.title,fill:paper,tint:sea)[
  #set text(fill:deep,hyphenate:false)
  #set par(leading:4.3pt,spacing:0pt)
  #body
]
#let title-leaf() = {
  set page(fill:paper,margin:0mm)
  set text(hyphenate:false)
  set par(leading:0pt,spacing:0pt)
  bookmark(a)
  let width = a.hero_width_mm
  let inset = (168 - width)/2
  // Keep the original gap beneath the full 3:4 portrait.
  let caption = width*4/3 + 7/3
  point(inset,0,picture(city-image.id,width:width*1mm))
  point(inset,caption,micro([CLASSROOM    /    SERIES PREVIEW],c:rust,sz:9pt))
  on(inset,caption,width,align(right,micro([By #author-of(a).name],c:deep,sz:9pt)))
  let words=a.title.split(" ")
  let title-y = 198.2
  point(12,title-y,pen(40pt,words.slice(0,3).join(" ")))
  point(43,title-y+15,pen(40pt,words.slice(3).join(" ")))
  point(13,title-y+14,vector("<path d='M2 1 C1 16 20 13 18 8 Q17 4 12 8 Q10 11 20 13' fill='none' stroke='#CC5629' stroke-width='.6' stroke-linecap='round'/><circle cx='2' cy='1' r='.9' fill='#CC5629'/><path d='M19 11L21 13L18 14' fill='none' stroke='#CC5629' stroke-width='.6'/>","0 0 22 15",21mm,"Pencil line"))
  point(43,title-y+27,vector("<path d='M1 3.8Q21 .1 82 2.5 Q39 1.4 3 4.2L.5 4Z' fill='#D25D33'/>","0 0 84 5",81mm,"Ink underline"))
  point(13,232.5,display(17.7pt,book.subtitle,color:deep,weight:700))
  let footer-y = 240.7
  point(inset,footer-y,line(length:width*1mm,stroke:.65pt+deep))
  point(13,footer-y+4,display(11pt,page-number(a.page),color:sea))
  point(28,footer-y+4.5,note(8.6pt,city-attribution(city-image.credit_text)))
  on(98,footer-y+4.5,57,align(right,display(8.4pt,[Blit   /   OPEN SILICON MONTHLY],color:deep,weight:700)))
}
#title-leaf()
#pagebreak(weak:true)
#let hub = "<g stroke-linecap='round' fill='none'><path d='M-2 31Q26 28 24 39T54 37 T95 35T140 27' stroke='#ACDCD7' stroke-width='6'/><path d='M-2 31Q26 28 24 39T54 37 T95 35T140 27' stroke='#FFFDF5' stroke-width='.37' stroke-dasharray='4 2'/><path d='M-1 8L38 8L38 16L94 16L94 7L140 7 M-1 45L66 45L66 40H140 M24 0V50 M44 2V39 M91 0V50 M115 0V50' stroke='#CBD8C5' stroke-width='.55'/><path d='M0 22H15L41 35L68 21L95 35L122 21H136' stroke='#fbf6eb' stroke-width='3.5'/><path d='M0 22H15L41 35L68 21L95 35L122 21H136' stroke='#DD6D36' stroke-width='1.15'/></g>"
#leaf[
  #point(0,1,micro([INTERACTIVE SERIES    /    WELCOME TO THE CITY],c:rust))
  #point(0,9,display(32pt,book.underground,color:deep))
  #on(0,22,136,block[
    #set par(leading:5.5pt)
    #note(12.85pt,book.intro.at(0),wt:600)
  ])
  #line-at(47)
  #for (j,title) in ("The city beneath the surface","How the series works").enumerate() {
    point(j*70,47,line(length:18mm,stroke:1.8pt+sea))
    on(j*70,52,66,[
      #display(14.3pt,title,color:sea)
      #v(3mm)
      #set par(leading:4.4pt,spacing:2.4mm)
      #if j==0 [
        #note(10.9pt,book.intro.at(1))

        #note(10.9pt,book.aside)
      ] else [
        #note(10.9pt,book.intro.at(2))

        #note(10.9pt,book.intro.at(3))
      ]
    ])
  }
  #line-at(126)
  #point(0,131,pen(20pt,[Choose your first stop]))
  #on(73,132,63,align(right,micro([TAP A LANDMARK   /   #page-number(a.page+2)–#page-number(a.page+3)],c:rust,sz:8.3pt)))
  #point(0,142,vector(hub,"0 0 136 50",136mm,"Miniature tram line"))
  #for (i,s) in stops.enumerate() {
    let y=if calc.even(i) {142} else {155}
    let col=rgb(s.color)
    point(1.5+26.8*i,y,link((page:a.page+s.leaf,x:0mm,y:(s.y + 16)*1mm),
      block(width:25mm,height:34mm,above:0pt,below:0pt)[
        #point(2.5,0,landmark(s,20mm))
        #point(9,18.1,circle(radius:3.5mm,inset:0mm,fill:col,stroke:.6pt+paper,
          align(center+horizon,display(10pt,page-number(i+1),color:white,weight:700))))
        #on(0,26.4,25,align(center,box(fill:paper,inset:(x:1.4mm,y:.85mm),display(12pt,s.landmark,color:col))))
      ]))
  }
  #v(1fr)
  #author-bio(a)
]
#pagebreak(weak:true)
#let heading(title,route) = {
  point(0,1,micro([CITY GUIDE    /    #route],c:rust))
  point(0,9,pen(30pt,title))
  line-at(24)
}
#let district(i) = {
  let s=stops.at(i)
  let y=s.y
  let c=rgb(s.color)
  let num=page-number(i+1)
  point(0,y - 1.5,box(fill:c,inset:(x:1.8mm,y:1.35mm),micro(num,sz:9pt,c:white)))
  point(11,y,micro(upper(s.landmark),sz:9pt,c:c))
  on(99,y,37,align(right,link(home,micro([← MAP  /  #page-number(a.page+1)],c:sea,sz:8.4pt))))
  point(0,y+7,display(20.7pt,s.title,color:c))
  point(0,y+19,landmark(s,31mm))
  on(35,y+17.6,101,[
    #set par(leading:4.2pt)
    #note(11.5pt,s.question,wt:700)
    #v(2mm)
    #note(10.35pt,s.copy)
  ])
  on(0,y+47.6,136,[
    #set par(leading:3.8pt)
    #text(size:9.5pt,weight:600,fill:c,top-edge:"cap-height",bottom-edge:"baseline",s.route.join("  ·  "))
  ])
}
#leaf[
  #heading([Planning the City],[01 — 03])
  #for (i,s) in stops.enumerate() {
    if s.leaf==2 {
      if i>0 {line-at(s.y - 5)}
      district(i)
    }
  }
]
#pagebreak(weak:true)
#leaf[
  #heading([Making the City Work],[04 — 05])
  #for (i,s) in stops.enumerate() {
    if s.leaf==3 {
      if i>3 {line-at(s.y - 5)}
      district(i)
    }
  }
  #line-at(149)
  #point(0,150,rect(width:frame,height:17mm,fill:wash))
  #point(2.8,154,micro([REFERENCE DESK],c:rust))
  #point(2.8,160,note(10.65pt,book.references.join("     /     "),wt:600))
  #line-at(168)
  #point(0,173,pen(17pt,[In each installment]))
  #on(0,182,69,note(10.45pt,[Before each change, make a prediction. When the next result comes in, compare it with the one you saved. Which part of your explanation still holds?]))
  #point(76,174,vector("<path d='M19 6H40L37.5 4M40 6L37.5 8M49 11V19L47 16M49 19L51 16M40 24H19L21.5 22M19 24L21.5 26M10 19V11L8 14M10 11L12 14' fill='none' stroke='#C95B2F' stroke-width='.72' stroke-linecap='round' stroke-linejoin='round'/>","0 0 60 30",60mm,"Cycle of prediction and checks"))
  #for (i,word) in book.loop.enumerate() {
    on(if i in (0,3) {76} else {114},if i < 2 {178} else {196},22,align(center,display(11.8pt,word,color:sea)))
  }
  #let lesson = item("classroom")
  #let next = if "prelude" in lesson {
    (page:lesson.page - lesson.prelude.pages, title:lesson.prelude.title)
  } else {lesson}
  #on(0,206,136,jump(next,block(width:136mm,inset:(x:3mm,y:2.2mm),fill:deep)[
    #micro([NEXT IN CLASSROOM],c:paper) #h(1fr) #display(12pt,next.title,color:paper) #h(4mm) #micro([#page-number(next.page) →],c:paper)
  ]))
]
