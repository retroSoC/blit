#import "../layout.typ": *
#let a = item("hardware")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "../assets/hardware/guide.typ": board, pins
#import "/templates/journal.typ": journal
#let leaf=journal.with("hardware",a.section,[Component index    /    Inspection],fill:rgb("#f2f8f8"),tint:nblue)
#let station(n,label-title)={
  block(width:136mm,height:17mm)[
    #point(0,0,rect(width:13mm,height:12mm,fill:rgb("#dcff3f"),inset:0mm,align(center+horizon,display(20pt,n,color:nblue))))
    #point(17,2.5,display(23pt,upper(label-title),color:nblue))
  ]
}
#let crop(x,y,w,h,scale) = detail-window("ecos-board",(x,y),w*1mm,h*1mm,scale*1mm)
#let credit-line(words) = {
  v(1.5mm)
  small[#ecos("board",strong[© ECOS   /   Board photograph])   #words]
  v(4mm)
}
#import "/templates/pilot.typ": *
#let ocean=rgb("#102d43")
#let deep=rgb("#071926")
#let water=rgb("#bcdeea")
#let lime=rgb("#dcff3f")
#let field=rgb("#13506a")
#let letter(x,y,t)=point(x - 3.8,y - 3.8,circle(radius:3.8mm,inset:0pt,stroke:.7pt+deep,fill:lime,align(center+horizon,display(13pt,t,color:deep))))
#plate(ocean,[
  #bookmark(a)
  #mark(11,9,lime,[HARDWARE TOUR     /     ECOS])
  #mark(117,9,water,[COMPONENT SIDE])
  #banner(10.3,18,146,32pt,white,[MEET THE ECOS],face:"Bungee")
  #banner(10.3,30,146,32pt,white,[DEVELOPMENT BOARD],face:"Bungee")
  #slab(0,46,168,134,deep)
  #for x in range(6,165,step:4) {
    pen(x,46,x,if calc.rem(x - 6,20)==0 {49.2} else {47.4},water,t:.48pt)
    pen(x,180,x,if calc.rem(x - 6,20)==0 {176.8} else {178.6},water,t:.48pt)
  }
  #let board-y=54
  #point(16,board-y,picture("ecos-board",width:136mm))
  #let art=find-art("ecos-board")
  #let height=136*art.pixel_height/art.pixel_width
  #let locate(u,v,x,y,id)={
    let px=16+136*u
    let py=board-y+height*v
    pen(px,py,x,y,deep,t:2pt)
    pen(px,py,x,y,lime,t:.85pt)
    point(px - .8,py - .8,circle(radius:.8mm,fill:lime))
    letter(x,y,id)
  }
  #locate(.546,.716,95,146,"A")
  #locate(.151,.645,9,130,"B")
  #locate(.376,.03,67.1,49,"C")
  #words(11,183.5,146,7,8.8pt,water,[#ecos("board",text(fill:lime,weight:650)[© ECOS   /   Board photograph])    #h(1mm) Use the four mounting holes to orient the details opposite.])
  #ribbon(11,191.5,13pt,lime,[The first five minutes])
  #words(11,198,146,12,10.65pt,white,[Keep the board unpowered. Find the ECOS package, a switch and a connector. Copy the small codes next to them. This view of one side gives you search terms for the schematic.])
  #put(16,210,136,author-bio(a))
  #folio-line(true,[HARDWARE TOUR    /    INSPECTION],white,lime)
])
#pagebreak(weak:true)
#plate(rgb("#eff6f6"),[
  #mark(11,9,field,[HARDWARE TOUR   /   DETAIL INDEX])
  #banner(10.5,18,146,34pt,ocean,[READ THE DESIGNATORS],face:"Bungee")
  #words(11,34,146,13,11.6pt,field,[Find the same three labels in the full view. A printed name tells you where to start looking. You still need the documents for this exact assembly.],wt:550)
  #let views=(
    (.255,.578,142,"A","U43","Package",[Look just right of the large ECOS package. Copy every line on the part and flag uncertain characters. Keep the board legend below it separate. The large letters help you find this part again but do not give a full order code.]),
    (.086,.49,172,"B","SW3","Switch",[Find the push button beside the printed reset label. Record SW3 as the reference. Which net does the switch reach? Check the schematic before assuming that the text tells you what will reset.]),
    (.08,0,164,"C","H1","Header",[Find the row of contacts at the top. Now look below the package in A. Even when fine pins point towards a header, nearby parts need not connect. Traces can turn, change layers or pass under another part.])
  )
  #for (i,n) in views.enumerate() {
    let (u,v,scale,id,refname,part,body)=n
    let y=50+i*42.5
    point(11,y,crop(u,v,57,38,scale))
    letter(68,y+4,id)
    ribbon(76,y,17pt,ocean,refname)
    mark(95,y+1,field,upper(part))
    words(76,y+8,81,31,10.15pt,deep,body)
  }
  #words(11,178,146,6,8.8pt,field,[#ecos("board",strong[© ECOS   /   Board photograph])    #h(1mm) Details A–C from the same component-side photograph.])
  #slab(0,188,168,47,ocean)
  #mark(11,193,lime,[DOCUMENT CHECK   /   BEFORE POWER])
  #for (i,n) in (
    ("Parts list",[Search for U43 first. Check the fitted part number, value and assembly option. A replacement can leave the board artwork unchanged.]),
    ("Build records",[Match the board revision and component markings. Verify nets, pad mapping, routing, electrical ratings and firmware behaviour before use.])
  ).enumerate(){
    let x=11+i*76
    ribbon(x,201,12.8pt,white,n.first())
    words(x,208,69,25,10.25pt,white,n.last())
  }
  #folio-line(false,[HARDWARE TOUR    /    EVIDENCE],ocean,field)
])
#pagebreak(weak:true)
#leaf[
  #station("01",[Where power might enter])
  #crop(.48,.07,136,70,274)
  #credit-line[Connector, power legend and switch. The photograph shows the orientation of this board at one instant.]
  #pair([
    #subhead([Trace the label],color:green)
    Find the plus sign by the connector, then the words OFF and ON. A label gives a useful starting point for the power section of a circuit diagram. It leaves out the parts between the connector and the first supply rail.

    On the matching schematic, follow the input through any fuse, protection device, switch and regulator. Write down the name of the net on each side. If a second input joins the path, look for the rule that selects the source.
  ],[
    #subhead([Look for the return],color:green)
    A voltage is a difference between two points. A useful measurement plan names both points and states the expected operating condition. Find a documented ground reference. A mounting hole can be isolated.

    Do not infer a safe input voltage, current limit or connection order from this photograph. Obtain the approved setup procedure and supply limits before applying power.
  ])
  #v(5mm)

  #strip([An unpowered inspection],[Record what the image can establish.],fill:nblue)
  #v(3mm)
  #pair(key("A","Indicator",[A light-colored component appears beside LED15. Its label alone cannot tell you what makes it turn on.]),
        key("B","Source selection",[The nearby FLASH\_SEL legend belongs on a different line of the checklist. Verify that switch against the boot documentation.]))
]
#pagebreak(weak:true)
#leaf[
  #station("02",[There are several resets])
  #intro[On a complex board the word reset can describe several independent events. Locate the target of each one.]
  #v(4mm)
  #pair([
    #crop(.145,.49,66,51,261)
    #caption("A",color:green)[Chip\_Rst near SW3.]
  ],[
    #crop(.34,.008,66,51,272)
    #caption("B",color:green)[USB\_UART and SW22.]
  ])
  #credit-line[Two separate crops. The text on the silkscreen supplies the names.]
  #block(width:100%,fill:nblue,inset:3mm)[
    #display(15pt,[SW3],color:lime) #text(fill:white)[  ·   Chip reset?] #h(1fr)
    #display(15pt,[SW22],color:lime) #text(fill:white)[  ·   Interface reset?]
  ]
  #v(4mm)
  #pair([
    #subhead([One question per switch],color:green)
    Does pressing the button affect the main package, a helper controller or a serial interface? Start at the switch contacts and follow the signal through the schematic. Find the resistor that sets its idle state, if there is one.

    Look for a supervisor, transistor or gate before the destination. An active-low name at one end cannot establish the polarity after an inverter.
  ],[
    #subhead([The clock matters too],color:green)
    A synchronous reset needs an active clock edge. In an asynchronous design the release can still require synchronization. The distinction is easy to miss when a user presses a button for a long time.

    Compare the code in our #footlink("blink")[LED lab] with the board records when they become available. The lab states exactly when its reset is sampled. The photograph makes no such promise.
  ])
  #v(1fr)
  #press-line([A testable claim],[Write the endpoint, active level, minimum duration and expected recovery in your lab notebook. A missing field deserves a question before a test.],accent:green)
]
#pagebreak(weak:true)
#leaf[
  #station("03",[The four holes at H1])
  #crop(.02,.002,136,54,325)
  #credit-line[The legend MCU\_Debug sits beside the row. Four visible holes give us four positions to identify.]
  #table(columns:(1fr,1fr),inset:2mm,stroke:none,fill:(x,y)=>if y==0 {nblue} else if calc.odd(y){rgb("#e1f3e8")},
    label([Observation],color:white),label([Document to request],color:white),
    [H1 beside MCU\_Debug],[Connector definition and pin order],
    [TX0 and TP1 near the chip],[Test point table and net names],
    [USB_UART near the upper edge],[Bridge part number and wiring])
  #v(6mm)
  #pair([
    #subhead([Make a connector record],color:green)
    Draw the four positions with the printed legend above them. Keep a second drawing for the view from the mating cable. Mark which end faces the nearest mounting hole.

    Record which contact the manufacturer calls pin one. A square pad or a small dot can be a clue, but the board file and connector drawing settle the numbering. Confirm the mating connector pitch from its specification.
  ],[
    #subhead([A familiar trap],color:green)
    Debug connectors often carry signals, a reference and a return. Some adapters can also supply power. A compatible number of contacts does not make two headers interchangeable.

    Before connecting an adapter, check the target protocol, direction, levels, common ground and source of power. These fields cannot be filled reliably from the number of holes or the silk legend.
  ])
  #v(5mm)

  #v(1fr)
  #small[Record the board revision on the same page. These are document requests, not instructions to attach a cable.]
]
#pagebreak(weak:true)
#leaf[
  #station("04",[Trace one candidate signal])
  #crop(.20,.39,136,84,270)
  #credit-line[Follow the labels toward the test points above U43. A photograph can guide the search for a net name.]
  #grid(columns:(auto,1fr),gutter:3mm,align:horizon, label([Hypothesis],color:field),block(width:100%,fill:ocean,inset:2.7mm)[
    #text(font:mono,size:9pt,fill:lime)[Terminal   ←   USB bridge?   ←   Controller?   ←   Pin?]
  ])
  #v(3.5mm)
  #pair([
    #subhead([A paper trace],color:green)
    Suppose the job is to observe the first byte sent during boot. Begin at the terminal program and work backwards. Which USB device would it open? Which side of the bridge receives data? Which controller drives that line?

    Next find the package pin named in the schematic. Use the pin multiplexer table to ask whether that function is selected at reset. Then check the firmware to see when it enables the transmitter.
  ],[
    #subhead([Where the trail stops],color:green)
    This side of the ECOS board contains labels that suggest several possible paths. We cannot yet join them into a verified connection. In particular, a TX legend alone does not establish whose output you are looking at.

    A useful bring-up record would include the wiring diagram, firmware revision, serial settings and a timestamped capture from the documented interface. This exercise ends with a plan for that record.
  ])
  #v(1fr)
  #panel([Turn the question around],fill:rgb("#e1f3e8"))[
    On the next spread the original Pico gives us a photograph of both sides and a published board definition. See how much farther that combination takes you.
  ]
]
#pagebreak(weak:true)
#leaf[
  #station("05",[Compare a Raspberry Pi Pico])
  #pair(board,[
    #subhead([Find GP0],color:green)
    This is the original non-wireless RP2040 Pico. The reverse is on the left. With USB up, find GP0 near the top right of the reverse.

    Flip the board about its long axis. That label moves to the upper left of the component view. Check your H1 sketch for the same reversal.
  ],widths:(94.5mm,1fr))
  #caption("02",color:green)[Two sides of the same model. Photo and marked crops under #photo-credit("pico").]
  #v(3mm)
  #grid(columns:(1fr,1fr),gutter:gutter,row-gutter:2.8mm,
    key(1,"Micro USB",[A cable with data lines carries a program. A charge-only cable cannot.]),
    key(2,"BOOTSEL",[The button selects USB boot mode when held as the board starts.]),
    key(3,"Flash",[The small memory device stores the application without power.]),
    key(4,"RP2040",[Look for the Raspberry Pi mark on the processor package.]),
    key(5,"Crystal",[The metal package below the processor supplies a timing reference.]),
    key(6,"Test pads",[Round copper points are marked TP. Identify each one in the schematic.]))
  #links("pico","rp")
]
#pagebreak(weak:true)
#leaf[
  #station("06",[From a label to a definition])
  #pins
  #v(5mm)
  #intro[The name GP0 on a board and a default function in an SDK answer different questions.]
  #v(4mm)
  #pair([
    #subhead([Read the header],color:green)
    The Pico board definition names GP0 and GP1 as the default UART transmit and receive pins. It also names GP25 for the on-board LED. The number is a GPIO index, not a position counted down the connector.

    A program can select a different function. Before tracing an application, look at its initialization code and make sure the board variant in the build matches the board in the photograph.
  ],[
    #subhead([Try a small test],color:green)
    Using the official MicroPython guide, choose the firmware for the original Pico. Back up your work before installing firmware. A simple first exercise is to toggle the on-board LED with a delay. Change the delay by a factor of two and predict what you will see.

    Compare that delay with a counter that toggles after a known number of edges. Which part of the timing depends on software scheduling?
  ])
  #v(4mm)
  #panel([What we know],fill:rgb("#e1f3e8"))[
    The board documentation lets us identify the component and its default mapping. We did not program or measure either board for this article. A pin claim for the Pico cannot supply a missing ECOS pin assignment.
  ]
  #v(4mm)
  #press-line([Two meanings of time],[
    A firmware delay starts after the previous instruction finishes. A divider counts clock edges independently of the software running elsewhere. Write the event you would measure first, then choose the implementation.
  ],accent:green)
  #links("pins","mp","pico")
]
