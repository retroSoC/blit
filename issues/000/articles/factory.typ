// Blit Editorial Team. Editorial text under CC BY 4.0.
// The signed-out interface and the two historical views retain ECOS Team rights.
#import "../layout.typ": *
#import "/templates/journal.typ": journal
#let page-body=journal.with("factory")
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
  let a = art(id)
  point(x,y,link(a.source_url,picture(a.id,width:a.print_mm*1mm)))
}
#let credit-line(id,body,light:false) = {
  let a=art(id)
  tiny([#link(a.reference_url,text(weight:700,fill:if light {violet} else {aqua})[© #a.credit_text])  /  #body],c:if light {quiet} else {rain})
}
#let leaf(n,slug,category,refs,body,light:false) = {
  let base=if n>=2 and n<=5 {white} else if light {polar} else {midnight}
  let high=if light {midnight} else {white}
  let key=if n>=2 and n<=5 {rgb("#075bd5")} else if light {violet} else {signal}
  let muted=if light {quiet} else {rain}
  if n>0 {pagebreak(weak:true)}
  page-body(story.section,if n==0 {"By "+editorial} else {"ECOS Factory   /   "+slug},
    dark:not light,fill:base,tint:key)[
    #set text(font:sans,size:10pt,fill:high)
    #set par(leading:4.85pt,spacing:4pt)
    #if n==0 {bookmark(story); map-return(signal)}
    #block(width:frame,height:215mm,above:0pt,below:0pt)[
      #let lane=if n in (0,1) {"RUNS"}else if n<=5 {"IP"}else if n<=7 {"FILES"}else{"SILICON"}
      #hair(0,0,136,col:key,wt:1.1pt)
      #at(0,3.6,102,badge(category,c:key))
      #at(101,3.6,35,align(right,badge([#lane    /    #page-number(n+1)],c:key)))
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

// Four native website stills and selectable, linked labels.
#leaf(0,"Overview",[TAPEOUT SERVICES    /    FIELD GUIDE],(("home","ECOS Factory"),("templates","Sharing options")))[
  #at(0,11,136,title([ECOS #text(fill:signal)[FACTORY]],s:66pt))
  #at(0,37.5,134,lead([You have a layout. Do you need a whole chip, or would one small corner of a shared chip do?]))
  #point(0,51,rect(width:136mm,height:43.5mm,fill:white))
  #view("ip-wafer",2,53)
  #at(106.5,55,28,[
    #badge([01  /  WAFER],c:violet)
    #v(3mm)
    #set par(leading:3.5pt)
    #text(size:9.6pt,fill:midnight,weight:650)[Follow the blue square. It marks one field among many on the wafer.]
  ])
  #for (i,p) in (("shot","SHOT"),("mpc-die","MPC DIE"),("slot","SLOT")).enumerate(){
    let x=i*46.2
    point(x,98,rect(width:43.6mm,height:29.3mm,fill:white))
    view("ip-"+p.first(),x+5.3,98.95)
    at(x,130,43.6,[
      #badge([0#(i+2)   /   #p.last()])
      #v(1.5mm)
      #tiny(([One exposure field.],[Several designs on one die.],[A 0.07 mm square example.]).at(i),c:polar,s:9.2pt)
    ])
  }
  #at(0,146.3,136,credit-line("ip-wafer",[Four frames from the Factory homepage animation. Each step changes scale.]))
  #hair(0,154.3,136)
  #at(0,158.2,65,[
    #head[One run, many projects]
    A shuttle groups designs for a fabrication run. ECOS Factory is the team’s online tapeout service. Pick a run, submit your files and track your order from review to delivery.
  ])
  #at(71,158.2,65,[
    #head[Read the map]
    The pattern in one exposure field repeats across the wafer. Zoom in on a single die within that field. Several small designs can share its perimeter and its connections to the outside world.
  ])
  #for (i,p) in ((1,"Shuttles"),(2,"IP Library"),(6,"Templates"),(8,"Orders")).enumerate(){
    point(i*34.6,192.5,move-to(p.first(),block(width:32.2mm,fill:signal,inset:(x:1.9mm,y:2.1mm))[
      #badge(upper(p.last()),c:midnight,s:8.4pt)#h(1fr)#badge([#(story.page+p.first()) →],c:midnight,s:8.4pt)
    ]))
  }
]

