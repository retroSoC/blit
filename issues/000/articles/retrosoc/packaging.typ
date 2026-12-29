#import "style.typ": *
#let pack = "publications/datasheets/tiny/sections/packaging.typ"
#sheet-r(19,[03   /   Packaging],metal:true,fill:wheat,reading:(pack,[Package sources]))[
  #signpost([TINY   /   QFN64],color:brass)
  #chapter-mark(18)[#deck([From silicon to package],size:36pt)]
  #v(2mm)
  #align(center,pic("qfn-marking",w:122mm))
  #note[The marking study pairs the underside with the visible face. This is a reference illustration. Artwork, package dimensions and bonding still need supplier approval.]
  #v(3mm)
  #move(dx:-10mm,block(width:156mm)[
    #pair(pic("qfn-top",w:76mm),pic("qfn-bottom",w:76mm))
  ])
  #v(2mm)
  #pair([
    #signpost([Top view],color:brass)
    Find the dot before you count. The drawing projects the terminals through the body so you can follow the numbers while looking down at a mounted part. Pin 1 starts near the upper left.
  ],[
    #signpost([Bottom view],color:brass)
    Turn the package over. The same corner appears on the right. The broad metal area in the middle is the exposed pad, or EP. It sits outside the perimeter numbering.
  ])
  #v(3mm)
  #small[*A bench check*   /   Write the corner numbers on a slip of translucent paper and turn it over. This little exercise catches an easy library error. A bottom view needs a reflection to match the board viewed from above.]
]
#sheet-r(20,[Packaging   /   Pin assignment],beside:("qfn-pinout",),reading:("docs/ip/tiny-soc.md",[Signal definitions]))[
  #pic("qfn-pinout")
  #note[#fig("qfn-pinout")#h(1.3mm)*Frozen design target.* The electrical pad qualification and die-to-package bond map remain open. The outline in the legend is for reference.]
  #v(3.4mm)
  #deck([Find pin 35],size:28pt)
  #v(2mm)
  #v(3mm)
  #pair([
    #signpost([Read in from the edge])
    Locate 35 along the right side and read outwards. GPIO12 carries an audio clock or the camera’s least significant data bit. Those two names on one line explain the assembly choice on #local(16)[page #str(head.page+15)].
  ],[
    #signpost([Account for all 64])
    Count 48 signal positions and 16 supply and ground positions. Several rails return at more than one terminal. Keep their names intact in a schematic review. The unnumbered EP still needs an electrical decision.
  ])
  #v(3mm)
  #small[*Reset state*   /   The target starts GPIO pins as inputs with alternate selection and output drive off. Check any external bias required before the firmware takes control.]
]
#sheet-r(21,[Packaging   /   Mechanical drawing],metal:true,beside:("qfn-mechanical",),reading:(pack,[ADI UP64   /   Rev C]))[
  #deck([Designing the PCB footprint],size:29pt)
  #v(2mm)
  #pic("qfn-mechanical")
  #note[#fig("qfn-mechanical",color:brass)#h(1.3mm)Mechanical study based on #link("https://www.analog.com/media/en/package-pcb-resources/package/pkg_pdf/ltc-legacy-qfn/qfn_64_05-08-1705.pdf")[*ADI UP64 drawing 05-08-1705 Rev C*]. These dimensions illustrate the reading method. A released TINY outline is still required.]
  #v(3mm)
  #pair([
    #signpost([Follow a letter],color:brass)
    Pick a dimension on the bottom view. Find its symbol in the table. Read across the minimum, nominal and maximum columns before entering a value in a footprint editor. The apparent length of the arrow on screen has no engineering meaning.
  ],[
    #signpost([Find the seating plane],color:brass)
    The side view adds a height reference. Imagine the board surface under that line and look for the package body above it. A connector, shield or enclosure can clear the nominal part and still foul the tallest allowed one.
  ])
  #v(3mm)
  #small[*Review in pairs*   /   Ask a second person to identify pin 1 and the pad pitch directly from the supplier drawing before looking at the library symbol. Two copies of the same footprint can share the same mistake.]
]
#sheet-r(22,[Packaging   /   Board artwork],metal:true,captioned:true,fill:wheat,reading:(pack,[Assembly references]))[
  #deck[Four layers, one footprint]
  #v(3mm)
  #grid(columns:(85mm,1fr),gutter:4mm,pic("qfn-copper"),[
    #fig("qfn-copper",color:brass) #h(1mm)#label([Copper],color:brass,size:10pt)
      #v(2mm)
    Start with the component side of the board. Check the pitch along one edge and the span across two opposite rows. A misplaced origin can shift every land while leaving the pitch perfect.

    Match the center of the exposed pad to the same origin. Now compare the three drawings below with this one.
  ])
  #v(3mm)
  #move(dx:-10mm,block(width:156mm)[
    #grid(columns:(50mm,50mm,50mm),gutter:3mm,..("mask","paste","vias").map(k=>pic("qfn-"+k,w:50mm)))
  ])
  #v(2.5mm)
  #grid(columns:(1fr,1fr,1fr),gutter:3mm,
    [
      #fig("qfn-mask",color:brass) #h(1mm)#label([Mask],color:brass,size:10pt)
      #v(2mm)
      The illustrated opening expands by 0.05 mm per edge. Check the web between neighboring pads after allowing for registration error.
    ],[
      #fig("qfn-paste",color:brass) #h(1mm)#label([Paste],color:brass,size:10pt)
      #v(2mm)
      A 4 × 4 array of 1.4 mm windows covers 61.34% of the nominal center pad in this reference. Stencil thickness also affects volume.
    ],[
      #fig("qfn-vias",color:brass) #h(1mm)#label([Vias],color:brass,size:10pt)
      #v(2mm)
      The reference uses a 5 × 5 array on 1 mm pitch. Ask how the board shop will finish them and how the assembler will limit solder loss.
    ])
  #v(1fr)
  #rule(color:brass)
  #v(1.6mm)
  #small[*Reference only.* These example layers illustrate separate manufacturing decisions. Obtain the supplier land pattern and the fabricator’s tolerances before routing a board.]
]
#sheet-r(23,[Assembly   /   Handling],beside:("qfn-carrier-tape",),reading:(pack,[TI packing data]))[
  #pic("qfn-carrier-tape")
  #note[#fig("qfn-carrier-tape")#h(1.3mm)The sprocket holes define one edge. The arrow establishes the feed direction. Read the pocket orientation relative to both.]
  #v(3.4mm)
  #deck[Beyond the chip]
  #v(3mm)
  #intro[Before a robot can place a part on a board, someone has to tell the machine how that part will arrive.]
  #v(3mm)
  #v(4mm)
  #grid(columns:(67mm,1fr),gutter:4mm,pic("qfn-reel"),[
    #signpost([Trace the first pocket])
    Follow a pocket back from the feeder to the reel. Check that its depth clears the part, that its pitch matches the feeder setting and that the reel fits the machine. Then locate pin 1 again. A correct footprint cannot fix a rotated pick.
  ])
  #v(1fr)
  #small[*Reference only.* Tape, reel and carton examples use TI’s TUSB8041IRGCR packing data. The drawings make no claim about TINY shipments.]
]
#sheet-r(24,[Assembly   /   Process limits],metal:true,beside:("qfn-reflow",),reading:(pack,[ADI and TI references]))[
  #deck([The journey through the oven],size:29pt)
  #v(3mm)
  #grid(columns:(74mm,1fr),gutter:4mm,
    pic("qfn-reel-box"),[
      #signpost([Before loading],color:brass)
      A reel arrives in a carton. Match the label to the bill of materials and the feeder list. Then check the package handling instructions. Even the right device can have the wrong orientation for a saved placement program.
    ])
  #v(4mm)
  #pic("qfn-reflow")
  #note[#fig("qfn-reflow",color:brass)#h(1.3mm)The carton uses the same TI example as the opposite page. The separate Pb-free classification curve follows ADI Surface Mount Products, Rev J. Neither specifies a TINY production process.]
  #v(3mm)
  #pair([
    #signpost([Read from left to right],color:brass)
    Trace the initial rise, the soak, the time above liquidus and the final cooling slope. The region at the very top lasts only briefly. Peak temperature by itself leaves out how long the package stayed hot.
  ],[
    #signpost([Ask the assembler],color:brass)
    A component classification curve and an oven program serve different purposes. The production team needs the actual component limits, solder paste data and temperatures measured on the populated board before accepting a profile.
  ])
]
