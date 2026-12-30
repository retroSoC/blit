#import "style.typ": *

// Figure numbers and source links follow the same index as the companion plates.
#let camera-plate(id,caption) = {
  let fig=art(id)
  let number=supplement.figures.position(f=>f.id==id)+1
  pic(id)
  v(1.7mm)
  grid(columns:(17mm,1fr),gutter:2.5mm,
    doc(fig.source,block(width:17mm,height:6mm,fill:violet,align(center+horizon,
      display(9.2pt,[Fig. #page-number(number)],color:white,weight:700)))),
    block(width:100%,above:0pt,below:0pt)[
      #set par(leading:3.2pt)
      #text(size:8.75pt,fill:charcoal,caption)
    ])
}
#let camera-head(title,copy) = block(height:28mm,width:100%,above:0mm,below:0mm)[
  #deck(title,size:31pt)
  #v(2.8mm)
  #set par(leading:4pt)
  #intro(copy,size:11.9pt)
]
#sheet-r(13,[Applications   /   Imaging],fill:mist,captioned:true,reading:("docs/ip/ppalite.md",[Pixel contract]), credits=>[
  #camera-head([From camera to display],[The sensor sets the pace. If software has to fetch every pixel as it arrives, one long interrupt can spoil a line.])
  #camera-plate("dvp")[The digital video port (DVP) samples the camera inputs at left. Configuration crosses into the sensor clock domain. A queue carries pixels back out. #credits]
  #v(4.2mm)
  #pair([
    #signpost([01   /   Read the sensor])
    An eight-bit input brings in one byte at a time. In RGB565, two bytes make a pixel. Swap them and the outline still looks right, but the colors change.

    Start with a test stripe of a known color. Look for its byte sequence in memory before enabling the display.
  ],[
    #signpost([02   /   Choose one exit])
    Follow the queue. Raw pixels and processed pixels share request 11 and DMA channel 2. Pick one route before arming the job.

    If the frame breaks up, check sync and the drop status first. A larger buffer cannot recover a byte lost at capture.
  ])
])
#sheet-r(14,[Applications   /   Pixel processing],captioned:true,reading:("docs/ip/ppalite-verification.md",[PPALite evidence]), credits=>[
  #camera-head([The row that grew by a byte],[A row of 159 grayscale pixels takes 159 bytes. The next row starts 160 bytes later. Where did the extra byte come from?])
  #camera-plate("ppalite")[PPALite selects rows and pixels, then packs the result. On the right, the raw bypass and the processed stream share one exit to DMA. #credits]
  #v(3mm)
  #block(width:100%,fill:mist,inset:(x:3mm,y:2mm))[
    #display(12pt,[159 active bytes   +   1 byte of padding],color:charcoal)
    #h(1fr)#display(12pt,[160-byte stride],color:violet)
  ]
  #v(3mm)
  #pair([
    #signpost([03   /   Pack the row])
    On each axis, PPALite can keep every sample, every second or every fourth. It can take brightness from YUV422 to make a GRAY8 thumbnail.

    Rows align to four bytes. Here, 120 rows take 19,200 bytes for 19,080 bytes of image data.
  ],[
    #signpost([04   /   Hand it on])
    Ignore padding and row two starts one byte early. The error grows each row. Send an SPI panel only the active pixels in a format it accepts.

    With two buffers, wait for the display to finish reading one before capture reuses it.
  ])
  #v(2.8mm)
  #v(1fr)
  #lift([Verified in simulation   /   17 November 2026],[
    At revision #code[a46543a2], the P4 record reports seven frames and one recovery on both TINY profiles under Verilator and Icarus. These are digital tests. Physical qualification remains open.
  ])
  #v(3mm)
])
#import "/templates/reading.typ": reading-page, anchor
#let watch-page(body,ground:white) = {
  pagebreak(weak:true)
  reading-page(head.section,[retroSoC R1 · Applications],short:[retroSoC R1],fill:ground,fg:charcoal,accent:violet)[
    #set text(fill:charcoal,hyphenate:false)
    #set par(leading:5pt,spacing:6pt)
    #body
  ]
}
#let watch-credit = doc(art("smartwatch").source,
  text(fill:violet,weight:650,supplement.credit))