// 02. A dated schedule, deliberately separate from the public order demo.
#leaf(1,"Shuttles",[01   /   SHUTTLE SCHEDULE],(("shuttles","Live schedule"),("library","IP Library"),("meetup","Shenzhen report")))[
  #at(0,13,136,[#badge([ICS55   /   SUBMISSION DEADLINES])#h(1fr)#badge([AS OF #as-of],c:rain)])
  #for (i,s) in logbook.shuttles.enumerate() {
    let y=21+i*15.5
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
  #view("departures",0,70)
  #at(103,71,33,credit-line("departures",[Shuttle schedule. See the live listing before you submit.]))
  #at(0,95,136,title([READ THE SHUTTLE BOARD],s:28pt))
  #at(0,111,135,lead([Read the Templates column first. A design option in the catalog may be missing from the next run.]))
  #at(0,129,65,[
    #head[2512   /   The first open run]
    The 2512 run combined 44 designs, including student processors and tests for PLLs and SRAM. The count covers the whole run.
  ])
  #at(71,129,65,[
    #head[2704   /   Check the opening]
    The demo pairs Frame with 2704. The schedule lists only MPW for that run. For a Frame project, wait for a listing that includes it.
  ])
  #hair(0,162,136)
  #at(0,165.4,136,[#display(13.8pt,[BEFORE YOU DRAW A BLOCK],color:signal)#h(1fr)#move-to(2,badge([IP LIBRARY  /  #(story.page+2) →],c:aqua))])
  #at(0,173,136,[Turn the page to compare source code, IP packages and a memory compiler.])
  #view("catalog",0,179)
  #at(103,180,33,credit-line("catalog",[Search controls and catalog groups.]))
]

// The IP tour is part of Factory. Keep the heading in the running navigation.
#let azure = rgb("#075bd5")
#let sky = rgb("#eff5ff")
#let noteink = rgb("#415472")
#let port = rgb("#c6d6ef")
#let blue-head(body,s:14pt) = {
  display(s,body,color:azure)
  v(1.65mm)
}
#let section-name(body,s:33pt) = text(font:sans,weight:900,stretch:87.5%,
  top-edge:"cap-height",bottom-edge:"baseline",tracking:-.01em,fill:midnight,size:s,body)
#let fact(x,y,key,value,w:32) = {
  at(x,y,w,[
    #badge(key,c:noteink,s:8.3pt)
    #v(2mm)
    #display(16.5pt,value,color:azure)
  ])
}
#let ip-next(n,name) = point(0,193.5,move-to(n,block(width:136mm,fill:azure,inset:(x:3mm,y:2.2mm))[
  #badge([#upper(name)],c:white) #h(1fr)#badge([#(story.page+n) →],c:white)
]))

#leaf(2,"IP Library",[02   /   LIBRARY TOUR],(("library","Open the library"),("uart","UART source and notices")),light:true)[
  #at(0,10,136,section-name([ECOS #text(fill:azure)[IP Library]],s:42pt))
  #at(0,29,135,lead([Explore #logbook.categories.map(c=>c.count).sum() reusable blocks of chip intellectual property (IP). Some entries offer open-source RTL. Others supply models.],c:midnight,s:12.4pt))
  #hair(0,44.5,136,col:port,wt:.8pt)
  #for (i,c) in logbook.categories.enumerate(){
    let x=(0,35.3,71,106.2).at(i)
    at(x,48,33,[
      #display(23pt,str(c.count),color:azure)
      #v(1.3mm)
      #display(10.7pt,c.name,color:midnight)
    ])
  }
  #point(0,63.4,rect(width:136mm,height:60.3mm,fill:sky))
  #view("ip-index",2,65.4)
  #at(105.2,67,28.8,[
    #badge([01 / LIST],c:azure)
    #v(2.2mm)
    #set par(leading:3.45pt)
    #text(size:9.2pt)[Choose *ICS55 macros* to see the four process-specific blocks. Open a row to find its files and terms.]
  ])
  #at(0,126,136,credit-line("ip-index",[List view, #as-of. The SRAM card shows the catalog default.],light:true))
  #at(0,134.5,65,[
    #blue-head[02   /   Find a serial port]
    Type #code[UART] in the filter and open Peripherals. Two controllers match. Choose the APB4 entry and follow *View source* to inspect the transmitter and receiver.
  ])
  #view("ip-uart",70,134.5)
  #at(70,163.9,66,credit-line("ip-uart",[APB4 UART details.],light:true))
  #hair(0,171.8,136,col:port)
  #at(0,175,136,[
    #text(size:9.7pt)[#text(weight:720,fill:azure)[READ THE NOTICES]  The APB4 project uses MulanPSL-2.0. Some RTL files retain Solderpad Hardware License 0.51 notices. Check the files you plan to reuse.]
  ])
  #ip-next(3,"What does each entry offer?")
]

