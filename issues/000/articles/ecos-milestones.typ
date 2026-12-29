#import "../layout.typ": *
#import "/templates/sections/milestones.typ": *
#let a = item("ecos-milestones")
#let history = json("../milestones.json")
#let events = history.events
#let publication-day = history.founding_date.split("-").map(int)
#let founding-day = datetime(year:publication-day.at(0),month:publication-day.at(1),day:publication-day.at(2))
#let location(k) = (page:a.page+k,x:0pt,y:0pt)
#let topage(k,body) = link(location(k),body)
#import "/templates/journal.typ": journal
#let page-body=journal.with("journal")
#let paper-page(body) = page-body(a.section,[ECOS Team],fill:parchment,tint:burnt)[
  #set text(fill:carbon)
  #set par(leading:4.2pt,spacing:4pt)
  #block(width:frame,height:215.95mm)[#texture #body]
]
#let plate(id,x,y,w,h,angle,fit:"contain",mount:1.55,anchor:center+horizon,sticky:true,tab:.5,sticker:false) = {
  let total=w+2*mount
  let height=h+2*mount
  let photo=block(width:total*1mm,height:height*1mm)[
    #point(.55,.9,rect(width:total*1mm,height:height*1mm,fill:rgb("#73442B1A")))
    #point(.2,.45,rect(width:total*1mm,height:height*1mm,fill:rgb("#583B2616")))
    #point(0,0,rect(width:total*1mm,height:height*1mm,fill:white))
    #point(mount,mount,align(anchor,picture(id,width:w*1mm,height:h*1mm,fit:fit)))
    #if sticky {
      let length=calc.min(21,total*.4)
      tape(tab*total - length/2,-1.85,length,if angle > 0deg {-6deg} else {5deg})
    }
  ]
  let turned=rotate(angle,photo)
  point(x - mount,y - mount,turned)
  // Keep the source hit area inside the photo, clear of the neighboring dates.
  if sticker {
    point(x+w*.1,y+.5,link(find-art(id).reference_url,box(width:(w*.8)*1mm,height:(h - 1)*1mm)))
  }
}
#let path() = {
  // All five runs share one pen stroke. The two short marks at each bend point down.
  let parts=(curve.move(unit(-1,48)),)
  for r in range(5){
    let y=48+34*r
    let even=calc.even(r)
    let end=if even {130}else{6}
    let k=if even {1}else{-1}
    parts.push(curve.cubic(unit(if even{45}else{88},y+.32),unit(if even{90}else{40},y - .4),unit(end,y)))
    if r < 4 {
      parts.push(curve.cubic(unit(end+k*6.3,y),unit(end+k*8,y+2.7),unit(end+k*8,y+8)))
      parts.push(curve.line(unit(end+k*8,y+26)))
      parts.push(curve.cubic(unit(end+k*8,y+31.5),unit(end+k*5.5,y+34),unit(end,y+34)))
    }
  }
  point(0,0,sketch(..parts,tone:peach,weight:1.04mm))
  point(0,-.12,sketch(..parts,tone:rgb("#FFF0D3"),weight:.35mm))
  for r in range(4) {
    let x=if calc.even(r){138}else{-2}
    point(x - 1.7,48+34*r+15.5,sketch(curve.move(unit(0,0)),curve.line(unit(1.75,2.5)),curve.line(unit(3.34,.24)),tone:tangerine,weight:.56mm))
  }
  for (x,y,dir) in ((48,48,1),(91,82,-1),(41,116,1),(95,184,1)) {
    point(x - 1.3*dir,y - 1.35,sketch(curve.move(unit(0,0)),curve.line(unit(2*dir,1.4)),curve.line(unit(0,2.7)),tone:tangerine,weight:.46mm))
  }
  point(-1.45,46.9,circle(radius:1.15mm,fill:tangerine))
  point(130,182.3,sketch(curve.move(unit(0,1.7)),curve.line(unit(7.3,1.7)),curve.move(unit(4.4,0)),curve.line(unit(7.3,1.7)),curve.line(unit(4.6,3.4)),tone:tangerine,weight:.52mm))
}
#let node(n,c,y) = {
  let e=events.at(n - 1)
  point(c - 17,y - 4,topage(e.offset,block(width:34mm,height:16.7mm)[
    #point(2,0,stamp(e,w:30,h:8))
    #point(0,10.4,block(width:34mm,align(center)[
      #display(10.8pt,e.short,weight:700,color:carbon)#h(1.35mm)#type(8.2pt,str(a.page+e.offset),tone:burnt)
    ]))
  ]))
}
#let timeline = {
  bookmark(a)
  point(0,0,display(28pt,[ECOS TEAM],color:carbon))
  point(-.35,8.6,display(33.5pt,[MILESTONES],color:tangerine))
  dash(.1,18.1,57.1)
  point(69,1.2,block(width:67mm)[
    #hand(14.7pt,[Founded #founding-day.display("[day padding:none] [month repr:long] [year]")])
    #v(2mm)
    #set par(leading:3.4pt)
    #base(10pt,[We mark the publication of our first ECOS post as the beginning of our team.],tone:pencil)
  ])
  point(0,23.5,base(11.6pt,history.deck,bold:600))
  point(0,32.5,type(8.3pt,[2025    /    FOLLOW THE DATES  ↓],tone:lake))
  path()
  for (r,coords) in ((22,114),(114,22),(18,68,118),(118,68,18),(18,68,118)).enumerate() {
    for (col,c) in coords.enumerate(){
      let n=history.rows.slice(0,r).sum(default: 0)+col+1
      node(n,c,48+34*r)
    }
  }
  for (n,c,y,w,h,ang) in ((1,68,49,25.7,22.3,-5deg),(4,68,83,29,20.5,4deg),
    (6,93,108,18,13.5,-6deg),(9,93,140.7,17.5,13.13,4deg),
    (10,43,140.4,17.75,13.05,-5deg),(12,43,174.9,18,12,6deg)){
    plate(events.at(n - 1).sticker,c - w/2,y - h/2,w,h,ang,mount:1,sticker:true)
  }
  point(4,100.2,type(8.3pt,[2026    /    FIELD NOTES],tone:lake))
  point(0,202.6,base(9pt,[Dates mark publication. Tap a title to read the story or a photo for its source.],tone:pencil))
  point(0,209.5,block(width:frame)[
    #link(find-art(events.first().images.first()).source_url,base(8.4pt,[© ECOS Team],bold:700))
    #base(8.4pt," / ",tone:lake)
    #for (j,n) in (1,4,6,9,10,12).enumerate(){
      let e=events.at(n - 1)
      if j > 0 {h(2.7mm)}
      link(e.source,base(8.4pt,("C1","Award","Chip","Lahore","Display","Wafer © MaxClerkwell").at(j),tone:lake,bold:600))
    }
  ])
}

