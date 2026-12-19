#import "../layout.typ": *

#let a = item("ecos-team")
#let by = issue.authors.find(person => person.id == a.author).credit
#let graphite = rgb("#10151B")
#let paper = rgb("#FAF9F4")
#let cloud = rgb("#E5E9ED")
#let mist = rgb("#A4B1BC")
#let ember = rgb("#FF7738")
#let ice = rgb("#40D9ED")
#let wire = rgb("#526070")
#let leaf = page-body.with(a.section, [ECOS Open Silicon], fill:graphite, dark:true, tint:ember)
#let tag(body, color:ice, size:8.6pt) = text(font:mono, size:size, fill:color,
  top-edge:"cap-height", bottom-edge:"baseline", body)
#let visit(id, body) = source(id, text(fill:ice,weight:700,body))
#let credit-line(id) = link(find-art(id).source_url, text(size:8.3pt,fill:mist)[© #find-art(id).credit_text])
#let wall = a.collections.map(c => c.plates.enumerate().map(((index, plate)) => (
  id: plate, code: c.prefix + page-number(index+1), offset: c.offset,
))).flatten()
#let index-for(id) = wall.find(f => f.id == id)
#let target(offset, body) = link((page:page-of(a,offset:offset),x:0pt,y:0pt),body)
#let locator(id) = {
  let f = index-for(id)
  target(f.offset, tag(f.code,size:8.5pt))
}
#let by-team = credit-line("team-mark")
// The original mark is self-contained. A browser isolates its bottom circle
// from the page. A PDF Overlay blend would instead darken it on graphite.
// Keep the pinned file and every paint and path. Composite normally here.
#let brand-mark = {
  let f = find-art("team-mark")
  let raw = read("/" + f.path)
  let css = "mix-blend-mode:overlay;"
  assert(raw.matches(css).len() == 1 and raw.contains("fill:#ff710d"))
  image(bytes(raw.replace(css,"")),width:19mm,alt:f.title)
}
#let wall-head = context {
  let cap = measure(big("Anton",64pt,[ECOS TEAM])).height
  block(width:frame,height:cap,align(horizon,
    grid(columns:(19mm,1fr,auto),gutter:3.25mm,align:horizon,
      source("ecos-official",brand-mark),
      big("Anton",56pt,[ECOS #text(fill:ember)[TEAM]],color:paper),
      align(right)[
        #tag([BY #upper(by)])
        #v(1.6mm)
        #tag([BLIT FOUNDERS],color:mist)
      ])))
}

#let metric(value, unit, name) = [
  #display(25pt,value,color:ember)#h(1.2mm)#tag(unit,size:12pt,color:paper)
  #v(1.5mm)
  #tag(name,color:mist)
]
#let plate(index, id, heading, caption, body) = {
  rule(color:wire,weight:.6pt)
  v(3mm)
  grid(columns:(39mm,1fr), gutter:5mm, [
    #link(find-art(id).source_url,picture(id,width:39mm))
    #v(1mm)
    #locator(id)#h(1.5mm)#link(find-art(id).source_url,text(size:8.3pt,fill:mist,caption))
  ], [
    #tag(index,size:13pt)#h(2mm)#display(16pt,upper(heading),color:paper)
    #v(2.5mm)
    #body
  ])
}
#leaf[
  #bookmark(a)
  #set text(fill:cloud)
  #wall-head
  #v(2.8mm)
  #text(size:14pt,weight:700,fill:paper)[The people behind Blit and the chips we build.]
  #v(3mm)
  #let w = 116mm
  #let shuttle = find-art("team-shuttle")
  #let height = w * shuttle.pixel_height / shuttle.pixel_width
  #block(width:frame,height:height)[
    #point(10,0,picture("team-shuttle",width:w))
    #place(left+bottom,dx:1mm,rotate(-90deg,reflow:true,
      tag([ECOS2507    /    TEST SHUTTLE],size:9pt)))
    #place(right+top,dx:-1mm,rotate(90deg,reflow:true,
      tag([retroSoC    /    RV32IMAC],color:mist,size:9pt)))
  ]
  #v(1.5mm)
  #text(size:8.3pt,fill:mist)[Layout #credit-line("team-shuttle")#h(2.5mm)#locator("team-shuttle")]
  #v(2.4mm)
  #rule(color:wire)
  #v(2.2mm)
  #grid(columns:(1fr,1fr,auto),metric("55",[nm],[PROCESS]),metric("4",[mm²],[DIE AREA]),metric("100",[MHz],[CLOCK]))
  #v(2.5mm)
  #rule(color:wire)
  #v(2.4mm)
  #pair([
    *We are the ECOS Team.* We founded Blit to bring the work of designing and building chips closer to the people who want to try it themselves.

    We build RISC-V cores and tools that turn logic into a layout. After fabrication, we test the packaged chip on a board.
  ],[
    For #visit("ecos-talk")[ECOS2507], we used ECOS Studio to turn a #visit("ecos-retro")[retroSoC] design into silicon. Our chip had about 73,000 cell instances, 128 KB of memory and no on-chip PLL.

    We used the STARRY SKY board. If its serial port stayed silent, how would you check that the processor had a clock?
  ])
]
#pagebreak(weak:true)
#leaf[
  #set text(fill:cloud)
  #big("Anton",40pt,[HOW WE #text(fill:ember)[BUILD CHIPS]],color:paper)
  #v(3.5mm)
  #plate("01","team-student",[One Student One Chip],[Student design])[
    What should your CPU do after reset? That question gives you a place to start. In #visit("ecos-osoc")[One Student One Chip], students learn digital logic by building a processor and testing it with programs.

    We suggest a first experiment. Pick a short program from the free course. Predict which register will change. Run it in simulation and look for the first cycle that disagrees with your prediction. Save that trace and bring it to a classmate.
  ]
  #v(1fr)
  #plate("02","team-collaboration",[Building together],[External collaboration])[
    When several groups share a die, we agree on what crosses each boundary. Where does the clock enter? Which signals reach the package? On a multi-project chip, separate designs can share a pad ring and a common top level.

    A team can hand us a placed and routed block. We integrate the blocks and check the connections again at the chip level. A reset that works in isolation still has to reach the right pins.
  ]
  #v(1fr)
  #plate("03","team-compiler",[Open tools, real silicon],[ECC tape-out])[
    We use #visit("ecos-ieda")[iEDA] to develop the individual tools that work on a layout. Our ECOS Chip Compiler, #visit("ecos-ecc")[ECC], brings tools together in a flow from register-transfer level code to a GDS layout.

    The tools need a description of the process. The #visit("ecos-pdk")[ICsprout55] design kit supplies cell sizes and timing data. In ECOS Studio we can run the flow and inspect the result. Move two cells apart and the extra wire can change a signal’s delay.
  ]
  #v(1fr)
  #rule(color:ember,weight:1.2pt)
  #v(2.6mm)
  #grid(columns:(48mm,1fr),gutter:4mm,align:horizon,[
    #big("Anton",32pt,[44],color:ember) #display(16pt,[DESIGNS],color:paper)
    #v(1.8mm)
    #tag([ONE COMMUNITY SHUTTLE])
  ],[
    Our #visit("ecos-talk")[ECOS2512] shuttle brought 44 designs together on about 32 mm² of silicon. We counted student processors, accelerators and even test structures for individual circuits.
  ])
  #v(2.5mm)
  #text(size:8.3pt,fill:mist)[Gallery #credit-line("team-compiler")#h(1fr)#source("ecos-talk")[ECOS2512  /  Biwei Xie  /  slides 21–22]#h(1fr)#target(a.chapters.last().offset,text(weight:700,fill:ice,size:9.5pt)[Explore the chip wall →])]
  #v(2.5mm)
  #rule(color:wire)
  #v(2.3mm)
  #label([Start here],color:ember,size:11pt)#h(1fr)#visit("ecos-osoc")[OSOC course]#h(4mm)#visit("ecos-ecc")[ECC]#h(4mm)#visit("ecos-retro")[retroSoC]#h(4mm)#visit("ecos-home")[ECOS Open Silicon]
]