#leaf(3,"IP Library",[03   /   READING AN ENTRY],(("library","Catalog"),("pll","PLL models"),("phy","DDR PHY record")),light:true)[
  #at(0,10,136,section-name([Look for the #text(fill:azure)[delivery type]],s:32pt))
  #at(0,26.5,136,lead([The UART entry takes you to source code. Compare the three actions below to see what else a designer can obtain.],c:midnight,s:12.5pt))
  #for (i,row) in (
    ("ip-pll","PUBLISHED PACKAGE","Open the PLL package",[
      Factory points to a fixed set of files. The PLL includes a simulation model and a physical abstract. Its Liberty files list pins but contain no timing arcs.
    ]),
    ("ip-phy","CATALOG RECORD","Check what exists",[
      The DDR3/2 interface is listed as *In verification*. Its project describes the block, but the public record supplies no implementation you can drop into a design.
    ]),
    ("ip-compiled","GENERATED PACKAGE","Configure a memory",[
      SRAM and ROM offer *Configure*. Choose the number of words and the bits in each word. Factory previews a specific memory block, called a macro.
    ])
  ).enumerate(){
    let y=43+i*43.4
    hair(0,y,136,col:port,wt:.75pt)
    let a=0
    view(row.first(),a,y+4)
    at(a,y+33.7,66,credit-line(row.first(),[ #(("PLL","DDR PHY","ROM").at(i)) card.],light:true))
    at(71 - a,y+4,65,[
      #badge([#page-number(i+1)  /  #row.at(1)],c:azure,s:8.45pt)
      #v(2.1mm)
      #blue-head(row.at(2),s:13.4pt)
      #set par(leading:4.2pt)
      #text(size:9.65pt,row.last())
    ])
  }
  #at(0,175,136,[
    #text(size:9.6pt)[#text(weight:720,fill:azure)[CHECK THE LICENSE]  The catalog marks the two memories and PLL as silicon-proven. All four ICS55 entries still list their license as being finalized. Check the terms before reuse.]
  ])
  #ip-next(4,"Compare two memories")
]

#let memory-leaf(i) = {
  let ram = i==0
  let a = logbook.memory.at(i)
  let key = lower(a.name)
  let view-id = "ip-"+key
  let total = a.bits*a.words/8/1024
  let area = str(a.area)
  let grouped = area.slice(0,area.len() - 3)+","+area.slice(area.len() - 3)
  let latency = str(a.access_ps/1000)
  let ratio = calc.round(logbook.memory.first().area / logbook.memory.last().area, digits:2)
  let refs=if ram { (("sram","SRAM Compiler"),("sram-files","SRAM package"),("library","IP Library")) }
           else { (("rom","ROM Compiler"),("rom-files","ROM package"),("silicon","ECOS report")) }
  leaf(4+i,"IP Library",if ram {[04   /   MEMORY COMPILERS     1 OF 2]} else {[05   /   MEMORY COMPILERS     2 OF 2]},refs,light:true)[
    #at(0,10.4,136,section-name([#text(fill:azure,a.name) Compiler],s:34pt))
    #at(100,10.9,36,align(right,display(29pt,[#total KiB],color:azure)))
    #at(0,26.5,136,lead(if ram {[Give a processor a place to write temporary data. Set 1,024 words and 32 bits per word. Leave the bit write mask off.]}
      else {[Keep the same capacity for a table of constants. Choose one bank and a column mux of eight. Where does the data come from?]},c:midnight,s:12.1pt))
    #point(0,41,rect(width:136mm,height:42.6mm,fill:sky))
    #view(view-id,2,43.2)
    #at(96,43.4,38,[
      #badge([MACRO PREVIEW],c:azure,s:8pt)
      #v(1.9mm)
      #set par(leading:3.85pt)
      #text(size:9.6pt,if ram {[Select column mux *4*. Check that Capacity reads *32 Kbit*. A word holds four bytes.]}
        else {[The preview shows a single read port. Find the memory bank above the decode and sense circuits.]})
    ])
    #at(0,85.8,136,credit-line(view-id,[#a.name preview  /  #a.instance],light:true))
    #at(0,94,136,[#badge([ONLINE ESTIMATES],c:azure) #h(1fr)#badge(logbook.corner,c:noteink)])
    #hair(0,99.4,136,col:port)
    #point(0,99.6,rect(width:136mm,height:15.8mm,fill:sky))
    #fact(2,103,"AREA",[#grouped µm²],w:48)
    #fact(49,103,"READ ACCESS",[#latency ns],w:48)
    #fact(98,103,"PACKAGE",[#(a.files) files],w:36)
    #hair(0,115.7,136,col:port)
    #view(view-id+"-pins",if ram {11} else {1},120.6)
    #at(0,144,54,credit-line(view-id+"-pins",[Pin detail.],light:true))
    #at(58,120,78,[
      #blue-head(if ram {[Follow a write]} else {[Follow a read]})
      #set par(leading:4pt)
      #text(size:9.8pt,if ram {[
        Pick one of 1,024 locations with #code[A\[9:0\]]. With the chip enabled, pull #code[GWEB] low to write #code[D\[31:0\]]. On a read, look for the word on #code[Q\[31:0\]].
      ]} else {[
        #code[A\[9:0\]] selects a word. Read it on #code[Q\[31:0\]]. There is no write data bus. For simulation, replace the zero-filled #code[.romcode] file with one binary word per line.
      ]})
    ])
    #hair(0,152,136,col:port)
    #at(0,156,136,[
      #blue-head(if ram {[Package   /   Eight timing files]} else {[Package   /   One extra file]},s:13.8pt)
      #set par(leading:4.3pt,spacing:4.4pt)
      #text(size:9.6pt,if ram {[
        The datasheet describes the interface. Verilog models support simulation and integration. LEF gives the layout tools a footprint and pin locations.

        Eight Liberty files describe timing and power at different corners. The CPF file records power intent.
      ]} else {[
        Keep the filename. Supply 1,024 words of 32 bits in ascending address order, most significant bit first.

        For silicon, request code replacement and a matching layout in the Factory order notes. Local edits affect simulation only.
      ]})
    ])
    #at(0,183.7,136,tiny(if ram {[#text(fill:azure,weight:700)[COMPARE]  This SRAM occupies about #(ratio)× the estimated area of the ROM opposite.]} else {[#text(fill:azure,weight:700)[SCALE]  The two previews fit their own windows. Use the area figures to compare these instances.]},c:quiet))
    #ip-next(if ram {5} else {6},if ram {"Compare with ROM"} else {"Choose a tapeout template"})
  ]
}
#memory-leaf(0)
#memory-leaf(1)

