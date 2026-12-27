// ECOS guide for Blit. Editorial text and diagram © Blit Editorial Team / CC BY 4.0.
// The original ECOS mark and the T1 image retain ECOS Team rights.
#import "../layout.typ": *
#let night = rgb("#171918")
#let milk = rgb("#fbf8ef")
#let hot = rgb("#ff710d")
#let rust = rgb("#ac3b0b")
#let wire = rgb("#dc510c")
#let lead = rgb("#384340")
#let zinc = rgb("#c0c5bf")
#let hair = rgb("#aea998")
#let at(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,body))
#let tag(body,c:night,s:8.7pt) = text(font:mono,weight:600,size:s,fill:c,ligatures:false,
  top-edge:"cap-height",bottom-edge:"baseline",body)
#let cut(x,y,w,c,weight:.65pt) = point(x,y,line(length:w*1mm,stroke:weight+c))
#let fit(w,body) = context {
  let ratio = w*1mm/measure(body).width
  scale(x:ratio*100%, y:ratio*100%,origin:top+left,body)
}
#let heading-line(title) = {
  show heading: it => []
  place(top+left,heading(level:1,bookmarked:true, gateway.section+" / "+title))
}
#let end = official.last().page+official.last().pages - 1
#let registration(x,y,c) = {
  point(x - 1.15,y,line(length:2.3mm,stroke:.6pt+c))
  point(x,y - 1.15,line(angle:90deg,length:2.3mm,stroke:.6pt+c))
}
#let run-head(dark) = {
  let c=if dark {milk} else {night}
  let accent=if dark {hot} else {rust}
  at(12,9.4,144,[
    #box(width:2.9mm,height:2.9mm,fill:hot)#h(1.8mm)#label([PROJECT SPOTLIGHT],color:c,size:10.5pt)
    #h(2mm)#tag(if dark {[#"/"   ECOS TEAM]} else {[#"/"   ECOS MAP]},c:accent)
    #h(1fr)#label([BLIT  /  #issue.id],color:c,size:10pt)
  ])
  cut(12,16.8,144,if dark {rgb("#605e56")} else {hair})
  at(12,237.8,144,[
    #if dark [#display(13pt,str(guide-start),color:c)#h(1fr)] else [#tag([BLIT   /   OPEN SILICON MONTHLY],s:8pt)#h(1fr)]
    #if dark [#tag([BLIT   /   OPEN SILICON MONTHLY],c:zinc,s:8pt)] else [#display(13pt,str(guide-start+1),color:c)]
  ])
}
#let block-page(color,body) = {
  set page(fill:color,margin:0mm)
  set text(font:sans,size:10pt,fill:night,hyphenate:false)
  set par(leading:4pt,spacing:0pt)
  block(width:168mm,height:252mm,above:0pt,below:0pt,body)
}

#block-page(night)[
  #heading-line(guide.title)
  #run-head(true)
  #point(11,24,fit(92,big("Anton",67pt,[ECOS],color:hot)))
  #point(114,24.5,link(find-art("team-mark").source_url,ecos-mark(41.5mm)))
  #point(11.5,72,fit(144,big("Anton",34pt,[OFFICIAL PROJECTS],color:milk)))
  #let shot = find-art("factory-t1")
  #let hshot = 150*shot.dimensions.last()/shot.dimensions.first()
  #let top-y = 107
  #at(9,top-y - 7,150,[
    #tag([01   /   DIE LAYOUT],c:hot)
    #h(1fr)#tag([02   /   PACKAGED CHIP],c:hot)
  ])
  #point(9,top-y,link(shot.source_url,picture(shot.id,width:150mm)))
  #for x in (6.5,161.5) {
    for y in (top-y - 2,top-y + hshot+2) {registration(x,y,hot)}
  }
  #at(9,top-y+hshot+2.6,150,[
    #text(fill:zinc,size:8.6pt)[#link(shot.reference_url,strong[© ECOS Team])   /   ECOS T1, first open 55 nm shuttle.]
    #h(1fr)#tag([ECOS55-2512],c:hot,s:8.2pt)
  ])
  #at(12,192,144,[
    #display(20pt,[What’s inside the package?],color:milk)
    #v(3mm)
    #text(size:11pt,fill:zinc)[The fine lines on the left connect circuits on ECOS T1. The silver pins on the right connect that same chip to a board. Six projects offer six ways into chip design.]
  ])
  #point(12,220,open-guide(map:true,block(width:144mm,height:12mm,inset:(x:3.3mm),fill:hot,align(horizon)[
    #label([EXPLORE THE ECOSYSTEM],color:night,size:12pt)
    #h(1fr)#tag([#official.len() PROJECTS   /   #guide-start–#end],s:9pt)
    #h(4mm)#display(14pt,[#(guide-start+1)  →],color:night)
  ])))
]
#pagebreak(weak:true)