// A figure's collection owns its locator. Each shelf fits complete pictures at their native ratio.
#let figure(code) = wall.find(it => it.code == code)
#let ratio(code) = {
  let art = find-art(figure(code).id)
  art.pixel_width / art.pixel_height
}
#let gap = 2
#let band = 5.2
#let section-line(n, y) = {
  let c = a.collections.at(n - 1)
  point(0,y,rule(color:wire,weight:.5pt))
  point(0,y+1.75,block(width:frame)[
    #tag(page-number(n),size:10pt,color:ember)#h(2mm)#label(c.title,color:paper,size:11pt)
    #h(1fr)#tag([#page-number(c.plates.len()) LAYOUTS],size:8.5pt,color:mist)
  ])
}
#let tile(code,x,y,w, detail:none) = {
  let f = figure(code)
  let size = w/ratio(code)
  let item = find-art(f.id)
  assert(x>=0 and x+w<=136.01 and y+size+3.5<=216.1,message:"Out of measure: "+code)
  point(x,y,link(item.source_url,picture(f.id,width:w*1mm)))
  point(x,y+size+1,block(width:w*1mm)[
    #tag(code,size:8.5pt,color:if detail!=none {ember} else {ice})
    #if detail!=none {h(1fr); detail} else {
      h(1.6mm)
      box(width:1fr, move(dy:-1mm, line(length:100%,stroke:.36pt+wire)))
    }
  ])
}
#let shelf(codes,y) = {
  let h = (136 - gap*(codes.len()-1))/codes.map(ratio).sum()
  let x = 0
  for code in codes {
    let w = h*ratio(code)
    tile(code,x,y,w)
    x += w+gap
  }
}
#pagebreak(weak:true)
#leaf[
  #set text(fill:cloud)
  #bookmark((section:a.section,title:a.chapters.last().title.split(" / ").last()))
  #block(width:frame,height:215.9mm)[
    #point(0,0,big("Anton",38pt,[THE CHIP #text(fill:ember)[WALL]],color:paper))
    #point(97,0.8,block(width:39mm,align(right)[
      #tag([#wall.len() LAYOUTS],size:11pt)
      #v(1.3mm)
      #tag([#page-number(a.collections.len()) COLLECTIONS],color:mist,size:9pt)
    ]))
    #section-line(1,13.15)
    #shelf(("S02","S03","S04","S09"),19.8)
    #shelf(("S05","S06"),57.5)
    #let w = (134 - band*ratio("S01")) / (1+ratio("S01")*(1/ratio("S07")+1/ratio("S08")))
    #tile("S01",0,103,134 - w)
    #tile("S07",136 - w,103,w)
    #tile("S08",136 - w,103+w/ratio("S07")+band,w)
    #point(0,200.35,block(width:frame)[
      #set par(leading:4.6pt)
      #text(size:9.5pt)[We ask students to trace a short program by hand, then check it against their own processor in simulation. Once the logic works, we place the cells and route the wires. Compare *S07* and *S08*. Look for a shape they share. Can you spot it in a different position?]
    ])
    #point(0,213.5,block(width:frame)[
      #by-team #h(1fr)#source("ecos-osoc",tag([ONE STUDENT ONE CHIP   /   COURSE]))
    ])
  ]
]
#pagebreak(weak:true)
#leaf[
  #set text(fill:cloud)
  #block(width:frame,height:215.9mm)[
    #point(0,0,big("Anton",38pt,[FROM DESIGN TO #text(fill:ember)[SILICON]],color:paper))
    #section-line(2,13.15)
    #let stack = (1/ratio("C01")+1/ratio("C02"))
    #let w = (132 - 2*band)/(1+2*stack)
    #let sq = (132 - w)/2
    #tile("C01",0,19.8,w)
    #tile("C02",0,19.8+w/ratio("C01")+band,w)
    #tile("C03",w+gap,19.8,sq)
    #tile("C04",136 - sq,19.8,sq)
    #section-line(3,72.75)
    #shelf(("E01","E02","E03"),79.4)
    #shelf(("E04","E05","E06"),122.7)
    #tile("E07",0,171.9,40,detail:target(0,tag([ECOS2507],size:8.3pt,color:paper)))
    #tile("E08",42,171.9,40*ratio("E08"))
    #point(86,172,block(width:50mm)[
      #display(17pt,[110 / 55 / 28],color:ember)#h(1.2mm)#tag([nm],size:11pt,color:paper)
      #v(2.2mm)
      #set par(leading:5pt)
      Our ECC tape-outs span these three process nodes. Color alone can’t tell you which one we used for #target(0,strong[E07]). Follow the #source("ecos-talk",strong[ECOS2507 report]) on page #page-number(a.page).
    ])
    #point(86,213.5,block(width:50mm)[#by-team])
  ]
]
