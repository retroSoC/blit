#import "../layout.typ": *
#import "/templates/reading.typ": reading-page

#let feature = item(issue.cover_story)
#let projects = stories.filter(s => s.at("toc_group",default:none) == "projects")
#let split = stories.position(entry => entry == projects.last()) + 1
#let tints = (people:plum, annual-picks:rgb("#304000"), founders:rgb("#a4390a"),
  briefs:rgb("#b5202a"), spotlight:rgb("#7933a9"), classroom:sea, tools:ink,
  deep-dive:rgb("#185373"), workshop:rgb("#005879"), hardware:rgb("#14774b"), community:rgb("#006349"))
#let project-colors = (factory:(rgb("#101536"),rgb("#ffdf48")),studio:(rgb("#114bd7"),white),
  ecc:(rgb("#252628"),rgb("#ff924e")),ics55:(rgb("#ffe6e1"),rgb("#b8222a")),
  retrosoc:(acid,tints.spotlight),osoc:(rgb("#dceaff"),rgb("#1354b6")))
#let accent = rgb("#aa4119")
#let divider = rgb("#bbb9b7")
#let contents-page = reading-page.with([Front Matter],[],short:[Contents],fg:black,accent:black)
#let at(y,body) = point(0,y,block(width:frame,above:0pt,below:0pt,body))
#let folio-box(entry,paper,tone,sz:20pt,w:15mm,h:9.5mm) = block(
  width:w,height:h,fill:paper,above:0pt,below:0pt,
  align(center+horizon,display(sz,page-number(entry.page),color:tone)))
#let single(title,width,maximum) = context {
  let natural = measure(display(maximum,title),width:500mm).width
  let sz = calc.min(maximum,calc.floor(maximum/1pt*width/natural*2)/2*1pt)
  assert(sz>=14pt,message:"Check the contents title: "+title)
  box(display(sz,title,color:black))
}
#let range-label(entry,end,tone)=text(font:mono,size:9pt,fill:tone,
  page-number(entry.page)+"–"+page-number(end))
// The cover story appears only in the banner. Keep its source outside the story link.
#let hero = jump(feature,block(width:frame,height:42mm,fill:black,clip:true)[
  #point(55,-19,rotate(-12deg,box(width:101mm,height:101mm,picture(cover-art.die,width:101mm))))
  #point(4,4,label(feature.section,color:acid,size:11pt))
  #point(4,11,display(52pt,page-number(feature.page),color:white))
  #context {
    let compact = measure(display(20pt,feature.title),width:200mm).width > 50mm
    let headline = block(width:50mm,above:0pt,below:0pt)[
      #set par(leading:3pt)
      #display(if compact {16pt} else {20pt},feature.title,color:white)
    ]
    assert(measure(headline).height <= 12mm,message:"Check the cover banner title")
    point(4,if compact {27} else {30},headline)
  }
])
#let row(entry) = {
  let tone = tints.at(entry.template,default:black)
  let bg = (people:rgb("#ede6ff"),founders:rgb("#ffe1cd"),annual-picks:acid).at(
    entry.template,default:rgb("#f2f2ee"))
  let founder = entry.id == "ecos-team"
  let line = jump(entry,grid(columns:(15mm,1fr),gutter:2.5mm,align:horizon,
    folio-box(entry,bg,tone),
    [
      #label(entry.section,size:10pt,color:tone)
      #v(1.1mm)
      #single(entry.title,frame - 17.5mm,18pt)
      #if entry.id in ("people","annual-picks") {
        h(1fr)
        range-label(entry,if entry.id=="annual-picks" {item("credits").page - 1}
          else {entry.page+entry.pages - 1},tone)
      }
    ]))
  if founder {
    let next = item("ecos-milestones")
    grid(columns:(1fr,34mm),gutter:1mm,align:horizon,line,align(right,[
      #range-label(entry,next.page+next.pages - 1,tone)
      #v(1mm)
      #jump(next,box(fill:bg,inset:(x:1.75mm,y:1mm),
        text(size:10pt,weight:700,fill:tone)[Milestones / #next.page]))
    ]))
  } else {line}
}
#let project-heading(official-side) = {
  let tag = if official-side {
    open-guide(label([#guide.title / #guide-start],color:accent,size:10.3pt))
  } else {
    world-tour(label([External Projects · World Tour / #depart],color:accent,size:10.3pt))
  }
  grid(columns:if official-side {(auto,1fr,auto,auto)} else {(auto,1fr,auto)},gutter:2mm,align:horizon,
    label(projects.first().section,color:tints.spotlight,size:10pt),
    line(length:100%,stroke:.55pt+divider),
    ..(if official-side {(link(find-art("team-mark").source_url,ecos-mark(5.2mm)),tag)} else {(tag,)}))
}
#let project-link(entry,colors) = {
  let (bg,fg) = colors
  jump(entry,grid(columns:(15mm,1fr),gutter:2.5mm,align:horizon,
    folio-box(entry,bg,fg,sz:18pt,h:8.4mm),
    single(entry.title,frame - 17.5mm,17.5pt)))
}
#let stations(group) = block(width:100%,above:0pt,below:0pt)[
  #set par(spacing:0pt)
  #for (i, stop) in group.enumerate() {
    if i>0 {v(1.85mm)}
    let city=if stop.id=="lowrisc" {[Cambridge, UK]}else{stop.city}
    jump(stop,grid(columns:(13mm,1fr,auto),gutter:2mm,align:horizon,
      folio-box(stop,rgb(stop.tour_accent),white,sz:15pt,w:13mm,h:6.7mm),
      display(14pt,stop.at("short",default:stop.title),color:black),
      text(size:9.5pt,weight:550,fill:rgb("#46404b"),city)))
  }
]
#contents-page[
  #bookmark(item("contents"))
  #block(width:frame,height:215.9mm)[
    #at(0,[#display(42pt,[CONTENTS],color:black)#h(1fr)#display(30pt,issue.id,color:black)])
    #at(16,hero)
    #at(60,cover-credit(text(size:8.5pt,fill:rgb("#46404b"))[© #cover-owner / ECOS layout]))
    #let front = stories.slice(0,split).filter(e => e.at("toc_group",default:none)!="projects"
      and e.id not in ("ecos-milestones",feature.id))
    #for (i,entry) in front.enumerate() {
      at(70+i*16.4,row(entry))
    }
    #at(135.6,rule(color:divider,weight:.6pt))
    #at(140,project-heading(true))
    #for (i,entry) in official.enumerate() {
      at(149+i*11.5,project-link(entry,project-colors.at(entry.id)))
    }
  ]
]
#pagebreak(weak:true)
#contents-page[
  #block(width:frame,height:215.9mm)[
    #at(0,project-heading(false))
    #at(8,grid(columns:(1fr,1fr),gutter:4mm,stations(tour.slice(0,7)),stations(tour.slice(7))))
    #let tail = stories.slice(split)
    #let school = tail.filter(s => s.at("toc_group",default:none) == "classroom")
    #at(69.4,rule(color:divider,weight:.6pt))
    #at(73.7,label(school.first().section,color:sea,size:10pt))
    #for (i,entry) in school.enumerate() {
      at(80+i*11.5,project-link(entry,(rgb("#dcf5ed"),sea)))
    }
    #at(104.6,rule(color:divider,weight:.6pt))
    #for (i,entry) in tail.filter(e=>e not in school).enumerate() {
      at(109.2+i*15.95,row(entry))
    }
  ]
]
