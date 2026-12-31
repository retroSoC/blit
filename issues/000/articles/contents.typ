#import "../layout.typ": *
#let feature = item(issue.cover_story)
#let r1 = item("retrosoc")
#let projects = stories.filter(s => s.at("toc_group",default:none) == "projects")
#let split = stories.position(entry => entry == projects.last()) + 1
#let compact-index = split > 5
#let expanded = split > 4
#let tints = (people:plum,annual-picks:rgb("#304000"),founders:rgb("#a4390a"),briefs:rgb("#b5202a"),feature:plum,spotlight:rgb("#7933a9"),classroom:sea,tools:ink,
  deep-dive:rgb("#185373"),workshop:rgb("#005879"),hardware:rgb("#14774b"),community:rgb("#006349"))
#let project-group(entries) = {
  rule(color:rgb("#807e82"),weight:.48pt)
  v(1.2mm)
  grid(columns:(auto,1fr,auto,auto),gutter:2mm,align:horizon,
    label(entries.first().section,color:tints.spotlight,size:10pt),
    line(length:100%,stroke:.45pt + rgb("#c9c6c3")),
    link(find-art("team-mark").source_url,ecos-mark(5.2mm)),
    open-guide(box[
      #label(guide.title,color:rgb("#a43c09"),size:10.3pt)
      #h(.7mm)#label([#"/"  #guide-start],color:black,size:10.3pt)
    ]))
  v(1.25mm)
  set par(spacing:0pt)
  let colors = (factory:(rgb("#101536"),rgb("#ffdf48")),studio:(rgb("#114bd7"),white),ecc:(rgb("#252628"),rgb("#ff924e")),ics55:(rgb("#ffe6e1"),rgb("#b8222a")),retrosoc:(acid,tints.spotlight),osoc:(rgb("#dceaff"),rgb("#1354b6")))
  let hints = (factory:item("factory").deck,studio:item("studio").deck,ecc:[From RTL to GDS],ics55:[Inside a process kit],retrosoc:[Six designs, two profiles],osoc:[Students build their own CPUs])
  for (i,project) in official.enumerate() {
    let (paper, tone) = colors.at(project.id,default:(ink,white))
    if i > 0 {v(.69mm)}
    jump(project,grid(columns:(15mm,1fr,auto),gutter:2.5mm,align:horizon,
      block(width:15mm,inset:(y:.91mm),fill:paper,align(center,display(16pt,page-number(project.page),color:tone))),
      display(14pt,project.title,color:black),
      text(size:9.1pt,fill:rgb("#49434d"),hints.at(project.id,default:project.deck))))
  }
  v(1mm)
}
#let row(entry) = {
  let tone = tints.at(entry.template,default:black)
  rule(color:rgb("#807e82"),weight:.48pt)
  v(if entry.page>r1.page {.68mm} else if compact-index {0.28mm} else {1.4mm})
  if entry.id == "ecos-team" {
    let next = item("ecos-milestones")
    grid(columns:(1fr,33mm),gutter:1mm,
      jump(entry,grid(columns:(15mm,1fr),gutter:2.5mm,
        block(fill:rgb("#ffe1cd"),width:15mm,inset:(y:2mm),align(center,display(20pt,page-number(entry.page),color:tone))),
        [#label(entry.section,size:10pt,color:tone)
         #v(.8mm)
         #display(15.3pt,entry.title,color:black)
         #v(.62mm)
         #text(size:9.4pt,entry.deck)]
      )),
      align(right,[
        #text(font:mono,size:8.6pt,fill:tone)[#page-number(entry.page)–#page-number(next.page+next.pages - 1)]
        #v(1.8mm)
        #link((page:next.page,x:0pt,y:0pt),box(fill:rgb("#ffe1cd"),inset:(x:1.75mm,y:1.24mm),text(size:10pt,weight:700,fill:tone)[Milestones / #next.page]))
      ]))
    v(.5mm)
    return
  }
  jump(entry,grid(columns:(15mm,1fr),gutter:2.5mm,
    block(fill:if entry.template == "people" {rgb("#ede6ff")} else if entry.template == "founders" {rgb("#ffe1cd")} else if entry.id in ("layout","retrosoc","annual-picks") {acid} else {rgb("#f2f2ee")},
          width:15mm,inset:(y:2mm),align(center,display(20pt,page-number(entry.page),color:tone))),
    [
      #label(entry.section, size:10pt,color:tone)
      #v(if entry.page>r1.page {.66mm} else if compact-index {.45mm} else {1.15mm})
      #display(15.3pt,entry.title,color:black)#if entry.id in ("people","ecos-team","annual-picks") {
        h(1fr)
        text(font:mono,weight:400,fill:tone,size:8.6pt,page-number(entry.page)+"–"+page-number(if entry.id=="annual-picks" {item("credits").page - 1} else {entry.page+entry.pages - 1}))
      }
      #v(if entry.page>r1.page {.49mm} else if compact-index {.36mm} else {.8mm})
      #text(size:9.4pt,entry.deck)
    ]))
  v(if entry.page>r1.page {.54mm} else if compact-index {.35mm} else {1.2mm})
}
#page-body([Front Matter], [Special edition],tint:black)[
  #bookmark(item("contents"))
  #display(42pt,[CONTENTS],color:black)#h(1fr)#display(30pt,issue.id,color:black)
  #v(2mm)
  #jump(feature,block(width:100%,height:if compact-index {24mm} else if expanded {48mm} else {60mm},fill:black,clip:true)[
    #point(51,-9,rotate(-12deg,picture(cover-art.die,width:101mm)))
    #point(4,if compact-index {2.7} else {5},label(feature.section,color:acid,size:11pt))
    #point(4,if compact-index {8.15} else if expanded {11} else {14},display(if compact-index {28.5pt} else if expanded {46pt} else {56pt},page-number(feature.page),color:white))
    #point(4,if compact-index {17.3} else if expanded {26} else {33},block(width:39mm,display(if compact-index {14pt} else if expanded {15.5pt} else {17pt},feature.title,color:white)))
    #point(24,10.6,label([Read the layout],color:acid))
  ])
  #v(.8mm)
  #die-credit[Four details from the cover, explained inside.]
  #v(2mm)
  #let front = stories.slice(0,split).filter(r => r.id != "ecos-milestones")
  #for entry in front.filter(x => x.at("toc_group",default:none) != "projects") {row(entry)}
  #project-group(projects)
  #v(1fr)
  #block(fill:black,width:100%,inset:3.5mm)[
    #label([Inside R1   /   Choose a chapter],color:acid,size:10.5pt)
    #v(2mm)
    #grid(columns:(1fr,1fr,1fr),gutter:2.6mm,
      ..supplement.chapters.map(c=>{
        let n = r1.page+c.offset
        link((page:n,x:0pt,y:0pt),box[
          #display(12pt,page-number(n),color:acid)#h(1.6mm)#text(size:10pt,fill:white,c.label)
        ])
      }))
  ]
]
#pagebreak(weak:true)
#page-body([Front Matter], [From silicon to the bench],tint:black)[
  #set par(spacing: 4.9pt, leading: 4.2pt)
  #let accent = rgb("#aa4119")
  #grid(columns:(auto,1fr,auto),gutter:2mm,align:horizon,
    label([Project Spotlight],color:tints.spotlight,size:10pt),
    line(length:100%,stroke:.45pt+rgb("#c9c6c3")),
    world-tour(label([External Projects · World Tour / #depart],color:accent,size:10.3pt)))
  #v(1.5mm)
  #let stations(group) = block(width:100%,above:0pt,below:0pt)[
    #for (i, stop) in group.enumerate() {
      if i>0 {v(.48mm)}
      let tone=rgb(stop.tour_accent)
      jump(stop,grid(columns:(13mm,1fr,auto),gutter:2mm,align:horizon,
        block(width:13mm,inset:(y:.57mm),fill:tone,align(center,display(15pt,page-number(stop.page),color:white))),
        display(14pt,stop.at("short",default:stop.title),color:black),
        text(size:9.5pt,weight:550,fill:rgb("#46404b"),if stop.id=="lowrisc" {[Cambridge, UK]}else{stop.city})))
    }
  ]
  #grid(columns:(1fr,1fr),gutter:4mm,stations(tour.slice(0,7)),stations(tour.slice(7)))
  #v(1.45mm)
  #let tail = stories.slice(split)
  #let school = tail.filter(s => s.at("toc_group",default:none) == "classroom")
  #for entry in tail {
    if entry in school {
      if entry == school.first() {
        rule(color:rgb("#807e82"),weight:.48pt)
        v(1.25mm)
        label(entry.section,color:sea,size:10pt)
        v(1.05mm)
        for story in school {
          jump(story, grid(columns:(15mm,1fr),gutter:2.5mm,align:horizon,
            block(fill:rgb("#dcf5ed"),width:15mm,inset:(y:.9mm),
              align(center,display(15pt,page-number(story.page),color:sea))),
            display(15pt,story.title,color:black)))
          v(.95mm)
        }
      }
    } else {row(entry)}
  }
  #v(1fr)
  #rule(color:black,weight:1.5pt)
  #v(1.3mm)
  #small[*At the bench*   /   Try the LED lab, then trace the circuit through the tools.]
]
