// One Student One Chip / Blit Issue 000. Editorial copy and diagrams: CC BY 4.0.
// Photographs and the project mark retain their original rights.
#import "/templates/journal.typ": journal
#let page-body=journal.with("campus")
#import "../layout.typ": *
#let story = item("osoc")
#let course = json("../osoc.json")
#let blue = rgb("#114fcb")
#let navy = rgb("#102951")
#let bright = rgb("#ffcf36")
#let cloud = rgb("#e6efff")
#let muted = rgb("#3d506b")
#let mist = rgb("#b9d7ff")
#let sky = rgb("#77b5ff")
#let pos(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,body))
#let tag(body,c:blue,s:8.6pt) = text(font:mono,size:s,weight:700,fill:c,top-edge:"cap-height",bottom-edge:"baseline",body)
#let face(body,sz,c:navy) = big("Anton",sz,body,color:c)
#let para(body,sz:10.1pt,c:navy,lead:4.9pt) = {
  set par(leading:lead,spacing:5pt,justify:false)
  text(size:sz,fill:c,top-edge:"cap-height",bottom-edge:"baseline",body)
}
#let note(body,c:muted) = para(body,sz:8.55pt,c:c,lead:3.55pt)
#let src(key,body) = source("osoc-"+key,body)
#let art(key) = find-art("osoc-"+key)
#let origin(key,body) = link(art(key).reference_url,body)
#let cut(key,w,h,full,x,y) = {
  let meta=art(key)
  assert(x>=0 and y>=0 and x+w<=full+.001 and y+h<=full*meta.dimensions.last()/meta.dimensions.first()+.001)
  link(meta.source_url, block(width:w*1mm,height:h*1mm,clip:true,above:0pt,below:0pt)[
    #point(-x,-y,picture(meta.id,width:full*1mm,height:full*meta.dimensions.last()/meta.dimensions.first()*1mm,fit:"contain"))
  ])
}
#let sep(y,c:blue) = pos(0,y,136,line(length:136mm,stroke:.65pt+c))
#let wordbar(key,words,c:blue) = src(key,text(fill:c,weight:700,words))
#let lamps() = {
  let bits=(0,0,1,1,0,1,1,1)
  grid(columns: (1fr,)*8, column-gutter: 1.55mm,
    ..bits.map(n=>align(center,[
      #box(width:6.6mm,height:6.6mm,radius:1mm,inset:0pt,fill:if n==1 {bright} else {rgb("#263e68")},align(center+horizon,circle(radius:1.4mm,fill:if n==1 {rgb("#fff7c4")} else {rgb("#577096")})))
      #v(1.5mm)
      #tag(str(n),c:white,s:9pt)
    ])))
}

