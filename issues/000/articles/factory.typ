// Blit Editorial Team. Editorial text and conceptual diagrams under CC BY 4.0.
// The signed-out interface and the two historical views retain ECOS Team rights.
#import "../layout.typ": *
#let story = item("factory")
#let logbook = json("../factory.json")
#let as-of = {
  let parts = logbook.as_of.split("-").map(int)
  upper(datetime(year:parts.at(0),month:parts.at(1),day:parts.at(2)).display("[day] [month repr:short] [year]"))
}
#let midnight = rgb("#101536")
#let plum-blue = rgb("#1e2852")
#let asphalt = rgb("#303c66")
#let signal = rgb("#ffdf48")
#let rain = rgb("#bdcae7")
#let polar = rgb("#f5f7fd")
#let stripe = rgb("#627199")
#let aqua = rgb("#66efda")
#let quiet = rgb("#475579")
#let violet = rgb("#3534a6")
#let cloud = rgb("#e0e6f4")
#let at(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,body))
#let hair(x,y,w,col:stripe,wt:.55pt) = point(x,y,line(length:w*1mm,stroke:wt+col))
#let badge(body,c:signal,s:8.6pt) = text(font:mono,size:s,weight:600,fill:c,ligatures:false,
  top-edge:"cap-height",bottom-edge:"baseline",body)
#let title(body,s:34pt,c:white) = big("Anton",s,body,color:c)
#let lead(body,s:12.6pt,c:polar) = {
  set par(leading:5pt)
  text(fill:c,size:s,weight:630,body)
}
#let tiny(body,c:rain,s:8.6pt) = {
  set par(leading:4pt)
  text(fill:c,size:s,body)
}
#let head(body,c:signal) = {
  display(14pt,body,color:c)
  v(1.9mm)
}
#let move-to(n,body) = link((page:story.page+n,x:0pt,y:0pt),body)
#let src(key,body) = source("factory-"+key,body)
#let art(id) = find-art("factory-"+id)
#let view(id,x,y) = {
  let a=art(id)
  point(x,y,link(a.source_url,picture(a.id,width:a.print_mm*1mm)))
}
#let diagram(key,x,y,w) = {
  let a=art(key)
  point(x,y,link(a.reference_url,picture(a.id,width:w*1mm)))
}
#let credit-line(id,body,light:false) = {
  let a=art(id)
  tiny([#link(a.reference_url,text(weight:700,fill:if light {violet} else {aqua})[© #a.credit_text])  /  #body],c:if light {quiet} else {rain})
}
#let leaf(n,slug,category,refs,body,light:false) = {
  let base=if light {polar} else {midnight}
  let high=if light {midnight} else {white}
  let key=if light {violet} else {signal}
  let muted=if light {quiet} else {rain}
  if n>0 {pagebreak(weak:true)}
  page-body(story.section,if n==0 {"By "+editorial} else {"ECOS Factory   /   "+slug},
    dark:not light,fill:base,tint:key)[
    #set text(font:sans,size:10pt,fill:high)
    #set par(leading:4.85pt,spacing:4pt)
    #if n==0 {bookmark(story)}
    #block(width:frame,height:215mm,above:0pt,below:0pt)[
      #hair(0,0,136,col:key,wt:1.1pt)
      #at(0,3.6,109,badge(category,c:key))
      #for j in range(6) {
        point(108+j*4.8,3.65,rect(width:4.05mm,height:2.15mm,fill:if j==n {key} else if light {rgb("#b4bfdb")} else {asphalt}))
      }
      #body
      #hair(0,205.2,136,col:if light {rgb("#929fbd")} else {stripe})
      #at(0,209,136,[
        #for (i,pair) in refs.enumerate(){
          if i>0 {h(4mm)}
          src(pair.first(),text(size:9.1pt,weight:700,fill:muted,underline(offset:1.1pt,stroke:.36pt,pair.last())))
        }
        #h(1fr)
        #if n==0 {link((page:story.page - 1,x:0pt,y:0pt),badge([← STUDIO  /  #page-ref("studio",offset:5)],c:key))} else {move-to(0,badge([FACTORY  /  #story.page],c:key))}
      ])
    ]
  ]
}