// SPDX-License-Identifier: CC-BY-4.0
// English manuscript. One pair of columns per report, in publication order.
#let entries = (
  (
    deck: [In our first online post, we shared a board that let a student run code on a chip made with open tools.],
    note: [A spinning doughnut, in silicon.],
    legend: [StarrySky C1   /   PicoRV32   /   RV32IMC],
    left: [
      *A blue ring turns on a tiny screen.* It takes only a few seconds to see what’s happening. It took years of work to put the processor behind those pixels on a board we could share.

      We mark 1 September 2025 as our founding day. In our first post, we invited people to try the StarrySky C1. The chip on it brought together an open PicoRV32 core, our system design and open tools for turning logic into a physical layout.
    ],
    right: [
      This was our fourth successful tapeout at 110 nm. Earlier work on processor education and the iEDA tools gave us a head start. This time we could put the result into a student’s hands, complete with a way to load a program.

      A rotating doughnut makes a good first question. Where do the pixels come from? Follow one update from the program to the display. Along the way you’ll meet the processor, memory and the wires that carry the image off the chip.
    ],
  ),
  (
    deck: [An open processor tells you how the logic works. A process kit tells the design tools how to build that logic in silicon.],
    note: [What fits in a cell row?],
    legend: [A process design kit connects a drawing to a particular fabrication process.],
    left: [
      *Imagine moving a logic gate just a little to the right.* Will it still fit the row? Can a metal track reach its input without getting too close to another wire? The answers depend on how a particular factory makes chips.

      On 20 October 2025 we announced the release of ICsprout’s open 55 nm process design kit, or PDK. It gave students and researchers another piece of the design flow they could inspect alongside the processor code and the tools that place and connect it.
    ],
    right: [
      We like to begin with one cell. Its outline tells a placement tool how much space to reserve. A pin shape tells a router where it can land a wire. Timing data helps estimate how late a signal might arrive.

      Those views have to agree. For a fabrication run we still need the correct library revision, the checks required for that run and a place on the shuttle. Opening the kit meant more people could work through those questions before sending us a design.
    ],
  ),
  (
    deck: [In Wuzhen we put years of work on open hardware into a platform that follows a learner from processor design to tapeout.],
    note: [From a course to a chip.],
    legend: [The Wanxin launch in Wuzhen and the workflow presented on stage.],
    left: [
      *A student has a processor that passes a simulation. What comes next?* The hard part can be deciding where to take the work. A course, a collection of design tools and a way to submit a layout may each have a different front door.

      On 8 November 2025, the open silicon team at the Institute of Computing Technology, Chinese Academy of Sciences, introduced Wanxin at the World Internet Conference in Wuzhen. We wanted learners to be able to follow a design through to fabrication.
    ],
    right: [
      The platform drew on work that began years before our first ECOS post. One Student One Chip gave learners a processor to build. Open intellectual property supplied reusable parts. Electronic design automation tools could turn the resulting logic into a layout.

      Take that simulated processor. To send it to a foundry, its designer still has to connect it to a system, fit that system into a die and check the result. Wanxin brought those steps into the same learning experience.
    ],
  ),
  (
    deck: [Twenty-one teams came to Hong Kong to solve a design automation problem. Two pairs of ECOS programmers earned places on the podium.],
    note: [Six hours. Two teams on the podium.],
    legend: [EDAthon 2025   /   Hong Kong University of Science and Technology],
    left: [
      *At nine in the morning the programming clock started.* By three in the afternoon the contestants had to stop. Six hours is a short time to understand a chip design problem, devise an algorithm and turn it into working software.

      Our two teams came away from EDAthon 2025 with a pair of certificates. Chaoyu Xing and Xurong Shen took first place with guidance from Biwei Xie. Qingling Zhang and Qinhan Zhang placed third. Twenty-one teams competed in Hong Kong.
    ],
    right: [
      What does a programmer have to do with making a chip? Think about connecting two points on a crowded layout. There may be thousands of possible paths. A program must find a legal one while leaving room for the connections still to come.

      That’s an example of the questions our field tackles. In a programming contest we get to see another side of the craft. An idea has to survive its translation into code, and someone else has to be able to run it.
    ],
  ),
  (
    deck: [One student in Kazakhstan had already taken a processor to silicon. His work brought us to a classroom in Astana.],
    note: [Still debugging on day fourteen.],
    legend: [Nazarbayev University   /   Astana   /   December 2025],
    left: [
      *When the last session ended, people were still chasing bugs.* We had spent fourteen days in Astana teaching our first international One Student One Chip bootcamp. Our January report looked back on that December in Kazakhstan.

      Professor Nursultan Kabylkas had already tried teaching processor design at Nazarbayev University. One student, Olzhas, had gone all the way to silicon. In March 2025 we had joined him in Beijing to test his chip. It worked. Now a much larger group wanted to try.
    ],
    right: [
      More than ninety people applied. About forty joined us, most with some digital logic and Linux experience. Halfway through the course, some students skipped the smallest exercises. When a larger design failed, they had lost the last point where they knew it worked.

      We encouraged them to go back and test each piece. We kept answering questions online and left the submission date open. A winter break has a last day. A student’s processor can take a little longer.
    ],
  ),
  (
    deck: [One group made a circuit fit a layout. Another changed how a processor executes instructions. We tried both approaches at the EFCL Winter School.],
    note: [Two ways to test an idea.],
    legend: [EFCL Winter School   /   A lab bench, a chip and a conversation over coffee.],
    left: [
      *At the winter school in Zurich we became students again.* Our team joined both practical tracks in February 2026. Each asked what happens when a design leaves the page, but the two groups looked for their answers in different places.

      In one lab we took digital logic through simulation and synthesis. Then we placed the cells and routed the wires. Suddenly a connection that took a single line to describe in code had a length and a position on a real layout.
    ],
    right: [
      In the other lab, participants extended a RISC-V microcontroller’s pipeline and added execution units for signal processing. They could try the change on an FPGA, a device whose logic can be programmed again for another experiment.

      During breaks we brought out our StarrySky boards. A discussion that had started with an architecture diagram could carry on over a piece of hardware small enough to pass around. Some participants followed up after the school to ask for boards for their own research.
    ],
  ),
  (
    deck: [A question about the way China teaches chip design reached a national press conference. Here is what one student actually has to build.],
    note: [Keep your first test program.],
    legend: [Blit teaching sketch   /   One possible route from an idea to a running chip.],
    left: [
      *What would you save from the first week of a processor course?* We’d keep a tiny program and a list of the register values it should produce. That pair can follow a student all the way from a simulator to a chip.

      On 7 March 2026, at a national press conference, Education Minister Huai Jinpeng discussed One Student One Chip as an example of how engineers learn. The University of Chinese Academy of Sciences launched the initiative in 2019. Our team helps students take their designs through implementation.
    ],
    right: [
      Students can join the course free of charge at any time of year. By our March report, more than 17,000 students from over 1,200 schools had registered. Students who reach specific learning goals can apply for a free tapeout.

      What does that journey teach? If the silicon gives a different answer, the student has a starting point. Run the saved program, check the first result and ask where the hardware began to disagree with the original prediction.
    ],
  ),
  (
    deck: [To help university study groups grow, we brought experienced teaching assistants and a first class of processor designers together at a new base.],
    note: [A study group can travel home.],
    legend: [Blit teaching sketch   /   Each symbol represents one participant in the first cohort.],
    left: [
      *Twelve students came to Xiong’an from five universities.* Eight teaching assistants joined them. When our first training group met here in January 2026, we had a second goal beyond helping the people in the room. We wanted more places where students could learn together after they went home.

      The base is at the Xiong’an Institute of Innovation, Chinese Academy of Sciences. Our teaching assistants came from the university studios at Shenzhen Technology University and Taiyuan University of Technology.
    ],
    right: [
      Our students came from Taiyuan and from study groups at Harbin Institute of Technology in Weihai, Capital Normal University, North University of China and Henan Polytechnic University.

      What can a group take back to campus? We suggest a simple habit for the next lab. Bring one short test, show the result you expected and ask a partner to find the first difference in the trace. Someone who can explain a failure to a classmate is already doing part of a teaching assistant’s job.
    ],
  ),
  (
    deck: [In Lahore a robot drew people to our poster. A tutorial showed how a processor like the one inside it takes shape.],
    note: [What makes a robot shake hands?],
    legend: [The XiaoXin Mambo poster and a session on ECOS Studio in Lahore.],
    left: [
      *Start with a handshake.* The voice command is the part of the XiaoXin Mambo robot you can hear. Behind the movement is a StarrySky C2-Pico controller carrying our retroSoC chip, made with the ICsprout 55 nm process.

      We brought a poster of the robot to the second Pakistan Semiconductor Summit in Lahore, held from 27 to 29 March 2026. This was the first time our One Student One Chip team had taken part in an event in South Asia.
    ],
    right: [
      In a separate tutorial we followed the design in the other direction. We started with a description of hardware in code and showed how ECOS Studio takes it through to a layout. Processor designs, the chip compiler and the process kit each supply a different part of that journey.

      Zihao Yu joined the roundtable. At the student posters, we found projects built around RISC-V too. A robot poster and a chip layout gave us two ways into the same conversation about processor design.
    ],
  ),
  (
    deck: [Five community designs came back as silicon. By September we had test results for three, alongside our own board checks.],
    note: [A lit screen is one test.],
    legend: [StarrySky L4   /   QSPI display],
    left: [
      *Those stripes came from our chip.* The YSYX-8-C2 sent pixels over QSPI to the screen on a StarrySky L4. We could see one working path through silicon from the first open ICsprout 55 nm shuttle.

      Our tests began in mid-July 2026, after packaging. We sent each designer their parts to check. The digital designs went out as packaged chips, the analog designs as bare dies.
    ],
    right: [
      Four student processor cores shared memory and peripherals on C1. C2 and C3 each held thirteen. We checked external memory, timers, general-purpose pins and serial interfaces separately.
    ],
    finding: [*C2 and C3* both showed problems with UART1 and I²C. The other checks on that list passed.]
  ),
  (
    deck: [Visitors in Shenzhen knew how to read a circuit board. We wanted to show them where the copper trace goes next.],
    note: [Follow a trace off the board.],
    legend: [At the ECOS table   /   JLC Spark Conference],
    left: [
      *On 19 September 2026,* we put a live chip layout demonstration on our table at the JLC Spark Conference in Shenzhen. Beside a familiar board layout, the much denser pattern of cells and wires inside a chip came into focus.

      We brought 55 nm chips, StarrySky boards and a GameZero handheld. Visitors could steer the XiaoXin arm or give the Mambo robot a voice command.
    ],
    right: [
      A row of soldering irons drew another crowd. Our teammate Mingju Liu was one of a hundred competitors working over tiny pads in the soldering contest.
    ],
    finding: [Pick a signal. Where does its trace end? Which pad takes it into the package? What would you need to follow it inside?]
  ),
  (
    deck: [More than sixty people signed up for a meetup where a wafer, a fine wire and a running program belonged to one story.],
    note: [How do you wire a die?],
    legend: [Chaihuo Maker Space   /   The talk, a wafer and a working demonstration.],
    left: [
      *Put a wafer next to a working board.* The space between them is where an entire part of chip making can disappear from view. At Shenzhen’s first Open Source Silicon Meetup, speakers filled in the steps between finishing a layout and running a program.

      Outerfab organized the gathering at Chaihuo Maker Space on 11 November 2026. More than sixty people signed up. Tim Ansell introduced wafer.space. Our team lead, Biwei Xie, showed how ECOS Studio took a retroSoC design from RTL to a 55 nm layout.
    ],
    right: [
      Stephan Bökelmann talked about bonding wires from a die to a board. Stuart Childs shared the Tiny Tapeout perspective. A visitor could walk from a discussion about getting a design made to the table where hardware was running.

      We published our account in December. Looking back, we’d start a tour of that room with the wafer. Find a single die, imagine its pads at the edge and then look for the much larger connections you can reach on a board.
    ],
  ),
  (
    deck: [We put a handheld, a robot and a set of new layouts on the list for our first appearance at Maker Faire Shenzhen.],
    note: [What would you try first?],
    legend: [Exhibitor preview   /   Six layout views and three projects on the packing list.],
    left: [
      *If we could put a design flow on a table, what would you pick up first?* For our first Maker Faire Shenzhen appearance we planned a table with several possible starting points. Our invitation went out on 12 December 2026 for the fair on 12 and 13 December.

      The organizers assigned us booth I10 at Vanke Cloud Design Commune in Nanshan. On the exhibit list were a GameZero handheld, the XiaoXin robotic arm and the Mambo robot, alongside the development boards behind our projects.
    ],
    right: [
      We also had news for visitors ready to design a chip. A few weeks earlier we had sent the second open 55 nm shuttle’s design files to the foundry. Our preview showed the layouts and invited people to discuss the next year’s plans.

      We’ll leave you with a way to explore that table. Choose one action, perhaps pressing a game button. Trace it to a board, then to a pin, then to the logic you’d need to write. That’s a first design question of your own.
    ],
  ),
)

