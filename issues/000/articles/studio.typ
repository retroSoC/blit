#import "/templates/reading.typ": article-page
// Blit Issue 000 / English editorial copy. ECOS Team retains the visual material.
#import "../layout.typ": *
#let story = item("studio")
#let navy = rgb("#10223b")
#let cobalt = rgb("#114bd7")
#let smoke = rgb("#435973")
#let pale = rgb("#edf3ff")
#let steel = rgb("#afc2dd")
#let teal = rgb("#007666")
#let tab(n,body) = link((page:story.page+n,x:0pt,y:0pt),body)
#let at(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,body))
#let rule-at(x,y,w,colour:steel,weight:.55pt) = point(x,y,line(length:w*1mm,stroke:weight+colour))
#let line-code(body,colour:cobalt,s:8.6pt)=text(font:mono,fill:colour,ligatures:false,size:s,top-edge:"cap-height",bottom-edge:"baseline",body)
#let headline(body,colour:navy,s:32pt) = text(font:sans,weight:900,size:s,fill:colour,tracking:-.024em,top-edge:"cap-height",bottom-edge:"baseline",body)
#let lead(body,s:12.8pt) = {
  set par(leading:5.1pt)
  text(size:s,weight:650,fill:navy,body)
}
#let hint(body) = {
  set par(leading:4.1pt)
  text(size:8.6pt,fill:smoke,body)
}
#let sub(body,colour:cobalt) = {
  display(14pt,body,color:colour)
  v(1.8mm)
}
#let plate(key) = find-art("studio-"+key)
#let shot(key,x,y,outline:true) = {
  let p=plate(key)
  let wide=p.print_mm*1mm
  let tall=wide*p.dimensions.last()/p.dimensions.first()
  if outline {point(x,y,rect(width:wide,height:tall,fill:none,stroke:.65pt+steel))}
  point(x,y,link(p.source_url,picture(p.id,width:wide)))
}
#let credit(key,label) = {
  let p=plate(key)
  hint([#link(p.reference_url,text(weight:700,fill:cobalt,[© #p.credit_text]))  /  #label])
}
#let leaf(n,body) = {
  if n>0 {pagebreak(weak:true)}
  let home=tab(0,underline[ECOS Studio])
  article-page(story.section,if n==0 {[Studio · By #editorial]} else {home},short:home,tint:cobalt)[
    #set text(size:10pt,fill:navy)
    #set par(leading:5.1pt,spacing:5pt)
    #if n==0 {bookmark(story); map-return(cobalt)}
    #block(width:frame,height:215mm,above:0pt,below:0pt)[
      #rule-at(0,0,136,colour:navy,weight:.9pt)
      #body
    ]
  ]
}
#let chapter(index,slug,title,subtitle,s:32pt) = {
  point(0,4,block(fill:navy,width:15mm,height:16mm,align(center+horizon,display(24pt,index,color:white))))
  point(0,20,line(length:15mm,stroke:2pt+cobalt))
  at(19,5,113,line-code(upper(slug),colour:cobalt,s:9pt))
  at(19,10,117,context {
    let w=measure(headline(title,s:s),width:300mm).width
    headline(title,s:calc.min(s,s*(116mm/w)))
  })
  at(0,26,136,lead(subtitle))
}
#let pair-at(y,a,b) = {at(0,y,65,a);at(71,y,65,b)}
#let note(y,title,words) = {
  point(0,y,block(width:136mm,fill:pale,inset:(x:3.5mm,y:3.1mm))[
    #set par(leading:4.6pt)
    #display(11.6pt,title,color:cobalt) #h(1.6mm) #text(size:9.6pt,words)
  ])
}