// 01. Zoom through three levels. The illustration is an editable vector, not a mask.
#leaf(0,"Overview",[TAPEOUT SERVICES    /    FIELD GUIDE],(("home","ECOS Factory"),("templates","Sharing options")))[
  #at(0,11,136,title([ECOS #text(fill:signal)[FACTORY]],s:66pt))
  #at(0,37.5,134,lead([You have a layout. Do you need a whole chip, or would one small corner of a shared chip do?]))
  #diagram("wafer",0,51,136)
  #at(0,144.6,77,badge([01   WAFER],c:rain))
  #at(98,51.2,38,badge([02   FIELD],c:rain))
  #at(100,144.6,36,badge([03   SHARED DIE],c:rain))
  #at(0,150.1,136,tiny([Blit diagram, after #src("home",underline[ECOS Factory]). The yellow block is one user design. Not to scale.]))
  #hair(0,155.8,136)
  #at(0,159,65,[
    #head[One run, many projects]
    A shuttle groups designs for a fabrication run. ECOS Factory is the team’s online tapeout service. Pick a run, submit your files and track your order from review to delivery.
  ])
  #at(71,159,65,[
    #head[Read the map]
    The pattern in one exposure field repeats across the wafer. Zoom in on a single die within that field. Several small designs can share its perimeter and its connections to the outside world.
  ])
  #for (i,p) in ((1,"Shuttles"),(2,"Templates"),(4,"Orders")).enumerate(){
    point(i*46,192.5,move-to(p.first(),block(width:44mm,fill:signal,inset:(x:2.5mm,y:2mm))[
      #badge(upper(p.last()),c:midnight) #h(1fr)#badge([#(story.page+p.first()) →],c:midnight)
    ]))
  }
]

// 02. A dated schedule, deliberately separate from the public order demo.
#leaf(1,"Shuttles",[01   /   SHUTTLE SCHEDULE],(("shuttles","Live schedule"),("library","IP Library"),("meetup","Shenzhen report")))[
  #at(0,11,136,title([READ THE SHUTTLE BOARD],s:33pt))
  #at(0,30,135,lead([Read the Templates column first. A design option in the catalog may be missing from the next run.]))
  #at(0,46,136,[#badge([ICS55   /   SUBMISSION DEADLINES])#h(1fr)#badge([AS OF #as-of],c:rain)])
  #for (i,s) in logbook.shuttles.enumerate() {
    let y=54+i*15.5
    let state-color=(aqua,rgb("#bfc3ff"),signal).at(i)
    point(0,y,rect(width:136mm,height:14.8mm,fill:if i==2 {rgb("#293459")} else {plum-blue}))
    point(0,y,rect(width:1.1mm,height:14.8mm,fill:state-color))
    at(4,y+5.35,42,badge(s.code,s:13pt))
    at(43.6,y+3.3,42,[
      #display(11pt,upper(s.state),color:state-color)
      #v(1.5mm)
      #badge(s.deadline,c:polar,s:8.4pt)
    ])
    at(86,y+5.7,47,align(right,badge(s.templates.join(" / "),c:white,s:9.3pt)))
  }
  #view("departures",0,103)
  #at(103,104,33,credit-line("departures",[Shuttle schedule. See the live listing before you submit.]))
  #at(0,129,65,[
    #head[The first open run]
    The 2512 run combined 44 designs, including student processors and tests for PLLs and SRAM. The count covers the whole run.
  ])
  #at(71,129,65,[
    #head[Check the opening]
    The demo pairs Frame with 2704. The schedule lists only MPW for that run. For a Frame project, wait for a listing that includes it.
  ])
  #hair(0,162,136)
  #at(0,165.4,136,[#display(13.8pt,[BEFORE YOU DRAW A BLOCK],color:signal)#h(1fr)#badge([ECOS IP LIBRARY],c:aqua)])
  #at(0,173,136,[Search for SRAM and try the silicon filter. Check the process kit before reuse.])
  #view("catalog",0,179)
  #at(103,180,33,credit-line("catalog",[Search controls and catalog groups.]))
]

