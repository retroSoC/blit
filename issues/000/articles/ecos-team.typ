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
#let metric(value, unit, name) = [
  #display(25pt,value,color:ember)#h(1.2mm)#tag(unit,size:12pt,color:paper)
  #v(1.5mm)
  #tag(name,color:mist)
]
#let plate(index, id, heading, caption, body) = {
  rule(color:wire,weight:.6pt)
  v(3mm)
  grid(columns:(39mm,1fr), gutter:5mm, [
    #link(find-art(id).source_url)[
      #picture(id,width:39mm)
      #v(1mm)
      #text(size:8.3pt,fill:mist)[#caption]
    ]
  ], [
    #tag(index,size:13pt)#h(2mm)#display(16pt,upper(heading),color:paper)
    #v(2.5mm)
    #body
  ])
}
#leaf[
  #bookmark(a)
  #set text(fill:cloud)
  #grid(columns:(1fr,auto),align:bottom,
    big("Anton",64pt,[ECOS #text(fill:ember)[TEAM]],color:paper),
    align(right)[
      #tag([BY #upper(by)])
      #v(1.6mm)
      #tag([BLIT FOUNDERS],color:mist)
    ])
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
  #text(size:8.3pt,fill:mist)[Layout #credit-line("team-shuttle")#h(1fr)#source("ecos-talk")[Shuttle data   /   Biwei Xie   /   11 Nov 2026   /   slide 18]]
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
    For ECOS2507, we used ECOS Studio to turn a #visit("ecos-retro")[retroSoC] design into silicon. Our chip had about 73,000 cell instances, 128 KB of memory and no on-chip PLL.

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
  #text(size:8.3pt,fill:mist)[Gallery #credit-line("team-compiler")#h(1fr)#source("ecos-talk")[ECOS2512   /   Biwei Xie   /   slides 21–22]]
  #v(2.5mm)
  #rule(color:wire)
  #v(2.3mm)
  #label([Start here],color:ember,size:11pt)#h(1fr)#visit("ecos-osoc")[OSOC course]#h(4mm)#visit("ecos-ecc")[ECC]#h(4mm)#visit("ecos-retro")[retroSoC]#h(4mm)#visit("ecos-home")[ECOS Open Silicon]
]