// The first screen is the official redesign capture, before execution.
#leaf(0)[
  #at(-.55,6,80,headline([ECOS],s:63pt))
  #at(-.55,24,80,headline([Studio],colour:cobalt,s:63pt))
  #at(76,9,60,[
    #line-code([THE WORKSPACE])
    #v(3mm)
    #lead([Which step holds up a run? Trace its inputs, then open the #tab(4,underline[Chip Viewer]).],s:12.2pt)
  ])
  #point(0,47,rect(width:136mm,height:85.5mm,fill:rgb("#f0f4fb")))
  #shot("bench",8,51)
  #at(0,135.3,136,credit("bench",[#source("studio-notes",underline(offset:1.45pt,stroke:.42pt,[GCD workbench])) before its first run. The counter reads 0/21, with 20 warnings.]))
  #at(0,144,135,[
    #source("studio-home",underline(offset:1.45pt,stroke:.42pt,[ECOS Studio])) is an open-source desktop app for students and chip designers. It calls the #source("studio-faq",underline(offset:1.45pt,stroke:.42pt,[ECOS Chip Compiler])) (ECC) and reads the files each step leaves behind. Here the ECOS team demonstrates a greatest common divisor (GCD) circuit like the one Blit ran from the command line.
  ])
  #rule-at(0,167.8,136,colour:cobalt,weight:1.35pt)
  #for (i,key) in (("Project","Keep a starting point and branch an experiment."),("Flow","Follow a step to the files it needs."),("Reports","Trace a timing margin back to its corner.")).enumerate() {
    let x=i*46.7
    at(x,172,42.6,tab(i+1,block(width:42.6mm)[
      #line-code("0"+str(i+1)) #h(1fr) #line-code([→  #(story.page+i+1)])
      #v(2mm)
      #headline(key.first(),s:16pt)
      #v(2mm)
      #text(size:9.5pt,key.last())
    ]))
  }
]
#leaf(1)[
  #chapter([01],[Project],[One design, two questions],[You want to try a tighter clock. Your lab partner needs yesterday’s settings. How do you keep both?])
  #shot("hub",0,44)
  #at(0,80,122,credit("hub",[#source("studio-hub",underline(offset:1.45pt,stroke:.42pt,[Project Hub])). The GCD project has one workspace, marked “Not started”.]))
  #pair-at(90,[
    #sub[Keep the project]
    A project keeps the source files and #source("studio-faq",underline(offset:1.45pt,stroke:.42pt,[design settings])) together. In Project Hub, the Overview lists its workspaces. Each one gives a set of inputs, settings and results a name of its own.
  ],[
    #sub[Fork the experiment]
    Keep a completed run as a baseline. Fork a workspace with a new clock constraint. Compare the two after each has run. With more choices to explore, a parameter sweep can queue a family of variants.
  ])
  #rule-at(0,125,136)
  #at(0,130,48,[
    #headline([Three choices],s:17pt)
    #v(2.6mm)
    #hint[Choose #source("studio-setup",underline(offset:1.45pt,stroke:.42pt,[New Backend Workspace])) on the dashboard. The wizard groups the decisions that shape your run.]
  ])
  #shot("wizard",52,129)
  #at(52,159.5,85,credit("wizard",[New Workspace, step 1.]))
  #for (i,p) in (("Project & RTL","Choose a project and its design files. A new project can start with a GCD, UART or ALU example."),("Design & PDK","Match the top module and clock to a process design kit. This is where the target frequency belongs."),("Flow & Create","Choose the full flow, a prototype through routing or a range of steps. Enable replay here to record the run.")).enumerate(){
    let y=167+i*12.4
    at(0,y,44,[#line-code("0"+str(i+1)) #h(1mm) #display(10.7pt,p.first(),color:cobalt)])
    at(45,y,91,text(size:9.4pt,p.last()))
  }
]
// A selected step and a completed check belong to two different captures.
#leaf(2)[
  #chapter([02],[Flow],[Follow the arrows],[A counter tells you how much has finished. The arrows tell you which results the next tool needs.])
  #shot("actions",8,44)
  #at(8,87.2,123,credit("actions",[Synthesis is queued. The inspector has no saved results yet.]))
  #pair-at(97,[
    #sub[Start with a dependency]
    The #source("studio-flow",underline(offset:1.45pt,stroke:.42pt,[Flow DAG])) is a directed acyclic graph. Follow the arrows from synthesis to floorplanning, then through placement and clock work to routing. One output can feed several checks.
  ],[
    #sub[Pick a stopping point]
    Select Place, then #source("studio-faq",underline(offset:1.45pt,stroke:.42pt,[Run To Here])) to pause after placement. Open the saved layout before routing. Rerunning an earlier step can make results further along the graph stale.
  ])
  #rule-at(0,132,136,colour:cobalt,weight:1pt)
  #at(0,137,64,[
    #line-code([A CLOSER LOOK])
    #v(2.4mm)
    #headline([What passed?],s:20pt)
    #v(3mm)
    Expand the evidence in this earlier example. The file #line-code([home/flow.json],colour:navy) tells us exactly what passed. The routing step finished.
    #v(1.2mm)
    Did the wires meet the design rules? For that, open the design rule checker’s report. Live Logs can help you find where a tool raised a warning.
  ])
  #shot("checks",70,137)
  #at(70,186.7,66,credit("checks",[#source("studio-notes",underline(offset:1.45pt,stroke:.42pt,[Earlier route checklist])).]))
  #at(70,194.3,66,tab(3,display(10.5pt,[Timing report →],color:cobalt)))
]