// 03. Compare the boundary that belongs to one project.
#leaf(2,"Templates",[02   /   DESIGN SPACE],(("templates","Compare templates"),("home","Wafer map")))[
  #at(0,11,136,title([WHO GETS THE DIE?],s:37pt))
  #at(0,31,136,lead([Trace the yellow area in each drawing. It marks the space one designer controls. The pale squares are pads at the edge of the die.]))
  #at(0,48,66,[#badge([A   /   MPW])#h(1fr)#badge([DEDICATED],c:rain)])
  #at(71,48,65,[#badge([B   /   MPC])#h(1fr)#badge([SHARED],c:rain)])
  #diagram("dedicated",5,55,55)
  #diagram("shared",76,55,55)
  #at(0,115,65,[
    #head[One design per die]
    In a multi-project wafer (MPW) run, neighboring projects share the wafer. You get a die of your own. If your design needs its own arrangement of input and output pads, start here.
  ])
  #at(71,115,65,[
    #head[Several designs per die]
    A multi-project chip (MPC) puts several projects inside one pad ring. The projects share the package, board and test infrastructure. Each project has to fit the chosen interface.
  ])
  #at(0,153,136,tiny([Blit schematics after #src("templates",underline[ECOS Factory]). Block sizes, pad counts and positions are illustrative.]))
  #hair(0,160.5,136)
  #view("templates",0,165)
  #at(103,165,33,credit-line("templates",[The two paths in Templates.]))
  #at(0,186,136,[
    #display(13pt,[NEED ONLY A SMALL CORNER?],color:signal)
    #v(1.5mm)
    #move-to(3,text(weight:650,fill:white,size:10.3pt)[Compare Frame with the OSOC course option on page #(story.page+3) →])
  ])
]

// 04. A light page for looking up the interface contract.
#leaf(3,"Handoff",[03   /   FILES AND INTERFACES],(("templates","Template details"),("home","Submission guide")),light:true)[
  #at(0,11,136,title([WHAT GOES IN THE UPLOAD?],s:30.9pt,c:midnight))
  #at(0,28.8,136,lead([Who assembles the final chip? Your answer determines which files to send. OSOC is the course option for One Student One Chip.],c:midnight))
  #let cols=(0,32,68,104)
  #let widths=(30,33,33,32)
  #point(0,44,rect(width:136mm,height:10.8mm,fill:midnight))
  #for (n,txt) in ("TEMPLATE","MPW","FRAME","OSOC").enumerate(){
    at(cols.at(n)+1.6,47.4,widths.at(n),display(11pt,txt,color:if n==0 {polar} else {signal}))
  }
  #for (n,row) in (
    ("Best fit","SoC or custom ASIC","Small digital block","Student CPU project"),
    ("Space","Dedicated die","Shared die","Shared die"),
    ("Upload","One GDS file","DEF and gate-level netlist","DEF and gate-level netlist"),
    ("I/O","Full die I/O","Up to 73 signals*","Course interface"),
    ("Access","Open","Open","Eligibility required")
  ).enumerate() {
    let y=(55,68.5,78.5,92.5,105).at(n)
    for (j,value) in row.enumerate(){
      at(cols.at(j)+1.6,y+2.5,widths.at(j) - 2,[
        #set par(leading:3pt)
        #text(size:9.6pt,weight:if j==0 {700} else {450},fill:if j==0 {violet} else {midnight},value)
      ])
    }
    hair(0,(68.4,78.4,92.4,104.9,118.5).at(n),136,col:rgb("#a3afcb"))
  }
  #at(0,121,136,tiny([\* The #src("templates",underline[Factory template plan]) reserves one signal for reset. Recheck the selected revision.],c:quiet))
  #view("ring",0,131.5)
  #at(0,186.5,47,credit-line("ring",[MPC pad ring.],light:true))
  #at(52,131.5,84,[
    #head([Two views of the circuit],c:violet)
    A GDS file carries the layout geometry. For a shared chip, DEF describes the physical design, including where the cells sit. The gate-level netlist identifies the cells and their connections.

    #v(2.5mm)
    #head([Count the connections],c:violet)
    Factory lists 116 pads on the die and 96 pins on the package. Some pads carry power or ground. For a Frame project, check whether your signals fit the 73 available user connections.
  ])
  #at(0,196,136,move-to(4,badge([NEXT   /   FOLLOW THE ORDER   →],c:violet)))
]