// Instructional drawings. These symbols do not depict individual participants.
#let nib(x,y,d,paint:carbon) = point(x,y,circle(radius:d*1mm,fill:paint))
#let trace(nodes,tone:carbon,mass:.48mm) = sketch(curve.move(unit(..nodes.first())),..nodes.slice(1).map(n=>curve.line(unit(..n))),weight:mass,tone:tone)
#let icon(n) = {
  if n==0 {
    point(4,2,sketch(curve.move(unit(0,.3)),curve.cubic(unit(13,-1),unit(13,12),unit(0,10.6)),curve.line(unit(0,.25)),inside:rgb("#BCD8DE")))
    for y in (4.9,9.5){point(.4,y,trace(((0,0),(3.7,-.05))))}
    point(13.9,7.6,trace(((0,0),(4,-.1))))
    nib(17.6,6.8,.9,paint:tangerine)
  } else if n==1 or n==4 {
    for j in range(4){
      for i in range(2){
        point(4.6+2.9*j,i*11,trace(((0,0),(.1,3)),tone:carbon))
        point(.6+i*12,2.5+2.8*j,trace(((0,0),(3.3,.1)),tone:carbon))
      }
    }
    point(2.5,1.5,rect(width:11.8mm,height:11.2mm,fill:if n==1 {rgb("#F3C999")}else{carbon},stroke:none))
    point(2.5,1.5,border-scribble(11.8,11.2))
    if n==1 {
      point(4,6,hand(9pt,[CPU],tone:carbon))
    } else {
      point(5,3.6,rect(width:6.9mm,height:6.8mm,fill:tape-blue))
      nib(3.1,2,.5,paint:white)
    }
  } else if n==2 {
    point(-1,.9,border-scribble(19.6,12.6))
    point(-.3,3.1,trace(((0,3),(2.9,3),(3,0),(7,0),(7.1,3),(12,3),(12.1,0),(17.8,0)),tone:lake))
    point(-.3,8.2,trace(((0,.2),(4.8,.2),(5,3.6),(13,3.4),(13.1,.1),(18.4,0)),tone:tangerine))
  } else if n==3 {
    point(0,.15,border-scribble(17,13.8))
    for (i,xy) in ((1.5,1.7),(10.1,8.2),(1.5,8.2)).enumerate(){
      point(xy.first(),xy.last(),rect(width:5.2mm,height:3.7mm,stroke:.68pt+carbon,fill:if i==1{peach}else{tape-blue}))
    }
    point(6.8,3.4,trace(((0,0),(5.9,.03),(6,4.87)),tone:burnt))
    point(4,5.6,trace(((0,0),(.11,2.4)),tone:carbon))
  } else {
    point(-1,1.4,border-scribble(19,10.8))
    for x in (0,2.7,5.4,8.1){nib(x,9.5,.58,paint:lake)}
    point(1.4,4.1,rect(width:5.6mm,height:4mm,fill:carbon))
    nib(10.6,4.4,1.8,paint:tangerine)
    for d in (0,45,90,135,180,225,270,315){
      point(12.3,6,rotate(d*1deg,origin:top+left,line(start:(2.9mm,0pt),end:(4.05mm,0pt),stroke:.85pt+burnt)))
    }
  }
}
#let person(x,y,k,cloth) = {
  point(x,y,rotate((calc.rem(k*11,9) - 4)*1deg,box(width:11.2mm,height:12mm)[
    #let soot=rgb("#423A30")
    #point(0,7,sketch(curve.move(unit(0,4.7)),curve.cubic(unit(.2,-2.7),unit(10.4,-2.8),unit(11,4.6)),curve.line(unit(.25,4.7)),tone:soot,weight:.34mm,inside:cloth))
    #point(2,0,ellipse(width:7mm,height:7.45mm,stroke:.33mm+soot,fill:parchment))
    #if calc.even(k){
      point(1.83,.27,sketch(curve.move(unit(.25,3.3)),curve.cubic(unit(.3,-1.3),unit(7,-1),unit(7,3)),curve.line(unit(5.6,1.9)),curve.line(unit(4.2,2.4)),curve.line(unit(4,1.7)),curve.close(),inside:soot,weight:.28mm))
    } else {
      point(1.4,.53,trace(((0,1.4),(5,0),(7.8,1.6)),tone:soot,mass:.85mm))
    }
    #for t in (3.72,6.62){nib(t,3.51,.33,paint:soot)}
    #point(4.48,5.36,sketch(curve.move(unit(0,.14)),curve.cubic(unit(.51,.75),unit(1.68,.61),unit(2,0)),weight:.26mm))
    #if calc.rem(k,3)==1 {
      point(1.55,8.55,polygon(unit(.66,3.9),unit(0,0),unit(8,.05),unit(7.5,3.9),fill:rgb("#FDF8ED"),stroke:.27mm+carbon))
      nib(5.1,10,.42,paint:soot)
    }
  ]))
}
#let teaching(n) = {
  if n==7 {
    let keys=([Digital logic],[CPU design],[Simulation],[Physical design],[Tapeout],[Bring-up])
    for (i,k) in keys.enumerate(){
      let x=if i < 3 {46.9*i} else {46.9*(5 - i)}
      let y=if i < 3 {1.5} else {35}
      point(x+12.5,y,box(width:17mm,height:14mm,icon(i)))
      point(x,y+18,block(width:42mm,align(center)[
        #type(9pt,page-number(i+1),tone:burnt)#h(1.5mm)#display(12.4pt,k,color:carbon,weight:700)
      ]))
    }
    for r in (0,1){
      for x in (34,81) {
        point(x,7+33*r,rotate(r*180deg,box(width:21mm,height:4mm)[
          #sketch(curve.move(unit(0,2.7)),curve.cubic(unit(5,.64),unit(14,1.1),unit(20,2.4)),curve.move(unit(17.3,.06)),curve.line(unit(20,2.4)),curve.line(unit(16.7,3.9)),tone:tangerine)
        ]))
      }
    }
    point(113,26,trace(((0,0),(.15,6.1),(-1.7,3.8),(.15,6.1),(1.8,3.8)),tone:tangerine))
  } else {
    for (t,params) in ((.2,12,[students],rgb("#95BFCE")),(73,8,[teaching assistants],rgb("#F5B379"))).enumerate(){
      let (x,count,role,c)=params
      point(x,1,hand(15pt,[#count #role],tone:if t==0{lake}else{burnt}))
      for j in range(count){
        person(x+1.7+16.1*calc.rem(j,4),10.5+17*calc.floor(j/4),j+t,c)
      }
      for r in range(calc.floor(count/4)) {dash(x,23.4+17*r,61.5,tone:pencil,weight:.29mm)}
    }
    point(69,0,line(end:(-.4mm,60mm),stroke:(paint:cm,thickness:.33mm,dash:"dashed")))
    point(79,48,rotate(-3deg,hand(14pt,[One room. Five campuses.],tone:lake)))
    dash(82,56,44,tone:tape-blue)
  }
}

// Figure shelves in millimetres. Natural frames retain every image edge.
#let photograph(e,k,x,y,w,ang,tab:.5,tape:true) = {
  let id=e.images.at(k)
  let f=find-art(id)
  plate(id,x,y,w,w*f.pixel_height/f.pixel_width,ang,tab:tab,sticky:tape)
}
#let readout(x,y,w,num,what) = point(x,y,block(width:w*1mm,align(center)[
  #display(22pt,num,color:burnt)
  #v(1.7mm)
  #type(8.5pt,what,tone:lake)
]))
#let bench(e) = {
  let photo=photograph.with(e)
  if e.offset==1 {
    photo(0,0,4.7,96,-1.5deg,tab:.2)
    photo(1,102,2,34.3,3deg)
    readout(99,43,40,[110 nm],[PROCESS])
  } else if e.offset==2 {
    photo(0,0,13.5,76,-1.8deg)
    point(82,2,display(38pt,[55],color:tangerine))
    point(97.7,5,hand(25pt,[nm]))
    for (i,pair) in (([01],[Cell geometry],[Where can it fit?]),([02],[Pin shapes],[Where can a wire land?]),([03],[Timing],[When is the output valid?])).enumerate() {
      let y=18.6+i*14.2
      dash(82,y,53,tone:cm)
      point(82,y+3.2,type(8.5pt,pair.first(),tone:burnt))
      point(90,y+3,display(12pt,pair.at(1),weight:700,color:carbon))
      point(90,y+8.3,base(9.75pt,pair.last(),tone:pencil))
    }
  } else if e.offset==3 {
    photo(0,.2,3.6,135.5,-.95deg,tab:.17)
    photo(1,81,34.5,54.6,2deg,tab:.69)
  } else if e.offset==4 {
    for i in range(2){
      let x=71*i
      photo(i,x,4,65,if i==0{-2deg}else{1.7deg})
      point(x,55,block(width:65mm,align(center,hand(12pt,if i==0{[01    Xing + Shen]}else{[03    Zhang + Zhang]}))))
    }
  } else if e.offset==5 {
    photo(0,-.9,3,105.8,-1.25deg,tab:.19)
    photo(1,78,29.3,59,2deg)
    readout(108,6,29,[14],[DAYS])
  } else if e.offset==6 {
    photo(0,0,2.4,77,-.95deg,tab:.35)
    photo(1,84.2,.8,36.4,3.2deg)
    photo(2,94.4,29,42,-3.2deg,tab:.69)
  } else if e.offset==9 {
    photo(0,0,1.4,78,-1.2deg,tab:.32)
    photo(1,81,8.8,55.1,2deg,tab:.62)
    point(86,54,hand(12pt,[27–29 March 2026]))
  } else if e.offset==12 {
    photo(0,0,2.2,89,-1.5deg,tab:.27)
    photo(1,94.5,0,41.5,2.6deg)
    photo(2,91.5,33,44.2,-2.1deg,tab:.7)
  } else if e.offset==13 {
    photo(0,.3,1.8,81,-1.25deg,tab:.3)
    photo(1,86,1.5,49,2.3deg)
    point(96,46,type(13.6pt,[BOOTH I10],tone:burnt))
    dash(93,53,33)
  } else {
    teaching(e.offset)
  }
}