// Orange traces denote an action. The output is a project map, not a process flow.
#let glyph(id) = box(width:11mm,height:11mm)[
  #let l(x,y,u,v,c:night,wt:.95pt)=point(x,y,line(end:((u - x)*1mm,(v - y)*1mm),stroke:(paint:c,thickness:wt,cap:"round")))
  #let bar(x,y,w,h,c:night) = point(x,y,rect(width:w*1mm,height:h*1mm,fill:c))
  #let loop(x,y,w,h)=point(x,y,rect(width:w*1mm,height:h*1mm,stroke:1pt+night))
  #if id=="osoc" {
    point(.3,1,polygon((0mm,2.8mm),(5.2mm,0mm),(10.4mm,2.8mm),(5.2mm,5.6mm),stroke:1pt+night,fill:rgb("#ffcf9e")))
    l(2,5,2,8); l(2,8,5.5,9.9); l(5.5,9.9,9,8); l(9,8,9,5)
    l(10.6,3.8,10.6,7.5,c:wire)
  } else if id=="factory" {
    point(.6,.6,circle(radius:5mm,stroke:1pt+night))
    for x in (3.6,7.6) {
      l(x,1.2,x,10); l(1.2,x,10,x)
    }
    bar(4.25,4.25,2.7,2.7,c:hot)
  } else if id=="studio" {
    loop(.3,1.3,10.4,8.4)
    l(.3,3.5,10.7,3.5); l(3.2,3.5,3.2,9.7)
    l(5,5,6.4,6.6,c:wire); l(6.4,6.6,5,8,c:wire); l(7.3,8,9,8)
  } else if id=="ecc" {
    for (x,y) in ((.5,1),(.5,7),(7.7,4)) {loop(x,y,2.8,2.8)}
    l(3.3,2.4,5.4,2.4); l(3.3,8.4,5.4,8.4)
    l(5.4,2.4,5.4,8.4); l(5.4,5.4,7.7,5.4)
    bar(4.5,4.5,1.8,1.8,c:hot)
  } else if id=="retrosoc" {
    loop(2,2,7,7)
    for v in (3.2,5.5,7.8) {
      l(v,.3,v,2); l(v,9,v,10.7); l(.3,v,2,v); l(9,v,10.7,v)
    }
    bar(3.2,3.2,2.3,4.6,c:hot);bar(6.3,3.2,1.5,2);bar(6.3,6,1.5,1.8)
  } else {
    for y in (7.2,5,2.8) {
      point(.3,y - 2.6,polygon((0mm,2.6mm),(5.2mm,0mm),(10.4mm,2.6mm),(5.2mm,5.2mm),
        fill:if y==2.8 {rgb("#ffb66e")} else {milk},stroke:.9pt+night))
    }
  }
]
#let node(id,x,y,role,title,details) = {
  let r=item(id)
  point(x,y,jump(r,block(width:59mm,height:37mm,above:0pt,below:0pt)[
    #cut(0,0,59,night,weight:1pt)
    #point(0,3.1,glyph(id))
    #point(14,4.8,tag(role,c:rust,s:8.1pt))
    #at(14,9,45,[
      #tag([P. #r.page  →],s:8.6pt)
    ])
    #point(0,16.1,display(16.2pt,title,color:night))
    #at(0,22.5,59,[
      #set par(leading:3.25pt)
      #text(size:9.45pt,fill:lead,details)
    ])
    #cut(0,37,59,hair)
  ]))
}
#let across(y,verb,reverse:false) = {
  let left-x=73.3
  let right-x=94.7
  let tip=if reverse {left-x} else {right-x}
  point(left-x,y,line(length:(right-x - left-x)*1mm,stroke:1.35pt+wire))
  point(tip,y,polygon((0mm,0mm), (if reverse {2.4mm} else {-2.4mm},-1.45mm),
    (if reverse {2.4mm} else {-2.4mm},1.45mm),fill:wire))
  point(if reverse {right-x - .8} else {left-x - .8},y - .8,circle(radius:.8mm,fill:wire))
  at(71.5,y - 6,25,align(center, text(size:9.65pt,fill:rust,weight:700,verb)))
}
#let along(x,y,body,up:false) = {
  point(x,y,line(angle:90deg,length:13.6mm,stroke:1.35pt+wire))
  point(x - .8,if up {y+12.8} else {y - .8},circle(radius:.8mm,fill:wire))
  let d=if up {2.4mm} else {-2.4mm}
  point(x,if up {y} else {y+13.6},polygon((0mm,0mm),(-1.45mm,d),(1.45mm,d),fill:wire))
  point(x+3.3,y+4.5,text(size:9.6pt,weight:670,fill:rust,body))
}
#block-page(milk)[
  #heading-line(guide.map_title)
  #run-head(false)
  #point(11.7,22.3,fit(144,display(28pt,[ECOS OPEN SILICON #text(fill:rust)[ECOSYSTEM]],color:night)))
  #at(12,37,144,[
    #set par(leading:4.2pt)
    #text(size:11.3pt,fill:lead)[Who supplies the cells for a design? Which tool places them? Start with any of the six projects and follow an arrow to see how they work together.]
  ])
  #at(12,50.5,144,[#tag([SELECT A PROJECT TO OPEN ITS STORY],c:rust,s:8.1pt)#h(1fr)#tag([0#official.len()  /  PROJECTS],c:lead,s:8.1pt)])
  #node("osoc",12,58,"EDUCATION",[One Student One Chip],[Design a CPU, test it in simulation and apply for a shared tapeout.])
  #node("factory",97,58,"IP & FABRICATION",[ECOS Factory],[Explore the IP Library, configure a memory and choose a shuttle.])
  #across(76.4,[students apply])
  #along(17.5,96.7,[team used Studio in Lahore])
  #node("studio",12,112,"DESKTOP TOOLS",[ECOS Studio],[Pick a project in Project Hub. Trace the flow graph and open Chip Viewer.])
  #node("ecc",97,112,"IMPLEMENTATION",[ECOS Chip Compiler],[Take a design through logic synthesis, cell placement and routing.])
  #across(130.4,[calls])
  #along(102.5,150.7,[supplies cell libraries to ECC],up:true)
  #node("retrosoc",12,166,"CHIP DESIGNS",[The retroSoC R1 Family],[Compare TINY and MINI, then see where the other designs fit on the roadmap.])
  #node("ics55",97,166,"PROCESS KIT",[ICsprout 55 nm PDK],[Read the cell and I/O libraries. Find metal layers in the technology LEF.])
  #across(184.4,[TINY targets])
  #at(12,208,144,[
    #set par(leading:3.2pt)
    #text(size:9.4pt,fill:lead)[#text(fill:rust,weight:750)[COURSE ACCESS]   Students need design approval and space on a shared run.]
    #v(2.1mm)
    #text(size:9.4pt,fill:lead)[#text(fill:rust,weight:750)[PROCESS CHOICE]   One R1 TINY configuration uses the 55 nm kit. Check the target for each design.]
  ])
  #cut(12,222,144,hair)
  #at(12,226,144,[
    #link((page:page-of(item("ecos-milestones"),offset:9),x:0pt,y:0pt),label([LAHORE WORKSHOP   /   #page-ref("ecos-milestones",offset:9)],size:9pt,color:lead))
    #h(1fr)#jump(gateway,label([START WITH ECC   /   #gateway.page  →],size:10pt,color:rust))
  ])
]