// 07. Compare the boundary that belongs to one project.
#leaf(6,"Templates",[06   /   DESIGN SPACE],(("templates","Compare templates"),("home","Wafer map")))[
  #at(0,11,136,title([WHO GETS THE DIE?],s:37pt))
  #at(0,31,136,lead([Inside the blue outline on the left, one design has the die to itself. On the right, three blocks share a die.]))
  #at(0,48,66,[#badge([A   /   MPW])#h(1fr)#badge([DEDICATED],c:rain)])
  #at(71,48,65,[#badge([B   /   MPC])#h(1fr)#badge([SHARED],c:rain)])
  #view("ip-mpw-symbol",5,55)
  #view("ip-mpc-symbol",76,55)
  #at(0,115,65,[
    #head[One design per die]
    In a multi-project wafer (MPW) run, neighboring projects share the wafer. You get a die of your own. If your design needs its own arrangement of input and output pads, start here.
  ])
  #at(71,115,65,[
    #head[Several designs per die]
    A multi-project chip (MPC) puts several projects inside one pad ring. The projects share the package, board and test infrastructure. Each project has to fit the chosen interface.
  ])
  #at(0,150,136,credit-line("ip-mpw-symbol",[Official MPW and MPC template illustrations. The shapes are schematic.]))
  #hair(0,158.5,136)
  #at(0,163,136,[
    #head[Does your block fit?]
    Count the signals your block must expose. If the shared interface meets that need, compare the Frame and OSOC options. Otherwise, look at a dedicated die.
  ])
  #at(0,193.2,136,move-to(7,badge([NEXT   /   CHECK THE HANDOFF FILES   #(story.page+7) →])))
]

// 08. A light page for looking up the interface contract.
#leaf(7,"Handoff",[07   /   FILES AND INTERFACES],(("templates","Template details"),("home","Submission guide")),light:true)[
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
  #at(0,196,136,move-to(8,badge([NEXT   /   FOLLOW THE ORDER   →],c:violet)))
]

// 09. All three clips are examples of the signed-out site.
#leaf(8,"Orders",[08   /   WORKSPACE PREVIEW],(("home","Order demo"),("templates","Signoff checks"),("shuttles","Shuttles")),light:true)[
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

// 10. A dated first-party record of physical silicon.
#leaf(9,"Silicon",[09   /   FROM THE TEST BENCH],(("silicon","First-run results"),("meetup","Run 1 and Run 2")))[
  #view("t1",0,11)
  #at(0,78,136,credit-line("t1",[ECOS T1 layout and package. The marking identifies the 2512 run.]))
  #at(0,87,136,title([BACK FROM THE FAB],s:28pt))
  #at(0,102,136,lead([What can you test once a chip arrives? Two designs from ECOS’s first open 55 nm run give very different answers.]))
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
