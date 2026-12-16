#import "../layout.typ": *
#let a = item("hardware")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/hardware/guide.typ": board, architecture, pins
#leaf[
  #opener(a)
  #intro[There is a small computer on this green strip. Follow one program from a USB cable to a pin and find out which part remembers it after power goes away.]
  #v(3mm)
  #pair([
    #block(width:61mm,height:141mm,clip:true)[
      #place(top+left,dx:-63mm,picture("pico",width:124mm,height:141.71mm))
    ]
    #caption("01",color:green)[Component side. Cropped from #photo-credit("pico").]
  ],[
    #subhead([Start with the name],color:green)
    Raspberry Pi makes computers that boot Linux, but the original Pico is a microcontroller board. Here the main event is a program that can begin running when you plug it in. There is no desktop to wait for.

    Look closely at the board in the photograph. The prominent dark square carries the processor cores. The smaller part above it stores the program. The connector at the top is a route to both power and data.

    #subhead([Which generation?],color:green)
    Our subject is the original non-wireless Pico with the RP2040 chip and bare edges. A Pico W adds wireless hardware. A Pico 2 uses a different microcontroller. Check the exact model before borrowing a pin diagram.

    #panel([In the photograph],fill:rgb("#e1f3e8"))[
      Dual Cortex-M0+ cores, 264 kB of SRAM and 2 MB of external flash. The board exposes 26 multifunction GPIO pins.
    ]
  ],widths:(61mm,1fr))
]
#pagebreak(weak:true)
#leaf[
  #heading([Six landmarks])
  #pair(board,[
    #subhead([Flip it over],color:green)
    With USB at the top, the reverse is on the left. Find the printed GP0 label near the upper right corner of that view.

    Flip the board about its long axis. GP0 is now on the upper left. This simple move explains many apparently reversed pin diagrams.

    Count the edge contacts on one long side. Some provide ground or power. Only a subset carry numbered GPIO signals.
  ],widths:(94.5mm,1fr))
  #caption("02",color:green)[Two sides of the same model. Numbered markers identify nearby features. Photo by #photo-credit("pico").]
  #v(3mm)
  #grid(columns:(1fr,1fr),gutter:gutter,row-gutter:2.8mm,
    key(1,"Micro USB",[A cable with data lines can carry a new program. A charge-only cable can power the board without transferring it.]),
    key(2,"BOOTSEL",[The pushbutton selects USB boot mode when held as the board starts.]),
    key(3,"Flash",[The small memory device above the processor retains the application without power.]),
    key(4,"RP2040",[Look for the Raspberry Pi mark on the central black square. The two processor cores share this package.]),
    key(5,"Crystal",[The small metal package below the chip provides a timing reference. The system clock can run at a different rate.]),
    key(6,"Test pads",[Round copper points on the reverse carry TP labels. Use the schematic to identify a signal before probing.]))
]
#pagebreak(weak:true)
#leaf[
  #heading([Follow the bytes])
  #architecture
  #caption("03   /   Reading map",color:green)[Simplified functional paths, with power and many peripherals omitted. The outlined area is the chip. The flash, USB connector and indicator are on the board.]
  #v(4mm)
  #pair([
    #subhead([A place for the program],color:green)
    Plug in a board that already has a program installed. Its boot code can hand control to software stored in the external flash. The processor can fetch instructions through an execute-in-place interface, often shortened to XIP.

    This is why a program can survive a power cycle while a variable in ordinary SRAM loses its value. Flash and SRAM answer different questions. What should the board run tomorrow? What value did it read a moment ago?

    #subhead([Two cores],color:green)
    Having two cores gives a developer choices. It does not split a program into two jobs automatically. Start with a single loop and identify the task that really needs independent timing.
  ],[
    #subhead([A place for timing],color:green)
    Imagine sending a repeating pattern to an external device. If the main loop also waits for serial input, the gap between changes can vary. A hardware peripheral such as SPI can generate the sequence for a supported protocol.

    For a more unusual pattern, look at programmable I/O. The RP2040 has eight PIO state machines. A short instruction sequence can move bits between the chip and its pins while the processor works on something else.

    #panel([Ask before adding a core],fill:rgb("#e1f3e8"))[
      Does the task require another general-purpose processor, or a predictable sequence of edges? Write down the timing requirement first.
    ]
  ])
  #links("pico","rp")
]
#pagebreak(weak:true)
#leaf[
  #heading([From label to light])
  #pair([
    #subhead([A name is a clue],color:green)
    A board support file connects software names to the physical design. In the Raspberry Pi SDK, look at the defaults in #code[pico.h]. Find the serial transmitter and receiver. Match the GPIO numbers against the silkscreen in the photograph.

    The table lists default choices for this model. Alternate functions can share a pin. Configuring one function may rule out another on that same pad.
  ],[
    #block(width:66mm,height:44mm,clip:true)[
      #place(top+left,dx:-40mm,dy:-13mm,picture("pico",width:224mm,height:256mm))
    ]
    #caption("04",color:green)[Reverse-side detail by #byline("pico"). Use the GP0 and GP1 labels to locate the default serial pins.]
  ])
  #v(3.5mm)
  #pins
  #caption("05",color:green)[SDK defaults for the original Pico. GPIO numbers and physical connector positions are different numbering systems. The LED is on the board.]
  #v(4mm)
  #pair([
    #subhead([Pick a starting point],color:green)
    For an interactive first session, follow the official MicroPython guide for this exact board. Hold BOOTSEL while connecting a USB data cable. Release it after connection. The boot ROM presents a drive for loading a compatible UF2 image.

    Installing firmware can replace an existing application. Use a board you control and preserve its work first. If you prefer a compiled program, the SDK also supports C and C++.
  ],[
    #subhead([Design a small test],color:green)
    Try making the indicator change once per second. Next, ask a button to change the period. Decide how the program should respond if you press the button while the LED is already on.

    Write the expected sequence before connecting hardware. A sketch with four edge times gives you a specific behavior to test. Then compare your sketch with the divider in the workshop on page #page-ref("blink",offset:3).

    #small[*Scope*   This is a documentation and photo tour. No board was programmed or measured for this article.]
  ])
  #links("pico","mp","pins")
]