#leaf(3)[
  #chapter([03],[Reports],[Why is that number red?],[The summary says the design met its timing goals. Why would the table highlight two positive margins in red?],s:30pt)
  #shot("timing",0,45)
  #point(91,43,rect(width:45mm,height:52mm,fill:pale))
  #at(94,46,42,[
    #line-code([SETUP])
    #v(2mm)
    #headline([+7.547],s:22pt,colour:teal) #text(weight:700,size:9.3pt)[ns]
    #v(1.7mm)
    #line-code([MAX_125/Cworst],colour:smoke,s:8.4pt)
    #v(5.8mm)
    #line-code([HOLD])
    #v(2mm)
    #headline([+0.058],s:22pt,colour:teal) #text(weight:700,size:9.3pt)[ns]
    #v(1.7mm)
    #line-code([MIN_m40/Cbest],colour:smoke,s:8.4pt)
  ])
  #at(0,99.7,136,credit("timing",[Timing overview from an #source("studio-notes",underline(offset:1.45pt,stroke:.42pt,[earlier Studio demonstration])). Times in nanoseconds.]))
  #pair-at(110,[
    #sub[Read down a column]
    Each row represents a different set of conditions, called a #source("studio-flow",underline(offset:1.45pt,stroke:.42pt,[corner])). A red cell marks the source of a value in the Worst row. The smallest setup margin and the smallest hold margin come from different rows.
  ],[
    #sub[Look for a minus sign]
    #source("studio-timing",underline(offset:1.45pt,stroke:.42pt,[Slack])) is the margin left on a timing check. Both highlighted margins are positive here. A negative value would flag a missed check. A missing corner leaves a gap in the evidence.
  ])
  #rule-at(0,145,136)
  #shot("reports",0,151)
  #at(0,185.5,92,credit("reports",[Earlier STA report, selected corner.]))
  #at(96,151,40,[
    #line-code([ESTIMATE])
    #v(2mm)
    #headline([408 MHz],s:18pt,colour:cobalt)
    #v(2mm)
    #hint[Studio estimates frequency from timing paths. This figure describes the archived example. It gives no measured silicon speed.]
  ])
  #at(0,196,136,link((page:item("ecc").page+10,x:0pt,y:0pt),display(10.6pt,[BLIT’S SEPARATE GCD RUN   /   PAGE #page-ref("ecc",offset:10)   →],color:cobalt)))
]
#leaf(4)[
  #shot("viewer",0,3,outline:false)
  #point(0,98,block(width:136mm,height:41mm)[
      #chapter([04],[Chip Viewer],[Watch silicon take shape],[A timing report gives you a number. A layout lets you ask where a particular wire actually goes.],s:30pt)
  ])
  #at(0,91,136,credit("viewer",[GCD route in the native #source("studio-viewer",underline(offset:1.45pt,stroke:.42pt,[2D viewer])). #source("studio-notes",underline(offset:1.45pt,stroke:.42pt,[Earlier Studio capture])). #source("studio-replay",underline[Replay controls]).]))
  #pair-at(141,[
    #sub[Take away a layer]
    Look at the tick boxes on the right. Hide MET1 and follow what disappears. Toggle VIA1 to see where a connection can move from the first metal layer to the second.
  ],[
    #sub[Find the object]
    For a supported finding, Locate takes you from an analysis to the corresponding geometry. Select an object in the connected viewer to see its net, instance or layer in Studio.
  ])
  #note(176,[VIEWER OR GDS?])[
    Chip Viewer reads geometry saved by a flow step. To examine the exported GDS, Studio opens KLayout when its graphical application is available.
  ]
  #at(0,196,136,tab(5,display(10.5pt,[Replay → #(story.page+5)],color:cobalt)))
]
#leaf(5)[
  #chapter([05],[Layout Replay],[Rewind the layout],[Three moments in the ECOS team’s film show what changes as cells settle, clocks branch and wires climb through the metal stack.],s:32pt)
  #rule-at(0,44,136,colour:cobalt,weight:1.1pt)
  #for (i,key) in ("place","clock","route").enumerate() {
    let x=i*(140/3)
    let f=plate(key)
    at(x,46.5,42.66,block(width:100%,fill:navy,inset:1.55mm)[#line-code(f.time,colour:white) #h(1fr) #line-code("REPLAY 0"+str(i+3),colour:rgb("#bddfff"),s:8.1pt)])
    shot(key,x,54,outline:false)
    at(x,81.8,42.66,[
      #sub(f.title)
      #text(size:9.6pt,(
        [Follow the blocks as they settle into rows. The grid is already in place.],
        [Cyan lines stand out against the cells. Change the angle to trace a branch.],
        [Look across the stack. Tracks on different layers can cross in the same view.]
      ).at(i))
    ])
  }
  #at(0,111,136,credit("route",[Layout Replay video. Film timestamps.]))
  #rule-at(0,120,136)
  #pair-at(125,[
    #sub[Record before you run]
    Select #source("studio-replay",underline(offset:1.45pt,stroke:.42pt,[Capture Replay data])) in Flow & Create. If an earlier step has no recording, turn capture on and rerun that step. #source("studio-home",underline(offset:1.45pt,stroke:.42pt,[Studio])) can only play back what it recorded.
  ],[
    #sub[Separate motion from data]
    On supported GPUs, the 2D and 3D views move together. Timeline markers identify saved states. The animation between them adds no new measurements.
  ])
  #rule-at(0,158,136)
  #shot("kit",54,163)
  #at(54,182,82,credit("kit",[Earlier ICsprout catalog entry.]))
  #at(0,163,50,[
    #display(13pt,[Where do the rules live?],color:cobalt)
    #v(1.6mm)
    #text(size:9.4pt)[#source("studio-pdk",underline(offset:1.45pt,stroke:.42pt,[Resource Manager])) lists the kits that describe a process. Open one to see what the tools need.]
  ])
  #point(0,190,jump(item("factory"),block(width:136mm,fill:cobalt,inset:(x:3mm,y:2.75mm))[
    #line-code([→ #page-ref("factory")],colour:white) #h(3mm) #display(11.4pt,item("factory").title,color:white)
  ]))
]