// The opening photograph is documentary. The student exercise is a separate example.
#page-body(story.section,[Open education],fill:blue,dark:true,tint:bright)[
  #bookmark(story)
  #map-return(bright)
  #pos(-16,-1.2,168,cut("zurich",168,120,168,0,3))
  #pos(0,110.3,110,box(fill:bright,inset:(x:2.7mm,y:1.8mm),tag([ZURICH   /   FEB 2026],c:navy)))
  #pos(0,123.1,136,note([Undergraduates explain their work at the EFCL Winter School. #h(1fr)#origin("zurich",strong[Photo © ECOS Team])],c:white))
  #pos(0,134,136,face([ONE STUDENT],58pt,c:white))
  #pos(0,157.8,136,face([ONE CHIP],58pt,c:bright))
  #pos(107,155.5,29,align(right,box(width:25mm,height:25mm,fill:white,inset:2.65mm,align(center+horizon,origin("mark",picture("osoc-mark",width:19.6mm))))))
  #pos(0,184.7,136,para([How do you get from eight lights on a screen to a processor you can hold in your hand?],sz:15pt,c:white,lead:5.6pt))
  #sep(204,c:sky)
  #pos(0,208,136,[#text(size:10pt,fill:white,weight:700)[By #editorial]#h(1fr)#origin("mark",text(size:8.6pt,fill:white)[Project mark © One Student One Chip])])
]
#pagebreak(weak:true)
#page-body(story.section,[One Student One Chip],tint:blue)[
  #pos(0,0,136,face([It starts with a question],34pt))
  #pos(0,17.8,136,para([*Your processor has added the numbers from 1 to 10. You see 55 in a register. How would you show a friend?*],sz:14pt,lead:5.4pt))
  #pos(0,35,136,cut("founders",136,51,142.4,3.55,25.5))
  #pos(0,88.7,136,note([The first five students with their NutShell boards. #h(1fr)#origin("founders",strong[Photo © One Student One Chip])]))
  #pos(0,99,65,[
    #display(16pt,[The gap after class],color:blue)
    #v(2.4mm)
    #para[You can pass a computer architecture exam without ever finding out whether your own processor works in silicon. In August 2019, the University of Chinese Academy of Sciences and the Institute of Computing Technology, CAS, launched One Student One Chip to close that gap.

      Five undergraduates built a processor together. Their chip ran GNU/Linux and printed the university logo on a terminal.]
  ])
  #pos(70,98.4,66,block(fill:navy,inset:3.55mm,radius:0pt)[
    #tag([F6   /   THE FIRST OUTPUT],c:bright)
    #v(3mm)
    #lamps()
    #v(2.6mm)
    #note([Bit 7 to bit 0  /  Expected in simulation],c:mist)
    #v(2.8mm)
    #para([Send 55 to eight simulated LEDs. Now reuse the register for another sum. Will the lights change? In #wordbar("F",[this exercise],c:bright), a separate output register holds the pattern until the next LED write.],sz:9.65pt,c:white,lead:4pt)
  ])
  #sep(166)
  #pos(0,171,52,cut("class",52,32,73,9.2,6.4))
  #pos(0,205.6,54,note([Astana, Dec 2025. #origin("class",strong[© ECOS Team])]))
  #pos(57,171,79,[
    #display(15.5pt,[The next teachers],color:blue)
    #v(2.2mm)
    #para([All five came back to mentor the next cohort. Today, One Student One Chip (OSOC) is an open-source processor design program within ECOS. A student asking for help learns to show a failing test and explain what should have happened.],sz:9.8pt,lead:4.2pt)
  ])
  #pos(57,209,79,note([#wordbar("start",[Project overview])   /   #wordbar("history",[First cohorts])   /   #wordbar("home",[OSOC])]))
]