// 05. All three clips are examples of the signed-out site.
#leaf(4,"Orders",[04   /   WORKSPACE PREVIEW],(("home","Order demo"),("templates","Signoff checks"),("shuttles","Shuttles")),light:true)[
  #at(0,11,136,title([TRACK AN ORDER],s:36pt,c:midnight))
  #at(0,30,136,lead([A file can be on the server while the order still needs review. Here is how to tell the stages apart in Factory’s public demo.],c:midnight))
  #for (i,row) in (
    ("submission","Submit the design",[
      The sample project, Sensor Bridge A7, uses Frame. Look for two files under the design name. The check mark confirms submission. A real upload requires an account.
    ]),
    ("order","Bind it to a shuttle",[
      Choose an available run, attach the submission and select services. Here the design is bound and review is pending. Payment follows a successful review and a quote.
    ]),
    ("production","Follow the build",[
      The production preview highlights wafer fabrication. Read the dates marked “Est.” as forecasts. Packaging and shipping have separate entries. This example has its own timeline.
    ])
  ).enumerate(){
    let y=45.5+i*44.5
    hair(0,y,136,col:rgb("#a3afcb"))
    point(0,y+3,rect(width:49.5mm,height:38.5mm,fill:white,stroke:.5pt+cloud))
    view(row.first(),1.75,y+22.25 - 0.5*46*art(row.first()).dimensions.last()/art(row.first()).dimensions.first())
    point(54,y+4.2,rect(width:8mm,height:6.6mm,fill:midnight,inset:0pt,
        align(center+horizon,badge([0#(i+1)],s:9pt))))
    at(64,y+4.9,72,display(13.8pt,row.at(1),color:midnight))
    at(54,y+14,82,row.last())
  }
  #at(0,179.6,136,credit-line("order",[Three public previews. Sensor Bridge A7 is the site’s example project.],light:true))
  #at(0,187.4,136,block(width:136mm,fill:midnight,inset:(x:3mm,y:2.4mm))[
    #set par(leading:3.2pt)
    #text(fill:polar,size:9.2pt)[#text(weight:750,fill:signal)[SIGNOFF]  Factory lists layout versus schematic, design rules, layer density, XOR and template checks before manufacturing.]
  ])
]

// 06. A dated first-party record of physical silicon.
#leaf(5,"Silicon",[05   /   FROM THE TEST BENCH],(("silicon","First-run results"),("meetup","Run 1 and Run 2")))[
  #at(0,11,136,title([BACK FROM THE FAB],s:35.2pt))
  #at(0,29.8,136,lead([What can you test once a chip arrives? Two designs from ECOS’s first open 55 nm run give very different answers.]))
  #view("t1",0,45)
  #at(0,112,136,credit-line("t1",[ECOS T1 layout and package. The marking identifies the 2512 run.]))
  #at(0,120,136,[
    #display(14pt,[T1   /   CHECK THE CLOCK],color:signal)
    #v(1.8mm)
    The ECOS team tested the phase-locked loop on T1 by measuring the clocks it produced. With an eightfold divider, the team reported outputs at 100 MHz and 50 MHz.
  ])
  #hair(0,141,136)
  #view("display",0,145)
  #at(0,190,77,credit-line("display",[YSYX-8-C2 on a test board.]))
  #at(81,145,55,[
    #display(13.4pt,[C2   /   CHECK THE BUS],color:signal)
    #v(1.8mm)
    These bars show C2 driving a display over QSPI. Other tests found problems with UART1 and I²C. A working screen tells you about one path through the chip.
    #v(1.5mm)
    #tiny([ECOS test report, 22 Sep 2026.])
  ])
  #point(0,197,jump(item("ics55"),block(width:136mm,fill:signal,inset:(x:2.8mm,y:1.35mm))[
    #badge([NEXT   /   #page-ref("ics55")],c:midnight) #h(3mm)#display(11.2pt,item("ics55").title,color:midnight)#h(1fr)#display(11pt,[→],color:midnight)
  ]))
]