// A fixed photo stage leaves a full measure for two independently sized story columns.
#let source-foot(e) = block(width:frame)[
  #dash(0,0,136,tone:cm,weight:.32mm)
  #point(0,3,block(width:frame)[
    #link(e.source,base(8.8pt,[Original post   /   #e.author],tone:lake,bold:700))
    #h(1fr)
    #if e.video!=none {
      link(e.video,base(8.6pt,[Watch the original video ↗],tone:lake,bold:700))
    } else {
      link(find-art(e.images.first()).source_url,base(8.5pt,if e.offset==12 {[Images © Outerfab & MaxClerkwell]}else{[Images © ECOS Team]},tone:pencil,bold:600))
    }
    #h(1fr)
    #topage(0,base(9.4pt,[← Back to the timeline],tone:burnt,bold:700))
  ])
]
#import "/templates/pilot.typ": words

// Two consecutive reports. A bench sequence reads down, a field report reads across.
#let field-notes(e,entry) = {
  let lab = e.offset == 10
  let photo = photograph.with(e)
  let label-at(x,y,t) = point(x,y,base(8.75pt,t,tone:lake,bold:650))
  let title(y) = point(-.4,y,context {let t=upper(e.title); display(head-size(t,37pt,135.6mm),t,color:carbon)})
  let copy(x,y,w,h,txt) = words(x,y,w,h,10.35pt,carbon,[
    #set par(spacing:2.5mm)
    #txt
  ],lead:.51em)
  if lab {
    title(12)
    words(0,25,136,12,11.75pt,pencil,entry.deck,wt:600)
    photo(1,0,44,40.8,-1deg,tape:false)
    photo(2,0,79.5,40.8,.7deg,tape:false)
    label-at(0,67.8,[01   Layout + package])
    label-at(0,112,[02   Test board])
    photo(0,47,43,89,-.4deg,tab:.75)
    label-at(47,112,[03   #entry.legend])
    dash(0,120,136,tone:cm)
    copy(0,125,65,69,entry.left)
    copy(70,125,66,26,entry.right)
    point(70,151.8,block(width:66mm,fill:rgb("#f3dfc7"),inset:3mm)[
      #label([Test log   /   Exceptions],color:burnt,size:9pt)
      #v(1.7mm)
      #set par(leading:4pt)
      #base(10pt,entry.finding)
    ])
  } else {
    photo(0,-1,15.5,94,-.6deg,tab:.26)
    photo(1,98.6,15.2,37.4,1.4deg,tab:.64)
    label-at(98.2,44.7,[Soldering contest])
    photo(2,98.6,53,37.4,-1.1deg,tape:false)
    label-at(98.2,85.3,[Board display])
    label-at(0,90,entry.legend)
    title(100)
    words(0,113,136,12,11.75pt,pencil,entry.deck,wt:600)
    dash(0,126,136,tone:cm)
    copy(0,131,73,62,entry.left)
    copy(79,131,57,32,entry.right)
    dash(79,162,57,tone:tangerine)
    words(79,166,57,25,10.1pt,lake,entry.finding,wt:600,lead:.48em)
  }
  point(0,195,rotate(-1deg,hand(14.4pt,entry.note)))
  point(91,197,trail(e.offset))
  point(0,206.6,source-foot(e))
}
#let story(e,entry) = {
  point(0,0,stamp(e))
  point(33.5,2.8,type(8.6pt,if e.offset==1 {e.tag} else {upper(e.tag)},tone:lake))
  point(105,2.4,block(width:31mm,align(right,base(10.3pt,[#if e.kind=="preview" [PREVIEW   ]#page-number(e.offset) / 13],tone:burnt,bold:700))))
  if e.offset in (10,11) { field-notes(e,entry) } else {
  let photo-led=e.offset in (3,5,9,12)
  let lesson=e.video!=none
  let stage=if photo-led {13} else if lesson {26} else {41}
  let headline=if photo-led {91}else{12}
  let deck-y=if photo-led or lesson {104}else{25.8}
  point(0,headline,context {
    let title=upper(e.title).replace("55 NM","55 nm")
    let size=head-size(title,34pt,135.5mm)
    display(size,title,color:carbon)
  })
  point(0,deck-y,block(width:frame)[
    #set par(leading:4.4pt)
    #base(11.5pt,entry.deck,tone:pencil,bold:600)
  ])
  point(0,stage,block(width:frame,height:65mm,bench(e)))
  let caption-y=stage+68.8
  point(0,caption-y,block(width:frame,base(8.85pt,entry.legend,tone:lake,bold:600)))
  let body-y=if photo-led or lesson {124.5}else{119.2}
  point(0,194.8,context {
    let msg=hand(14.2pt,entry.note)
    assert(measure(msg).width < 88mm,message:"Handwriting crosses progress marks")
    rotate(-1deg,msg)
  })
  point(91,196,trail(e.offset))
  dash(0,body-y - 4.6,136,tone:cm,weight:.28mm)
  dash(0,body-y - 4.6,14,tone:burnt,weight:.58mm)
  for (i,t) in (entry.left,entry.right).enumerate() {
    words(i*70,body-y,66,191 - body-y,10pt,carbon,[#set par(spacing:7pt)
      #t],lead:.51em)
  }
  point(0,206.6,source-foot(e))
  }
}
#assert(entries.len()==events.len())
#paper-page(timeline)
#for (e,entry) in events.zip(entries) {
  pagebreak(weak:true)
  paper-page(story(e,entry))
}
