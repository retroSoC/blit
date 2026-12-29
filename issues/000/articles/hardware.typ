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
// A compact crop keeps the same source window, with the observations outside the photograph.
#let inspect-photo(x,y,h,scale,w,title,keys) = {
  let k=w/136
  let high=h*k
  block(width:136mm,height:high*1mm,above:0pt,below:0pt,[
    #point(0,0,crop(x,y,w,high,scale*k))
    #let start=w+4
    #let span=136 - start
    #slab(start,0,span,high,ocean)
    #mark(start+3,3.1,lime,title,sz:8.4pt)
    #for (i,row) in keys.enumerate() {
      let top=10+i*((high - 10)/keys.len())
      pen(start+3,top - 1.6,133,top - 1.6,field)
      ribbon(start+3,top+1,10.7pt,white,row.first())
      words(start+3,top+5.7,span - 6,8,9.3pt,water,row.last(),lead:.4em)
    }
  ])
}
#let letter(x,y,t)=point(x - 3.8,y - 3.8,circle(radius:3.8mm,inset:0pt,stroke:.7pt+deep,fill:lime,align(center+horizon,display(13pt,t,color:deep))))
#plate(ocean,[
  #bookmark(a)
  #mark(11,9,lime,[HARDWARE TOUR     /     ECOS])
  #mark(117,9,water,[COMPONENT SIDE])
  #banner(10.3,18,146,32pt,white,[MEET THE ECOS],face:"Bungee")
  #banner(10.3,30,146,32pt,white,[DEVELOPMENT BOARD],face:"Bungee")
  #ribbon(11,45,13pt,lime,[The first five minutes])
  #words(11,51,146,12,10.7pt,white,[*Leave the board unpowered.* Find the package, switch and header. Copy the small codes beside them. These are your search terms for the schematic.],lead:.47em)
  #slab(0,64,168,124,deep)
  #let board-y=67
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
  #locate(.546,.716,92.8,159.7,"A")
  #locate(.151,.645,9,143,"B")
  #locate(.305,.019,57.5,64.7,"C")
  #for (i,key) in (("A","U43","Package"),("B","SW3","Switch"),("C","H1","Header")).enumerate(){
    let x=11+i*50
    ribbon(x,191.6,13pt,lime,[#key.first()   /   #key.at(1)])
    mark(x+21,192.2,white,upper(key.last()),sz:8.7pt)
  }
  #words(11,201,146,6,8.75pt,water,[#ecos("board",text(fill:lime,weight:650)[© ECOS   /   Board photograph])   #h(1.2mm) Use the four mounting holes to orient the details opposite.])
  #put(16,210,136,author-bio(a))
  #folio-line(true,[HARDWARE TOUR    /    INSPECTION],white,lime)
])
#pagebreak(weak:true)
#plate(rgb("#eff6f6"),[
  #mark(11,9,field,[HARDWARE TOUR   /   DETAIL INDEX])
  #banner(10.5,18,146,34pt,ocean,[READ THE DESIGNATORS],face:"Bungee")
  #words(11,32,146,12,11.45pt,field,[Begin with the letters on the board. They tell you what to look up. To learn what connects, you need the records for this assembly.],wt:550)
  #let views=(
    (.255,.578,142,"A","U43","Package",[Copy the markings on the ECOS package. Flag unclear characters. U43 identifies its location, but the board legend alone cannot give you a part number.],[What is the full order code?]),
    (.086,.49,172,"B","SW3","Switch",[Find the push button beside the reset label. Look up SW3 in the schematic before deciding which circuit the button resets.],[Which net reaches the switch?]),
    (.08,0,164,"C","H1","Header",[Find the four contacts at H1 along the top edge. Even if pins on the package point toward a header, traces can turn, change layers or pass under a part.],[Where does each contact lead?])
  )
  #for (i,n) in views.enumerate() {
    let (u,v,scale,id,refname,part,body,query)=n
    let y=47+i*43.2
    point(11,if i==2 {y - 2} else {y},crop(u,v,57,38,scale))
    letter(68,y+5,id)
    pen(76,y,157,y,field,t:.7pt)
    ribbon(76,y+3,16.8pt,ocean,refname)
    put(111,y+4,46,align(right,slug(upper(part),field,sz:9pt)))
    words(76,y+11.7,81,20,10pt,deep,body,lead:.5em)
    words(76,y+33.2,81,5,10.2pt,field,query,wt:700)
  }
  #words(11,177,146,6,8.7pt,field,[#ecos("board",strong[© ECOS   /   Board photograph])    #h(1mm) Details A–C from the same component-side photograph.])
  #slab(0,187,168,47,ocean)
  #mark(11,192,lime,[DOCUMENT CHECK   /   BEFORE POWER])
  #pen(83,200,83,229,field,t:1pt)
  #for (i,n) in (
    ("Parts list",[Search for U43. Check the fitted part number, value and assembly option. A replacement may leave the board artwork unchanged.]),
    ("Build records",[Match the revision and markings. Verify nets, pad mapping, routing, electrical ratings and firmware behaviour before use.])
  ).enumerate(){
    let x=11+i*77
    ribbon(x,201,13.3pt,white,n.first())
    words(x,208,69,24,10.25pt,white,n.last(),lead:.51em)
  }
  #folio-line(false,[HARDWARE TOUR    /    EVIDENCE],ocean,field)
])
#pagebreak(weak:true)
#leaf[
  #station("01",[Where power might enter])
  #inspect-photo(.48,.07,70,274,85,[FIND ON THE BOARD],(
    ("SW9",[OFF and ON]),
    ("LED15",[Indicator marking]),
    ([FLASH\_SEL],[Selection legend])))
  #v(2mm)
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
  #v(6mm)
  #block(fill:white,width:frame,inset:3.5mm)[
    #label([On the schematic   /   Check each stage],color:ocean,size:10.8pt)
    #v(3mm)
    #grid(columns:(1fr,1fr,1fr),gutter:4mm,..(("Source","Which input?"),("Protection","Which limits?"),("Return","Which ground?")).map(t=>[
      #rule(color:field)
      #v(1.5mm)
      #display(12pt,t.first(),color:field)
      #v(1.6mm)
      #t.last()
    ]))
  ]
  #v(1fr)
  #strip([An unpowered inspection],[Record what the image can establish.],fill:nblue)
  #v(3mm)
  #pair(key("1","Indicator",[A light-colored component appears beside LED15. Its label alone cannot tell you what makes it turn on.]),
        key("2","Source selection",[The nearby FLASH\_SEL legend belongs on a different line of the checklist. Verify that switch against the boot documentation.]))
]
#pagebreak(weak:true)
#leaf[
  #station("02",[There are several resets])
  #intro[On a complex board the word reset can describe several independent events. Locate the target of each one.]
  #v(4mm)
  #pair([
    #align(center,crop(.145,.49,42,51*42/66,261*42/66))
    #align(center,caption("SW3",color:green)[Chip\_Rst at the push button.])
  ],[
    #align(center,crop(.34,.008,42,51*42/66,272*42/66))
    #align(center,caption("SW22",color:green)[USB\_UART at the top edge.])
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
  #label([A testable claim   /   Fill from the design record],color:field,size:11pt)
  #v(2mm)
  #table(columns:(46mm,45mm,45mm),stroke:none,inset:2.3mm,fill:(x,y)=>if y==0{nblue}else if calc.odd(y){white},
    label([Check],color:white),label([SW3],color:lime),label([SW22],color:lime),
    ..("Endpoint","Active level","Minimum duration","Expected recovery").map(t=>(t,block(height:4mm,width:36mm,stroke:(bottom:.4pt+field)),block(height:4mm,width:36mm,stroke:(bottom:.4pt+field)))).flatten())
  #v(2mm)
  #small[Leave an entry blank until the board record supports it. Each blank is a question to resolve before a test.]
]
#pagebreak(weak:true)
#leaf[
  #station("03",[The four holes at H1])
  #inspect-photo(.02,.002,54,325,72,[READ THE LEGEND],(("H1   /   MCU_Debug",[Which end is next to the hole?]),))
  #v(1.8mm)
  #credit-line[The legend MCU\_Debug sits beside the row. Four visible holes give us four positions to identify.]
  #table(columns:(1fr,1fr),inset:2mm,stroke:none,fill:(x,y)=>if y==0 {nblue} else if calc.odd(y){rgb("#e1f3e8")},
    label([Observation],color:white),label([Document to request],color:white),
    [H1 beside MCU\_Debug],[Connector definition and pin order],
    [TX0 and TP1 near the chip],[Test point table and net names],
    [USB_UART near the upper edge],[Bridge part number and wiring])
  #v(5mm)
  #block(width:frame,height:27mm,fill:white)[
    #for (i,t) in ("BOARD VIEW","REVERSED VIEW").enumerate(){
      let x=i*68+3
      ribbon(x,2,10pt,ocean,t)
      for j in range(4) {
        let p=x+7+14*j
        point(p,11,if j==(if i==0{0}else{3}) {rect(width:6mm,height:6mm,fill:lime,stroke:.9pt+field)}else{circle(radius:3mm,stroke:.9pt+field)})
      }
      pen(x+3,8,x+59,8,field)
      pen(x+3,20,x+59,20,field)
    }
    #words(3,22.3,130,5,8.45pt,field,[Orientation exercise only. The square marks a shape. Verify pin numbering in the connector drawing.])
  ]
  #v(5mm)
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
  #inspect-photo(.20,.39,84,270,86,[SEARCH TERMS],(
    ("U43",[Package location]),
    ("TP1 / TP2",[Test point labels]),
    ([Chip\_Rst],[Reset marking])))
  #v(2mm)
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
  #grid(columns:(1fr,1fr),gutter:4mm,
    panel([Trace on paper],fill:white,accent:field)[Match the package pin to a named net on the correct board revision.],
    panel([Trace in time],fill:white,accent:field)[Match the firmware revision to a timestamped capture.])
  #v(3mm)
  #panel([Turn the question around],fill:rgb("#e1f3e8"))[
    On the next spread the original Pico gives us a photograph of both sides and a published board definition. See how much farther that combination takes you.
  ]
]
#pagebreak(weak:true)
#leaf[
  #station("05",[Compare a Raspberry Pi Pico])
  #pair(board,[
    #subhead([Find GP0],color:green)
    #block(width:100%,fill:nblue,inset:2.4mm)[#label([USB up],color:lime) #h(1fr)#label([RP2040],color:white)]
    #v(2mm)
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
  #intro[The name GP0 on a board and a default function in an SDK answer different questions.]
  #v(5mm)
  #pins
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