// A two-page field guide. The stage letters, tasks and links share one ordered record.
#let symbol(id,t) = {
  let pen=.75pt+t
  let pin(x,y)=point(x,y,circle(radius:.8mm,fill:t))
  block(width:26mm,height:9mm,above:0pt,below:0pt)[
    #if id=="F" {
      for (j,n) in (0,0,1,1,0,1,1,1).enumerate(){
        point(j*3.18+.6,2,rect(width:2.1mm,height:4.8mm,fill:if n==1 {t} else {none},stroke:pen))
      }
    } else if id=="E" {
      for j in range(4){
        let yp=1+j*2.05
        for (k,len) in (3,6,3,5,5).enumerate(){
          let left=(0,3.7,10.4,14.1,19.8).at(k)
          point(if calc.odd(j) {25 - left - len} else {left},yp,rect(width:len*1mm,height:1.35mm,fill:t))
        }
      }
    } else if id=="D" {
      point(0,1,tag([0110 1100],c:t,s:9.2pt))
      point(0,5.5,tag([0001 0011],c:t,s:9.2pt))
    } else if id=="C" {
      point(0,4.2,line(length:25mm,stroke:pen))
      for j in range(4) {
        let x=j*6.5+2.6
        let low=calc.odd(j)
        point(x,if low {4.2} else {2.4},line(end:(0mm,1.8mm),stroke:pen))
        point(x - 2,if low {6} else {0},rect(width:4mm,height:2.4mm,fill:if low {none} else {t},stroke:pen))
      }
    } else if id=="B" {
      for i in range(3){
        for j in range(3){
          point((i+j)*5,1+i*2.7,rect(width:4mm,height:1.6mm,fill:if j==0 {t} else {none},stroke:pen))
        }
      }
    } else if id=="A" {
      for i in range(3){
        point(0,1+i*2.7,rect(width:6mm,height:1.8mm,fill:t))
        point(19,1+i*2.7,rect(width:6mm,height:1.8mm,stroke:pen))
        point(6.5,1.9+i*2.7,line(end:(12mm,(((i+1)-calc.floor((i+1)/3)*3)-i)*2.7mm),stroke:pen))
      }
    } else {
      for i in range(3){pin(5+6.4*i,3.6)}
    }
  ]
}
#let entry(row,y,right:false) = {
  let accent=if right {navy} else {blue}
  let link-color=blue
  sep(y,c:if right {rgb("#7192bd")} else {rgb("#99b5df")})
  pos(0,y+3.3,26,block(width:26mm,height:43.4mm,fill:accent)[
    #point(0,4,block(width:26mm,align(center,face(row.stage,51pt,c:if right {white} else {bright}))))
    #point(2.2,29,scale(x:84%,y:84%,origin:left+top,symbol(row.stage,if right {bright} else {white})))
  ])
  pos(31,y+4,105,display(17.6pt,row.title,color:navy))
  pos(31,y+13,105,para(row.body,sz:10.1pt,lead:4.4pt))
  pos(31,y+31.5,105,block(width:105mm,fill:if right{white}else{cloud},inset:(x:1.6mm,y:1.3mm),para(if row.stage=="B" {wordbar("timing",row.check)} else {strong(row.check)},sz:9.45pt,lead:3.5pt,c:accent)))
  pos(31,y+44,105,[#src(row.entry,tag([#row.link  →],c:link-color,s:8.6pt))])
}
#pagebreak(weak:true)
#page-body(story.section,[OSOC   /   Course map],tint:blue)[
  #pos(0,0,136,[
    #box(fill:bright,inset:(x:2.3mm,y:1.5mm),tag([#course.version],c:navy,s:10pt))
    #h(2mm)#tag([SEVEN STAGES])
    #h(1fr)#wordbar("study",[Full syllabus →])
  ])
  #pos(0,11,136,face([The road to silicon],35pt))
  #pos(0,29,136,para([*You can reach a first layout in E.* Later stages revisit the same machine with harder questions. Follow the links to the course materials.],sz:11.4pt,lead:4.4pt))
  #for (i,row) in course.stages.slice(0,3).enumerate() {entry(row,53.5+i*53.5)}
]
#pagebreak(weak:true)
#page-body(story.section,[OSOC   /   Course map],fill:rgb("#f2f7ff"),tint:blue)[
  #for (i,row) in course.stages.slice(3).enumerate(){entry(row,i*53.5,right:true)}
]