#watch-page[
  #deck([A smartwatch on a single MCU],size:30pt)
  #v(2mm)
  #pic("smartwatch")
  #note[#fig("smartwatch")#h(1.3mm)#doc("publications/datasheets/tiny/sections/product-use.typ",anchor([Reference architecture],violet)). Dashed outlines mark options. The camera strip at the bottom replaces part of the watch assembly. #watch-credit]
  #v(5mm)
  #pair([
    Start at the battery and work inwards. The charger, protection devices and regulators are external. A 24 MHz oscillator feeds the controller. A reset supervisor holds it until the board is ready.
  ],[
    Now trace the connections to the edge of the drawing. A radio, a storage card and a display each make a different claim on the same small collection of pins. Which options can coexist?
  ])
]
#watch-page(ground:mist)[
  #detail("smartwatch",3.5,172.7,173,26.7,136mm)
  #note[#fig("smartwatch")#h(1.3mm)The camera uses GPIO12–23 in alternate mode 1. Its data can reach SRAM or initialized external PSRAM. #watch-credit]
  #v(5mm)
  #deck[The price of a camera]
  #v(3mm)
  #intro[Keep the camera. Where will you put a service console, and which radio connection will you give up?]
  #v(5.5mm)
  #block(width:frame,fill:violet,inset:(x:3mm,y:2.6mm))[
    #doc("docs/ip/tiny-soc.md",underline(stroke:.45pt+white,offset:1.5pt,display(11pt,[PIN 35    /    GPIO12],color:white)))
    #h(1fr)#display(11pt,[AUDIO    I²S bit clock],color:white)
    #h(1fr)#display(11pt,[CAMERA    Data 0],color:white)
  ]
  #v(5mm)
  #set text(size:10pt)
  #pair([
    #lift([Build the watch],[
      A write-only SPI display needs a stream of pixels. A touch controller has much less to say. Put it on the I²C bus with the sensors and check for duplicate device addresses. Reserve pins for interrupts as well as the clock and data pair.

      A microSD socket uses the native SDIO host. A Bluetooth Low Energy module connects over UART0. The drawing also offers a USB-to-serial bridge for service. Pick one UART attachment. Two transmitters driving the same receive wire would make a poor debugging tool.

      The radio is an external part. Its firmware, antenna and power budget belong in the board design.
    ])
  ],[
    #lift([Swap the assembly],[
      Compare the two uses of pin 35 above. The camera needs the same trace that carries the watch’s audio clock. Choose one use before routing the board.

      Continue through GPIO17 and you have reassigned the audio group. GPIO18 through GPIO23 add the remaining data bits, pixel clock, line and frame timing, and the camera clock output. Several PWM functions disappear with that choice.

      Mark every displaced signal on your schematic before ordering parts. A mode switch in firmware cannot disconnect a second device soldered to the same net.
    ])
  ])
  #v(1fr)
  #lift([Check your choice],[
    Start the console on GPIO8 and GPIO9. Moving UART0 to GPIO24 and GPIO25 still gives you only one serial stream. Which other capture functions would you lose?
  ])
  #v(2.2mm)
]
#sheet-r(17,[Applications   /   PIOLITE],beside:("piolite",),reading:("docs/ip/piolite.md",[PIOLITE contract]), credits=>[
  #deck([Programmable I/O in action],size:31pt)
  #v(1mm)
  #label([Read left to right   /   Shared storage   →   State machines   →   Queues],color:violet)
  #v(2mm)
  #pic("piolite")
  #note[#fig("piolite")#h(1.3mm)Two state machines share instruction storage. Each has its own transmit and receive queues. The general-purpose I/O bank still controls which pads they can drive. #credits]
  #v(3mm)
  #pair([
    #signpost([Listen first])
    Imagine a pulse from a sensor arriving while the CPU is busy drawing a dial. A small state machine can wait for the edge, sample an input and push a word into its receive queue.
  ],[
    #signpost([Spend 32 words])
    Both programs must fit in the shared 32-word instruction memory. Count the instructions in a transmitter and its matching receiver together. Then check how long each can run before its queue needs service.
  ])
])
#sheet-r(18,[Applications   /   Pad control],captioned:true,reading:("docs/ip/piolite-verification.md",[Verification ledger]), credits=>[
  #deck([Who owns the wire?],size:26pt)
  #v(2.3mm)
  #pair([#fig("piolite-detail-gpio-ownership")  #label([Pad ownership],color:violet)],[#fig("piolite-detail-dma-transport")  #label([DMA transport],color:violet)])
  #v(1.45mm)
  #move(dx:-10mm,block(width:156mm)[
    #grid(columns:(76mm,76mm),gutter:4mm,
      pic("piolite-detail-gpio-ownership",w:76mm),
      pic("piolite-detail-dma-transport",w:76mm))
  ])
  #note[*Drive and drain.* The two details show pad control and DMA traffic. #credits]
  #v(2mm)
  #pair(detail("piolite-detail-gpio-ownership",101,69,66.5,25,64mm),
        detail("piolite-detail-dma-transport",101,25,66.5,25,64mm))
  #v(4mm)
  #pair([
    #signpost([13   /   Pass the pad])
    Who drove the pin last cycle? The handover passes through a high-impedance state. Before claiming the output, check that user control is stable and the GPIO bank is ready.

    Try a capture program before a transmitter. Watching a pin and actively driving it are different privileges. A lost drive claim can fault an otherwise correct program.
  ],[
    #signpost([14   /   Return the channel])
    TX14 and RX15 identify requests for streams. They add no DMA channels. Bind a disabled machine to a free channel. At shutdown, drain held data and outstanding responses before reassigning it.

    To diagnose a stalled transfer, record the queue level, the request direction and the channel binding. A busy CPU tells you little about any of the three.
  ])
  #v(1fr)
  #rule(color:violet)
  #v(2mm)
  #grid(columns:(26mm,1fr),gutter:2mm,
    label([P3   Accepted],color:sea),small[Integration scope accepted on 27 November 2026.],
    label([P4   Candidate],color:violet),small[28 November. Logic capture, serial protocols and contention tests on IHP130 and ICS55. The record still says #code[phase_accepted=false].],
    label([P5   Open],color:brass),small[Timing and physical qualification remain open.])
  #v(2mm)
])
