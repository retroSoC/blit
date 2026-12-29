#import "style.typ": *
#sheet-r(1,[01   /   The family],dark:true,reading:("docs/soc-family-positioning.md",[Family positioning]))[
  #map-return(orchid)
  #signpost([Six designs   /   two build profiles], color:orchid)
  #v(4mm)
  #chapter-mark(0)[#deck([The retroSoC \ R1 Family],size:56pt,color:white)]
  #v(4mm)
  #display(16.7pt,[From Embedded Control to Professional Computing],color:orchid)
  #v(11mm)
  #grid(columns:(1fr,1fr),gutter:4mm,portrait(0,66mm),portrait(1,66mm))
  #note[Two design portraits from the R1 chart. Both products are in development.]
  #v(10mm)
  #text(size:9pt,fill:orchid,weight:700)[#tag(7)[TINY]  #h(3mm) #tag(19)[QFN64] #h(3mm) #tag(25)[MINI] #h(3mm) #tag(33)[FUTURE DESIGNS] #h(3mm) #tag(35)[BUILD]]
  #v(3.4mm)
  #set text(size:10pt)
  #pair([
    #signpost([One wrist, two jobs],color:orchid)
    A watch wakes its display as the camera starts sending pixels. Can a button still interrupt the transfer?
  ],[
    #signpost([Follow a frame],color:orchid)
    Start with TINY and trace one frame from its pins to memory. Then ask what changes when MINI adds a second processor.
  ])
]
#sheet-r(2,[Field guide   /   Six members],reading:("publications/datasheets/tiny/r1-roadmap.json",[R1 product data]))[
  #block(width:158mm,inset:0mm)[#move(dx:-11mm,pic("tiny-r1-product-line",w:158mm))]
  #v(3.4mm)
  #deck[Meet the family]
  #v(3mm)
  #intro[Look for the small words below each design. They tell you what you can try today and what you can still help shape.]
  #v(3mm)
  #v(2mm)
  #pair([
    #signpost([Embedded & Edge])
    The retroSoC project publishes RISC-V system designs, firmware, tests and manuals. That combination lets you trace a peripheral from a register name in a program to a signal in the hardware description. TINY and MINI have executable profiles. STD sets a direction for machines with a graphical interface.
  ],[
    #signpost([Professional Compute],color:brass)
    Gold marks three concept designs. PRO balances general computation and graphics. MAX asks what happens when parallel work dominates. ULTRA adds a harder question about memory. A drawing of a processor can start a design conversation long before anyone can run its software.
  ])
  #v(4mm)
  #text(size:9.5pt)[*Trace the handoff.* On TINY one processor runs the firmware. Who moves the pixels and where do they wait? On MINI a second processor can boot Linux. Which side starts it?]
]
#sheet-r(3,[Development history],beside:("r1-roadmap",),reading:("publications/datasheets/tiny/r1-roadmap.json",[Roadmap   /   26 Nov 2026]))[
  #deck[The road to R1]
  #v(3mm)
  #pic("r1-roadmap")
  #note[#fig("r1-roadmap")#h(1.3mm)The full planning horizon runs from Q3 2025 to Q4 2028. Read the solid trails as recorded work, the diamonds as individual events and the dashed spans as proposed windows.]
  #v(4mm)
  #pair([
    The first line to read is the second one. MINI appears early because the project started with a split between management and application work.
  ],[
    Follow TINY back to its first milestone and the direction reverses. Building a smaller controller meant deciding which jobs could share a single core.
  ])
  #v(3mm)
  #small[*A date to keep*   /   The chart was frozen on 26 November 2026. An open end marks ongoing development as of that date. It carries no promise about when the design will be available.]
]
#sheet-r(4,[Development history],fill:wheat,metal:true,beside:("r1-roadmap",),reading:("docs/soc-family-positioning.md",[Design intent]))[
  #detail("r1-roadmap",4,3.5,120,68.5,136mm)
  #note[#fig("r1-roadmap",color:brass)#h(1.3mm)Detail of the first two lanes, ending in the 2027 portion of the grid. The callouts point back to events in 2026. The complete time axis and legend are opposite.]
  #v(3.4mm)
  #deck[Read the dates twice]
  #v(4mm)
  #v(5mm)
  #pair([
    #lift([The record],[
      The MINI Gen2 lane starts in the third quarter of 2025. Its source is an earlier family plan. The other two marks take you to individual changes in the repository.

      On 25 September 2026, #link(repo+"/commit/9c706ba0ff1da1028c299cfff573010a86dfd7ce")[*TINY gained its own RTL baseline*] and build profile. On 10 October, #link(repo+"/commit/8d735aafbd1010fe0824522476bbe2a4254262a6")[*MINI integrated OpenC906*]. These commits give a reader something concrete to inspect. They establish neither a board delivery date nor production qualification.
    ])
  ],[
    #lift([The forecast],color:brass,[
      STD occupies the first three quarters of 2027. The PRO window begins during the last of those quarters and reaches into the second quarter of 2028. MAX overlaps it from late 2027 through Q3 2028. ULTRA spans 2028.

      The overlaps matter. A team could be exploring a workstation memory system while the graphics interface for a smaller machine is still unsettled. You cannot infer a shipping sequence from the right edges of these bars.
    ])
  ])
  #v(4mm)
  #small[*Reading key*   /   Implemented means a source implements the function. Verified ties a test to a specific revision and profile. Reference Only illustrates an approach. Roadmap records intent. Concept explores a possibility. TBD leaves a decision open.]
  #v(1fr)
  #rule(color:brass)
  #v(2mm)
  #intro(size:12pt)[A useful milestone has a verb. Did someone propose an interface, merge its RTL, run a test or qualify a part? Each needs different evidence.]
]
