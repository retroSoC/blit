#import "../layout.typ": *
#let a = item("hardware")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "../assets/hardware/guide.typ": board, pins
#let leaf = department.with(issue.id,a)
#let crop(x,y,w,h,scale) = detail-window("ecos-board",(x,y),w*1mm,h*1mm,scale*1mm)
#let credit-line(words) = {
  v(1.5mm)
  small[#ecos("board",strong[© ECOS   /   Board photograph])   #words]
  v(4mm)
}
#page-body(a.section,[ECOS   /   Photo inspection],fill:nblue,dark:true,tint:acid)[
  #bookmark(a)
  #set text(fill:white)
  #big("Bungee",32pt,[MEET THE ECOS],color:acid)
  #v(2mm)
  #big("Bungee",33pt,[DEVELOPMENT BOARD],color:white)
  #v(4mm)
  #intro[Begin with the writing on the board. What does the designer tell you before you even open a manual?]
  #v(5mm)
  #picture("ecos-board",width:136mm)
  #credit-line[Component side as supplied. Use the four mounting holes to orient the details that follow.]
  #pair([
    #label([The first five minutes],color:acid)
    #v(2mm)
    Keep the board unpowered. Find the ECOS marking, a row of switches and a connector you recognize. Write down the small identifiers beside them. Those are useful search terms when you get a schematic.
  ],[
    #label([Scope],color:acid)
    #v(2mm)
    We have one face of this board. The photographs support an inspection exercise. They leave its exact revision, routing, electrical ratings and firmware behavior to be verified.
  ])
]
#pagebreak(weak:true)
#leaf[
  #heading([Read the designators])
  #intro[Find a large package near the lower edge. Now find its smaller name.]
  #v(3mm)
  #crop(.21,.554,136,76,270)
  #credit-line[In this crop, look for U43 just to the right of the ECOS package. A separate board marking sits below it.]
  #pair([
    #key("1","The printed name",[
      The large letters let you find the device again in another photograph. They do not give a complete ordering code. Record every line of the marking exactly, including characters you cannot confidently read.
    ])
    #v(4mm)
    #key("2","The reference",[
      A schematic search usually starts with the designator. Try U43 before searching for a generic term such as processor. In a parts list, check its populated value and assembly option.
    ])
  ],[
    #key("3","The edge",[
      Follow the fine pins down to the row of header contacts in the picture. Their proximity is an invitation to investigate. Traces can turn, cross layers or pass under parts.
    ])
    #v(4mm)
    #key("4","The revision",[
      Save the board legend and the component marking separately. A replacement part can change without changing the board artwork. Confirm both against the build records.
    ])
  ])
  #v(1fr)
  #panel([Keep an evidence column],fill:rgb("#e1f3e8"))[
    *Visible*   /   A printed identifier and location.   *To establish*   /   The part number, net names and pad mapping on that exact board.
  ]
]
#pagebreak(weak:true)
#leaf[
  #heading([Where power might enter])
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
  #heading([There are several resets])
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
  #heading([The four holes at H1])
  #crop(.02,.002,136,54,325)
  #credit-line[The legend MCU\_Debug sits beside the row. Four visible holes give us four positions to identify.]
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
  #table(columns:(1fr,1fr),inset:2mm,stroke:none,fill:(x,y)=>if y==0 {nblue} else if calc.odd(y){rgb("#e1f3e8")},
    label([Observation],color:white),label([Document to request],color:white),
    [H1 beside MCU\_Debug],[Connector definition and pin order],
    [TX0 and TP1 near the chip],[Test point table and net names],
    [USB_UART near the upper edge],[Bridge part number and wiring])
  #v(1fr)
  #small[Record the board revision on the same page. These are document requests, not instructions to attach a cable.]
]
#pagebreak(weak:true)
#leaf[
  #heading([Trace one candidate signal])
  #crop(.20,.39,136,84,270)
  #credit-line[Follow the labels toward the test points above U43. A photograph can guide the search for a net name.]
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
  #heading([Compare a Raspberry Pi Pico])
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
  #heading([From a label to a definition])
  #intro[The name GP0 on a board and a default function in an SDK answer different questions.]
  #v(4mm)
  #v(2mm)
  #pins
  #v(5mm)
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
