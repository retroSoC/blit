// Blit Issue 000. Editorial copy CC BY 4.0. Blit run in the issue000 workspace.
#import "../layout.typ": *
#import "/templates/journal.typ": journal
#let page-body=journal.with("ecc")
#let story = item("ecc")
#let obs = json("../ecc-data.json")
#let carbon = rgb("#141c22")
#let ash = rgb("#c0cdd2")
#let cream = rgb("#f9f6ec")
#let lead = rgb("#172329")
#let rust = rgb("#b44313")
#let teal = rgb("#096c6a")
#let coal = rgb("#4a5b5f")
#let mint = rgb("#78e5cf")
#let flare = rgb("#ff8848")
#let edge = rgb("#9badae")
#let place-it(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,body))
#let cap(s, body, f:cream) = big("Anton",s,body,color:f)
#let tag(body, f:flare, s:8.6pt) = text(font:mono,size:s,fill:f,ligatures:false,top-edge:"cap-height",bottom-edge:"baseline",body)
#let deck(body, f:cream, s:13pt) = {
  set par(leading:5.1pt)
  text(fill:f,weight:650,size:s,body)
}
#let micro(body, f:ash) = {
  set par(leading:4.2pt)
  text(size:8.6pt,fill:f,body)
}
#let sub(body, f:flare) = {
  display(13pt,body,color:f)
  v(1.9mm)
}
#let turn(offset,body) = link((page:story.page+offset,x:0pt,y:0pt),body)
#let hair(x,y,w,f,wt:.55pt) = point(x,y,line(length:w*1mm,stroke:wt+f))
#let pict(id,x,y,w) = {
  let art = find-art("run-"+id)
  point(x,y,link(art.download_url,picture(art.id,width:w*1mm)))
}
#let plot-credit(id,body) = link(find-art("run-"+id).source_url,body)
#let row-pair(y,a,b) = {
  place-it(0,y,65,a)
  place-it(71,y,65,b)
}
#let leaf(n,slug,refs,body) = {
  let dark = n < 6
  let i = calc.rem(n,6)
  let accent = if dark {flare} else {rust}
  let low = if dark {ash} else {coal}
  let ground = if dark {carbon} else {cream}
  let records=("","RTL   /   TWO OPERANDS","MAPPED NETLIST","PLACED DEF","ROUTED DEF","HARDEN OUTPUTS","","WORKSPACE FILES","STEP REGISTER","DEPENDENCY GRAPH","CHECK REPORTS","GDS DETAIL")
  let txt = if dark {cream} else {lead}
  if n > 0 {pagebreak(weak:true)}
  page-body(story.section, if i==0 {"By "+editorial} else {"ECC   /   "+slug}, fill:ground,dark:dark,tint:accent)[
    #set text(size:10pt,fill:txt)
    #set par(leading:5pt,spacing:5pt)
    #if i==0 {
      show heading: it => []
      place(top+left,heading(level:1,bookmarked:true,story.chapters.at(if dark {0} else {1}).title))
    }
    #block(width:136mm,height:215mm,above:0pt,below:0pt)[
      #if i==0 {
        place-it(0,0,104,tag(if dark {[GCD    /    RTL TO GDS    +    #page-number(i+1)   #upper(slug)]} else {[ECC    /    ARCHITECTURE    +    #page-number(i+1)   #upper(slug)]},f:accent))
      } else {
        place-it(0,-1,104,[
          #box(fill:accent,inset:(x:1.9mm,y:1mm),tag([#if dark [PART I] else [PART II]  /  #page-number(i+1)],f:ground))
          #h(2mm)#tag(records.at(n),f:low,s:9pt)
        ])
      }
      #for p in range(6) {
        point(104+p*5.5,0,rect(width:4.2mm,height:2.25mm,fill:if p==i {accent} else if dark {rgb("#40535b")} else {rgb("#d8d6ce")}))
      }
      #body
      #hair(0,205,136,if dark {rgb("#63747a")} else {edge})
      #place-it(0,208.3,136,[
        #set text(size:8.5pt,weight:600,fill:low)
        #for (j,r) in refs.enumerate() {
          if j!=0 {h(3mm)}
          source(r.first(),underline(stroke:.33pt,offset:1.5pt,r.last()))
        }
        #h(1fr)#turn(if dark {6} else {0},display(9pt,if dark {[INSIDE ECC   /   #(story.page+6)]} else {[RTL TO GDS   /   #story.page]},color:accent))
      ])
    ]
  ]
}
#let stat(x,y,w,t,s,f:flare,low:ash) = place-it(x,y,w,[
  #cap(23pt,t,f:f)
  #v(2.2mm)
  #micro(s,f:low)
])
#let intro-pair(y,title,copy,accent:flare) = {
  place-it(0,y,39,display(15pt,title,color:accent))
  place-it(43,y,93,copy)
}
#let section-name(t,dark:true,s:32pt) = place-it(0,8,136,cap(s,t,f:if dark {cream} else {lead}))
#let clock-plot = {
  // The rows are sampled immediately before the rising edge in the attached CSV.
  let samples = obs.samples
  let x0 = 27
  let dx = 9.5
  let channels = ("req_val","req_rdy","resp_val","resp_rdy")
  let lights = (mint,mint,flare,flare)
  for (n,v) in samples.enumerate() {
    let x = x0 + n*dx
    if v.ns in (35,125) {point(x - 1,6,rect(width:2mm,height:48mm,fill:rgb("#544336")))}
    point(x,6,line(end:(0mm,48mm),stroke:.4pt+rgb("#53636c")))
    place-it(x - 4,0,8,align(center,tag(str(v.ns),f:if v.ns in (35,125) {flare} else {ash},s:8pt)))
  }
  place-it(0,0,22,tag([ns],f:ash))
  for (j,key) in channels.enumerate() {
    let y = 9 + j*11.8
    place-it(0,y+1.6,25,tag(key,f:lights.at(j),s:8.7pt))
    for (i,v) in samples.enumerate() {
      let x = x0 + i*dx - dx/2
      let dy = (1 - v.at(key))*5.6
      if i>0 and samples.at(i - 1).at(key)!=v.at(key) {
        point(x,y,line(end:(0mm,5.6mm),stroke:1.3pt+lights.at(j)))
      }
      hair(x,y+dy,dx+.04,lights.at(j),wt:1.3pt)
    }
  }
}
// 42
#leaf(0,"The design",(("ecos-ecc","ECOS Chip Compiler"),("ecc-rtl","GCD RTL"),("ecc-kit","ICsprout55 v2")))[
  #map-return(rgb("#ff924e"))
  #place-it(0,8,136,cap(44pt,[ECOS CHIP #text(fill:flare)[COMPILER]]))
  #place-it(0,26.4,133,deck([How does a question as simple as “What’s the largest number that divides both 12 and 8?” turn into a pattern of metal?],s:13.5pt))
  #pict("gcd",0,44,108)
  #place-it(112,44,26,cap(26pt,[ECC],f:flare))
  #place-it(112,57,24,micro[The ECOS flow, seen through one tiny circuit.])
  #hair(112,83,24,flare)
  #place-it(112,87,24,tag([GCD],f:mint))
  #place-it(112,93,25,micro[Greatest common divisor])
  #place-it(112,115,24,tag([ICS55],f:mint))
  #place-it(112,121,24,micro[55 nm library \ 9-track cells])
  #place-it(112,139,24,tag([10 ns],f:mint))
  #place-it(112,145,25,micro[Clock target])
  #place-it(0,156,136,micro[01   /   #plot-credit("gcd")[Blit’s GCD run.] Metal and via shapes from the exported GDS, in editorial colours.])
  #row-pair(166,[
    #sub[Start with an answer]
    The answer is four. The interesting part is how the circuit knows when to say so. We followed two numbers through a Verilog design, then followed the design all the way to this layout.
  ],[
    #sub[Read the layers]
    The fine lines connect small pieces of logic. The broad grid carries power across the block. ECC organised the steps that put them together. Let’s go back to the very first clock edge.
  ])
]
// 43
#leaf(1,"Simulation",(("ecc-rtl","ECOS / gcd.v"),("ecc-guide","ICS55 tutorial"),("ecos-ecc","ECC project")))[
  #section-name([IT STARTS WITH RTL])
  #place-it(0,25,132,deck[The output already reads 4 at the first subtraction. Would you take it? Watch the two wires that tell you when to trust it.])
  #hair(0,42,136,flare)
  #place-it(0,46,136,tag([01   /   ONE TRANSACTION     •     10 ns BETWEEN SAMPLES],f:ash))
  #point(0,55,block(width:136mm,height:56mm,clock-plot))
  #place-it(0,112,136,micro[Blit simulation   /   Values sampled at rising edges. The shaded columns mark accepted transfers.])
  #row-pair(121,[
    #sub[One request, two numbers]
    In register-transfer level (RTL) code, two 16-bit operands share a 32-bit request. The upper half holds 12 and the lower half holds 8. At 35 ns both request signals are high. The unit takes the pair.
  ],[
    #sub[Subtract or swap]
    Subtract the smaller number from the larger one. Swap the registers when the left one is smaller. The common divisors stay the same. When the right register reaches zero, the left one holds the answer.
  ])
  #hair(0,159,65,flare,wt:1.3pt)
  #hair(71,159,65,mint,wt:1.3pt)
  #row-pair(163,[
    #sub[45 ns   /   Not valid]
    The subtraction output reads 4, but the response is still invalid. On the next sample that same bus reads 65,532. Without the valid signal, neither number is an answer.
  ],[
    #sub([125 ns   /   Accepted],f:mint)
    We held the receiver back for two edges, at 105 and 115 ns. The circuit held its answer. Only at 125 ns did both response wires read high together. That’s when 4 changed hands.
  ])
]
// 44
#leaf(2,"Synthesis",(("ecc-rtl","GCD source"),("ecc-guide","ECC tutorial"),("ecc-kit","ICS55 libraries")))[
  #section-name([FROM LOGIC TO LAYOUT])
  #place-it(0,26,132,deck[Where did the two registers go? Ask the synthesis tool for its inventory, then find those same bits on the opposite page.])
  #place-it(0,44,66,cap(84pt,str(obs.cell_count),f:flare))
  #place-it(0,74,66,display(15pt,[MAPPED CELLS],color:cream))
  #place-it(67,45,69,[
    #sub[One design, two counts]
    An early Yosys report counts 271 generic cells. After mapping, a new tally describes actual library parts. We counted the instances in the final synthesis netlist and checked them against the log.
  ])
  #let share = 136*obs.mix.LVT/obs.cell_count
  #point(0,87,rect(width:share*1mm,height:7mm,fill:mint))
  #point(share,87,rect(width:(136 - share)*1mm,height:7mm,fill:rgb("#538ba2")))
  #place-it(0,97,136,[#tag([153   /   LOW THRESHOLD],f:mint)#h(1fr)#tag([142   /   STANDARD],f:ash)])
  #place-it(0,105,136,micro[Blit tally   /   Cell names in the mapped Verilog identify the two threshold-voltage families.])
  #row-pair(118,[
    #sub[The memory of a calculation]
    The two 16-bit words need 32 bits of storage. The controller keeps two more bits to remember its state. Look up the mapped flip-flops and you’ll find 34, all of the same type.
  ],[
    #sub[The cost of a choice]
    A low-threshold cell generally switches faster but leaks more current. A library gives the mapper alternatives. Our tally describes this run alone. A new constraint can change which parts it picks.
  ])
  #hair(0,154,136,flare)
  #stat(0,161,53,[1,227.24 μm²],[Mapped area reported by Yosys],f:mint)
  #place-it(57,161,79,[
    That area is the sum of the library footprints. A usable floorplan also needs room for connections, physical cells and power. The next tool has to find space for all three.
    #v(3mm)
    #tag([YOSYS   /   0.70+16],f:ash)
  ])
]
// 45
#leaf(3,"Placement",(("ecc-kit","ICsprout55 / 9T"),("ecc-arch","ECC flow builder")))[
  #section-name([06   /   FIND A HOME FOR EACH BIT],s:28pt)
  #place-it(0,25,134,deck[Put two related cells close together and the connection can be short. Crowd too many cells together and the wires can’t get through.])
  #pict("placement",30,43,106)
  #stat(0,44,26,[31],[Rows])
  #stat(0,66,26,[54],[Signal pins])
  #stat(0,88,26,[34],[Flip-flops])
  #hair(0,110,26,ash)
  #place-it(0,116,26,micro[Size (μm)])
  #place-it(0,122,26,display(13pt,[59.4 × 59.8],color:mint))
  #place-it(0,139,26,tag([PLACED DEF],f:ash))
  #place-it(0,153.5,136,micro[#plot-credit("placement")[Blit drawing from placed DEF and cell LEFs.] Orange marks flip-flops, ivory the two clock gates.])
  #row-pair(165,[
    #sub[Read a row]
    Each strip has sites 0.2 μm wide. The cells share a height of 1.8 μm but take up different numbers of sites. The dark gaps leave room for later changes.
  ],[
    #sub[Count again]
    The placement file lists 410 components, including 91 tap cells. It counts physical objects as well as logic. Look for the registers before comparing totals across steps.
  ])
]
// 46
#leaf(4,"Clock and routing",(("ecc-config","Routing settings"),("ecc-policy","ECC step inputs")))[
  #section-name([11   /   DRAWING THE FINAL WIRES],s:28pt)
  #place-it(0,25,134,deck[Follow the orange line in from the left. The clock arrives on one pin, but it has to reach storage elements all over the block.])
  #pict("clocks",0,43,106)
  #place-it(110,44,27,cap(24pt,[7],f:mint))
  #place-it(110,55,26,micro[Clock nets])
  #hair(110,69,26,ash)
  #place-it(110,75,27,cap(22pt,[361],f:mint))
  #place-it(110,86,26,micro[Signal nets])
  #hair(110,100,26,ash)
  #place-it(110,106,27,tag([444.2 μm],f:flare))
  #place-it(110,113,26,micro[Clock wiring, summed over all seven nets.])
  #place-it(110,139,26,tag([ROUTED DEF],f:ash))
  #place-it(0,153.5,136,micro[#plot-credit("clocks")[Blit trace]   /   Clock routes from DEF over GDS metal. Lines widened for clarity. Orange is the input net.])
  #row-pair(165,[
    #sub[A clock splits]
    The input net feeds two clock gates and a buffer. Follow their outputs in mint. Buffers and gates divide one clock distribution network into several named nets.
  ],[
    #sub[A route changes layers]
    The pin starts on MET3. At the first bend a via carries the signal down to MET2. A turn in the drawing can also be a step in the third dimension.
  ])
]
// 47
#leaf(5,"Handoff",(("ecc-guide","Harden outputs"),("ecc-shuttle","FSiC / p. 8"),("ecc-talk","COSCUP 2026")))[
  #section-name([WHAT LEAVES THE TOOL?])
  #place-it(0,25,134,deck[Three views of one reusable block. Pick the file that answers the question the next designer needs to ask.])
  #for (j,t) in (("GDS","Which shapes belong on each layer?","The detailed geometry, including the cells inside this block."),
                ("LEF","How much space should I reserve?","Our abstract defines 56 pins, including power and ground."),
                ("LIB","How will this block affect timing?","The exported Liberty model describes timing for 54 signal pins.")).enumerate() {
    let y = 44+j*20
    hair(0,y,136,rgb("#627178"))
    place-it(0,y+4,21,cap(18pt,t.at(0),f:mint))
    place-it(24,y+3.5,112,[#display(12pt,t.at(1),color:cream)#v(1.4mm)#micro(t.at(2))])
  }
  #hair(0,104,136,flare,wt:1.3pt)
  #place-it(0,109,136,tag([SILICON FILE    /    ECOS2507    •    A SEPARATE PROJECT]))
  #point(0,118,link(find-art("team-shuttle").source_url,picture("team-shuttle",width:50mm)))
  #place-it(0,171,55,micro[#link(find-art("team-shuttle").source_url,[Layout © ECOS Team])])
  #place-it(56,118,80,[
    #sub[When the chips came back]
    A 55 nm test shuttle took a retroSoC design through fabrication. ECOS reports about 73,000 cell instances and 128 KB of on-chip memory in a 4 mm² die. The team used a board to test the returned silicon.

    Our GCD run ends with files. The team’s shuttle went further. Its exact tool versions are undocumented here.
    #v(1.7mm)
    #jump(founders,tag([SEE THE SHUTTLE   /   08],f:mint))
  ])
  #hair(0,184,136,flare)
  #place-it(0,189,135,turn(6,display(14pt,[Which step made these files?   Follow 21 / HARDEN.],color:flare)))
]
// 48
#leaf(6,"Architecture",(("ecos-ecc","ECOS / ECC"),("ecc-arch","Flow builder"),("ecc-protocol","Tool interface")))[
  #section-name([INSIDE THE COMPILER],dark:false,s:39pt)
  #place-it(0,28,134,deck([Start from a tiny patch of that metal grid. Who put it there? To answer, work backwards through the records that ECC keeps.],f:lead))
  #pict("junction",0,45,136)
  #point(5,50,box(fill:flare,inset:(x:2.5mm,y:1.8mm),tag([21 / HARDEN],f:carbon)))
  #place-it(0,116,136,micro([#plot-credit("junction")[Blit]   /   GDS detail, 32 × 16 μm. The orange label marks the export step. Routing took place earlier.],f:coal))
  #row-pair(128,[
    #sub([Two ways in],f:rust)
    We ran the command-line version of ECOS Chip Compiler. A developer can also use its Python library, #tag([chipcompiler],f:teal), to build a flow. ECOS Studio supplies a separate graphical interface.
  ],[
    #sub([One record to follow],f:rust)
    The flow builder assembles a sequence of named steps. Each has a tool, inputs and a place to write results. A record of the run lets us trace this image back to the design that produced it.
  ])
  #point(0,169,block(fill:lead,width:136mm,height:30mm)[
    #place-it(4,4,128,tag([READ BACKWARDS   /   OUR GCD WORKSPACE],f:mint))
    #for (j,t) in (("21","Harden"),("12","Filler"),("11","Route"),("01","Synthesis")).enumerate(){
      place-it(4+j*33,14,32,[#tag(t.first()) #display(11pt,t.last(),color:cream)])
      if j < 3 {place-it(30+j*33,14,6,display(11pt,[→],color:flare))}
    }
    #place-it(4,23,128,micro[Selected steps, in reverse order. Intervening work omitted.])
  ])
]
// 49
#leaf(7,"Workspace",(("ecc-lock","Tool versions"),("ecc-guide","Workspace guide"),("ecc-config","Parameters")))[
  #section-name([WHERE THE RUN LIVES],dark:false)
  #place-it(0,25,132,deck([A project describes what to build. Each workspace contains a run. We kept our failed attempt and started fresh in issue000.],f:lead))
  #point(0,44,block(width:136mm,height:44mm,fill:lead)[
    #place-it(4,4,130,tag([AT THE PROJECT ROOT   /   LINUX x86-64],f:mint))
    #for (j,cmd) in ("ecc project set design.rtl gcd.v","ecc run --preset rtl2gds --workspace issue000","ecc status --workspace issue000").enumerate() {
      place-it(4,14+j*8,131,[#tag("$") #tag(cmd,f:cream,s:9.2pt)])
    }
  ])
  #place-it(0,91,136,micro([Selected commands. See the engineering record for setup, library paths and the full run.],f:coal))
  #for (i,line) in (
    ("01","ecc.toml","Start here. Our project names the top module gcd, its Verilog file and the clock template. The 10 ns period is an input to the tools."),
    ("02","origin/","Check the copy of the RTL that this workspace actually read. A later change to the project file need not change an older result."),
    ("03","home/flow.json","Find the tool, state and output directory of a step. Our 11th entry points to the router. Its DEF records routed segments and vias."),
    ("04","config/","Inspect the effective settings. Our EMIR configuration points to the PDK’s typical technology file in place of the packaged test data.")
  ).enumerate() {
    let y=101+i*21
    hair(0,y,136,edge)
    place-it(0,y+3,43,[#tag(line.at(0),f:rust) #tag(line.at(1),f:lead,s:8.3pt)])
    place-it(45,y+3,91,text(size:9.5pt,line.last()))
  }
  #hair(0,185,136,rust,wt:1pt)
  #place-it(0,189,136,micro([Run identity   /   ECC build 8fd2355 · CLI reports 0.1.0a12 · OSS CAD Suite 2026-10-14 · ICS55 v2, revision 525ac37. The bundle’s older PDK was left unused.],f:coal))
]
// 50
#leaf(8,"Toolchain",(("ecc-arch","Step definitions"),("ecc-protocol","Tool contract"),("ecc-lock","Build pins")))[
  #section-name([THE TOOLS BEHIND THE FLOW],dark:false,s:29pt)
  #place-it(0,24,134,deck([ECC delegates. To see the division of labour, follow one small design through the first twelve entries in its run record.],f:lead))
  #point(0,40,rect(width:136mm,height:9mm,fill:lead))
  #place-it(1,43,12,tag([STEP],f:mint))
  #place-it(14,43,73,tag([OPERATION],f:mint))
  #place-it(91,43,42,tag([TOOL],f:mint))
  #for (i,step) in obs.steps.slice(0,12).enumerate() {
    let y=49+i*8.65
    if i in (5,7,8,10) {point(0,y,rect(width:136mm,height:8.6mm,fill:rgb("#d8ede6")))}
    hair(0,y,136,edge)
    place-it(0,y+2.5,12,tag(page-number(i+1),f:rust))
    place-it(14,y+2.3,77,display(10.9pt,step.at(0),color:lead))
    place-it(91,y+2.5,45,tag(step.at(1),f:teal))
  }
  #hair(0,153,136,edge)
  #place-it(0,156,136,micro([Blit   /   Workspace issue000. The preset skips optional differential optimisation. Step 07 still sizes cells.],f:coal))
  #row-pair(166,[
    #sub([A common interface],f:rust)
    Each module implements the same contract. For example, #tag([build_step],f:teal) declares inputs and outputs. Once the workspace and configuration are ready, #tag([run_step],f:teal) hands the job to the tool.
  ],[
    #sub([A visible change],f:rust)
    At 06 the placer chooses locations. At 08 the clock tool adds four buffers. At 09 the legaliser brings cells onto valid sites. The sizer revisits timing before routing.
  ])
]
// 51
#leaf(9,"Dependencies",(("ecc-policy","Input selection"),("ecc-arch","Step order"),("ecc-guide","Run reports")))[
  #section-name([ONE LAYOUT, MANY READERS],dark:false,s:30pt)
  #place-it(0,25,134,deck([Four jobs can run in parallel here. What lets one checker start before another has finished? Look at what they read.],f:lead))
  #point(0,43,block(width:136mm,height:92mm,fill:lead)[
    #place-it(5,5,125,tag([AFTER ROUTING   /   SELECTED DEPENDENCIES],f:mint))
    #place-it(5,21,37,cap(43pt,[12],f:flare))
    #place-it(5,38,38,display(14pt,[FILLER],color:cream))
    #place-it(5,47,36,micro[Placed and routed design with gap fillers.])
    #hair(37,34,8,flare,wt:1.25pt)
    #point(45,17.5,line(end:(0mm,53.6mm),stroke:1.25pt+flare))
    #for (i,t) in (("13","LVS","Connections"),("14","DRC","Design rules"),("15","Antenna","Charge risk"),("16","LEC","Logic"),("17","RCX","Parasitics")).enumerate(){
      let y=17.5+13.4*i
      hair(45,y,6,flare,wt:1.25pt)
      point(51,y - 1,circle(radius:1mm,fill:flare))
      place-it(55,y - 1.1,9,tag(t.first()))
      place-it(65,y - 1.5,28,display(11.3pt,t.at(1),color:cream))
      place-it(93,y - 1.4,41,text(size:9.2pt,fill:cream,t.last()))
    }
    #place-it(5,80,126,micro[Blit schematic. Lines show the shared design input, omitting other inputs and control dependencies.])
  ])
  #row-pair(142,[
    #sub([Follow the input],f:rust)
    Multiple steps can read the same design. ECC’s input policy directs checks back to the filler output. For logic equivalence, the checker also needs a reference netlist. We traced that file to synthesis.
  ],[
    #sub([Follow the numbers],f:rust)
    Extraction estimates the resistance and capacitance of wires. Timing analysis uses those estimates to revisit a question first asked before placement. Can the signals arrive in time?
  ])
  #hair(0,182,136,rust,wt:1pt)
  #place-it(0,186,136,[#tag([18  TIMING   /   19  POWER   /   20  EMIR   /   21  HARDEN],f:rust)
    #v(1.8mm)#micro([With modelled activity at 1.2 V, 25 °C and typical RC, power was estimated at 39.93 μW. EMIR checked 6,419 applicable items for electromigration and found zero violations.],f:coal)])
]
// 52
#leaf(10,"Evidence",(("ecc-guide","Checks and reports"),("ecc-config","Corner selection"),("ecc-rtl","Original RTL")))[
  #section-name([WHAT MAKES A DESIGN READY?],dark:false,s:29pt)
  #place-it(0,24,134,deck([“Passed” only makes sense alongside the question a tool was asked. Two checks of this very circuit had different starting points.],f:lead))
  #for x in (0,45,92) {hair(x,42,42,teal,wt:1.4pt)}
  #stat(0,47,42,[13 / 13],[Timing corners read],f:teal,low:coal)
  #stat(45,47,44,[+0.936 ns],[Worst setup slack],f:teal,low:coal)
  #stat(92,47,44,[+0.116 ns],[Worst hold slack],f:teal,low:coal)
  #place-it(0,69,136,micro([Blit   /   10 ns target. Tightest setup at MAX_125/Cworst (125 °C), hold at MIN_m40/Cbest (−40 °C). These are static timing estimates.],f:coal))
  #hair(0,82,136,edge)
  #intro-pair(86,[RTL vs gates \ #tag([UNPROVEN],f:rust)],[
    An optional check stopped when the mapper split a bus into individually named ports. Even with matching port names, Kepler could not model a clock gate. All eight test cases matched in the RTL and gate simulations.
  ],accent:rust)
  #hair(0,114,136,edge)
  #intro-pair(118,[After routing \ #tag([PROVEN],f:teal)],[
    Kepler proved equivalence between the synthesised netlist and the netlist after filler insertion. This comparison starts downstream of the RTL question. A proof here leaves the earlier question open.
  ],accent:teal)
  #hair(0,144,136,edge)
  #intro-pair(148,[Physical checks],[
    The in-flow design rule and antenna checks each reported zero violations. The connectivity comparison found no discrepancies between the DEF and the netlist. These checks precede final GDS export.
  ],accent:lead)
  #point(0,177,block(fill:lead,width:136mm,height:24mm)[
    #place-it(4,4,129,[#tag([ECC CHECKLIST   /   68 PASSED   ·   3 ATTENTION   ·   0 BLOCKED],f:flare)
      #v(1.6mm)#text(size:9pt,fill:cream)[The antenna and EMIR reports call for review. An optional macro file is empty or absent. We did not run post-export KLayout checks. This is an educational block, without foundry signoff.]])
  ])
]
// 53
#leaf(11,"Process rules",(("ecc-kit","ICS55 v2 / layer map"),("ecc-config","Routing and EMIR"),("ecos-ecc","ECC project")))[
  #section-name([THE MISSING FIRST LAYER],dark:false)
  #place-it(0,25,135,deck([Our router started on MET2. Open the GDS and the first layer of metal is everywhere. How did it get there?],f:lead))
  #pict("first-metal",0,43,66)
  #pict("stack",70,43,66)
  #place-it(0,97,66,tag([A   /   MET1 ALONE],f:teal))
  #place-it(70,97,66,tag([B   /   ADD MET2, MET3 + VIAS],f:teal))
  #place-it(0,104,135,micro([#plot-credit("first-metal")[Blit]   /   The same 10.9 × 8.3 μm window, starting at (30.4, 18.7) μm. Cyan, violet and orange distinguish the three metals. Pale squares mark interlayer contacts.],f:coal))
  #row-pair(120,[
    #sub([Already inside the cells],f:rust)
    A library cell arrives with its own geometry. Metal inside it joins devices and gives the outside world places to connect. The GDS includes those shapes along with the routes between cells.
  ],[
    #sub([A different question],f:rust)
    The routing report counts zero length on MET1 for ordinary nets. Our signal routing range was MET2 to MET5. Those limits describe the router’s choices, not every shape in the finished layout.
  ])
  #hair(0,159,136,edge)
  #place-it(0,164,136,[
    #tag([READ THE PROCESS KIT],f:rust)
    #v(1.7mm)
    A process design kit connects the names used by a router with the layer numbers in a file. In this kit, MET1 drawing shapes live on layer 81, datatype 1. Try isolating that pair in a layout viewer.
  ])
  #point(0,188,jump(item("studio"),block(width:136mm,fill:lead,inset:3mm)[
    #tag([NEXT   /   #page-ref("studio")]) #h(3mm)#display(11.5pt,item("studio").title,color:cream)
  ]))
]