// Diagram geometry is deliberately schematic. The highlighted design is arbitrary.
#let multi-die() = {
  let edge=rgb("#80abff")
  let tile=rgb("#2056ad")
  block(width:74mm,height:74mm,fill:rgb("#0b2146"),stroke:.75pt+edge)[
    #for j in range(17){
      let z=5.5+3.8*j
      for h in (1.55,70.55) {
        point(z,h,rect(width:2mm,height:1.9mm,fill:edge))
        point(h,z,rect(width:1.9mm,height:2mm,fill:edge))
      }
    }
    #for i in range(9){
      let sel=i==4
      let x=5.45+21.5*calc.rem(i,3)
      let y=5.45+21.5*calc.floor(i/3)
      let color=if sel {navy} else {white}
      point(x,y,block(width:20mm,height:20mm,fill:if sel {bright} else {tile})[
        #point(2,2,tag("0"+str(i+1),c:color,s:10pt))
        #point(15,2.2,circle(radius:1.16mm,stroke:.75pt+color,fill:if sel {color} else {none}))
        #for k in range(3) {
          let wid=4+calc.rem(3*i+2*k,7)
          let y0=9+k*3.2
          point(2,y0,rect(width:wid*1mm,height:2.2mm,fill:if sel {navy} else {edge}))
          point(3+wid,y0,rect(width:(15 - wid)*1mm,height:2.2mm,fill:if sel {rgb("#a8730b")} else {navy}))
        }
      ])
    }
  ]
}
#pagebreak(weak:true)
#page-body(story.section,[One Student One Chip],dark:true,fill:navy,tint:bright)[
  #pos(0,0,136,[#tag([STUDENT PROFILE    /    COHORT 02],c:bright)#h(1fr)#tag([2020–21],c:white)])
  #pos(0,9,136,face([Nine designs on one die],34pt,c:white))
  #pos(0,27,136,para([*Yuheng Yang wanted to build his own processor. Eight other designs would share the same piece of silicon.*],sz:13.4pt,c:white,lead:4pt))
  #pos(0,46,74,multi-die())
  #pos(81,46,55,[
    #tag([MULTI-DESIGN DIE],c:bright)
    #v(3.2mm)
    #display(20pt,[Choose one],color:white)
    #v(2.6mm)
    #para([Five universities contributed nine processor designs. To run a program, the team could select any one of them.],c:white,lead:4.7pt)
    #v(3.2mm)
    #para([Imagine running the sum on design *05*, then switching to *02*. The same test now runs on a different processor.],c:white,lead:4.7pt)
    #v(3mm)
    #note([The numbers are examples. They don’t identify individual students.],c:mist)
  ])
  #pos(0,124,136,note([Blit schematic   /   Each block stands for a design. The arrangement is illustrative.],c:mist))
  #sep(133,c:sky)
  #pos(0,139,136,display(18pt,[Who decides whether it works?],color:bright))
  #pos(0,151,66,para([When Yang saw what the first five students had built together, he signed up for the next round. The assignment had changed. Each student would now design an entire processor core.

    From August to December 2020, Yang designed and implemented a RISC-V processor and ported a real-time operating system to it.],c:white))
  #pos(70,151,66,para([Yang could ask his classmates for help. He still had to build a test environment and decide what evidence would convince him that his processor worked.

    Try that question on the eight LEDs. A test that ends when the lights show 55 misses a possible bug. Reuse the source register, then look again. Did the lights stay on the same pattern?],c:white))
  #sep(205,c:sky)
  #pos(0,209,136,[#src("yang",tag([READ YANG’S STORY   /   UCAS  →],c:bright))#h(1fr)#text(size:8.5pt,fill:mist)[Second cohort   /   Archive]])
]
#pagebreak(weak:true)
#page-body(story.section,[One Student One Chip],tint:blue)[
  #pos(0,0,136,face([The test in Beijing],33.5pt))
  #pos(0,18,136,cut("beijing",136,65,136,0,31))
  #pos(0,86,136,note([Beijing, March 2025. Olzhas’s processor passed its test. #h(1fr)#origin("beijing",strong[Photo © ECOS Team])]))
  #pos(0,95,66,para([At Nazarbayev University in Kazakhstan, Olzhas designed a processor with Professor Nursultan Kabylkas as his mentor. After fabrication, the team joined OSOC in Beijing to debug the chip.],sz:10pt))
  #pos(70,95,66,para([Nine months later, Astana hosted OSOC’s first international bootcamp. By #wordbar("reach",[March 2026],c:blue), more than 17,000 students from over 1,200 schools worldwide had registered for the program.],sz:10pt))
  #sep(126)
  #pos(0,131,136,[
    #tag([COHORT 03   /   2021],c:blue)#h(1fr)#wordbar("history",[OSOC archive  →])
  ])
  #pos(0,141,91,grid(columns:(31mm,32mm,28mm),
    ..(("760","applicants"),("168","universities"),("50+","at tapeout")).map(p=>[
      #face(p.first(),25pt,c:navy)
      #v(2.5mm)
      #text(size:9.5pt,weight:700,fill:blue,p.last())
    ])))
  #pos(0,161.5,86,para([More than 50 students sent designs for fabrication. Across the cohort, 27 front-end teaching assistants helped students work through design problems.],sz:9.35pt,lead:3.7pt))
  #pos(92,140.4,44,cut("board",44,29.5,149.8,3.7,50.4))
  #pos(89.5,172,49,origin("board",note([Board © One Student One Chip])))
  #pos(0,181,136,block(fill:bright,width:136mm,inset:(x:3mm,y:2.9mm))[
    #display(14pt,[Your first step],color:navy)#h(1fr)#jump(tour.first(),tag([WORLD TOUR / #tour.first().page →],c:navy))#h(4mm)#src("join",tag([SIGN UP  →],c:navy))#h(3mm)#src("access",tag([FAQ  →],c:navy))
    #v(2.4mm)
    #para([Registration and study are free. After the preliminary work, #wordbar("admission",[request an admission review (E9)],c:navy). Free fabrication is for enrolled students and depends on design review and available shuttle space.],sz:9.65pt,lead:4.1pt)
  ])
]
