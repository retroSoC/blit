#import "style.typ": *

#sheet-r(22,[Applications   /   Imaging],fill:mist,reading:("docs/ip/ppalite.md",[Pixel contract]))[
  #deck([From camera to display],size:37pt)
  #v(3mm)
  #intro[The camera sets the pace. If software has to fetch each pixel as it arrives, a long interrupt can ruin a line.]
  #v(2mm)
  #pic("dvp")
  #note[The digital video port (DVP) samples in the sensor clock domain. Configuration crosses one way. A queue carries pixel data back the other way.]
  #v(3mm)
  #pair([
    #signpost([Start at the sensor])
    An eight-bit input carries a byte at a time. In RGB565 mode the receiver needs two bytes to reconstruct a pixel. Change their order and the colors go wrong, even when the image outline is perfect.

    Check a short test pattern before enabling the display. A stripe of a known color gives you a precise byte sequence to look for in memory.
  ],[
    #signpost([Find the narrow passage])
    Follow the queue to the single choice of raw or processed output. Both routes use request 11 and DMA channel 2. Select one path before arming the job.

    If a frame is damaged, check synchronization and drop status first. A larger destination buffer cannot restore a byte lost at capture.
  ])
]
#sheet-r(23,[Applications   /   Pixel processing],reading:("docs/ip/ppalite-verification.md",[PPALite evidence]))[
  #deck[The row that grew by a byte]
  #v(3mm)
  #pic("ppalite")
  #note[The inline PPALite engine selects rows and pixels, then packs the result. A raw bypass shares the same exit to DMA.]
  #v(4mm)
  #pair([
    #signpost([Plan the stride])
    PPALite can keep every first, second or fourth sample independently in each direction. For a YUV422 input it can pick out the brightness samples and store them as GRAY8. That makes a compact monochrome thumbnail.

    Suppose a processed row contains 159 grayscale pixels. Its data needs 159 bytes. The transport rounds each row up to a multiple of four, so row two starts 160 bytes after row one. After 120 rows, the buffer has used 19,200 bytes for 19,080 useful bytes.
  ],[
    #signpost([Hand it on])
    Tell the reader both numbers. A program that treats each row as tightly packed will start one byte too early on the second line and drift farther on every line. For an SPI panel, choose a pixel format the display understands and send the active part of each row.

    A second buffer lets capture and display alternate roles. Keep ownership explicit. The camera can reclaim a buffer only after the display transfer has finished reading it.
  ])
  #v(1fr)
  #lift([Verified in simulation   /   17 November 2026],[
    At functional revision #code[a46543a2], the P4 record reports seven frames and one recovery on both TINY profiles under Verilator and Icarus. This result covers the recorded digital tests. Physical qualification remains open.
  ])
]
#sheet-r(24,[Applications   /   Wearables],reading:("publications/datasheets/tiny/sections/product-use.typ",[Application notes]))[
  #deck([A smartwatch on a single MCU],size:30pt)
  #v(2mm)
  #pic("smartwatch")
  #note[Reference architecture. Dashed outlines indicate options. The camera strip along the bottom replaces part of the watch assembly.]
  #v(2mm)
  #pair([
    Start at the battery and work inwards. The charger, protection devices and regulators are external. A 24 MHz oscillator feeds the controller. A reset supervisor holds it until the board is ready.
  ],[
    Now trace the connections to the edge of the drawing. A radio, a storage card and a display each make a different claim on the same small collection of pins. Which options can coexist?
  ])
]
#sheet-r(25,[Applications   /   Pin budgeting],fill:mist,reading:("docs/ip/tiny-soc.md",[Pin assignment table]))[
  #deck[The price of a camera]
  #v(3mm)
  #intro[The drawing offers an audio watch and a camera option. A shopping list that includes everything on the page will get you into trouble.]
  #v(4mm)
  #detail("smartwatch",3.5,172.7,173,26.7,136mm)
  #note[Detail of the reference assembly. The camera takes GPIO12–23 in alternate mode 1. Its image data can reach SRAM or initialized external PSRAM.]
  #v(5mm)
  #pair([
    #lift([Build the watch],[
      A write-only SPI display needs a stream of pixels. A touch controller has much less to say. Put it on the I²C bus with the sensors and check for duplicate device addresses. Reserve pins for interrupts as well as the clock and data pair.

      A microSD socket uses the native SDIO host. A Bluetooth Low Energy module connects over UART0. The drawing also offers a USB-to-serial bridge for service. Pick one UART attachment. Two transmitters driving the same receive wire would make a poor debugging tool.

      The radio is an external part. Its firmware, antenna and power budget belong in the board design.
    ])
  ],[
    #lift([Swap the assembly],[
      Pick one terminal as a starting point. Pin 35 is GPIO12. In the audio build it carries the I²S bit clock. In the camera build it receives data bit zero. One copper trace cannot give both devices exclusive access.

      Continue through GPIO17 and you have reassigned the audio group. GPIO18 through GPIO23 add the remaining data bits, pixel clock, line and frame timing, and the camera clock output. Several PWM functions disappear with that choice.

      Mark every displaced signal on your schematic before ordering parts. A mode switch in firmware cannot disconnect a second device soldered to the same net.
    ])
  ])
  #v(4mm)
  #small[*One way to check your answer*   /   Start the console on GPIO8 and GPIO9. UART0 can move to GPIO24 and GPIO25, but moving the same controller leaves you with just one serial stream. Look for the additional capture functions you would give up on those pads.]
  #v(1fr)
  #rule(color:violet)
  #v(2mm)
  #intro(size:12pt)[Try it on paper   /   Keep the camera. Where will you put a service console, and which optional radio connection will you sacrifice?]
]
#sheet-r(26,[Applications   /   PIOLITE],reading:("docs/ip/piolite.md",[PIOLITE contract]))[
  #deck([Programmable I/O in action],size:33pt)
  #v(2mm)
  #pic("piolite")
  #note[Two state machines share instruction storage. Each has its own transmit and receive queues. The general-purpose I/O bank still controls which pads they can drive.]
  #v(3mm)
  #pair([
    #signpost([Listen first])
    Imagine a pulse from a sensor arriving while the CPU is busy drawing a dial. A small state machine can wait for the edge, sample an input and push a word into its receive queue.
  ],[
    #signpost([Spend 32 words])
    Both programs must fit in the shared 32-word instruction memory. Count the instructions in a transmitter and its matching receiver together. Then check how long each can run before its queue needs service.
  ])
]
#sheet-r(27,[Applications   /   PIOLITE],reading:("docs/ip/piolite-verification.md",[Verification ledger]))[
  #deck[Who owns the wire?]
  #v(4mm)
  #pair([
    #pic("piolite-detail-gpio-ownership")
    #note[*Drive.* A claim depends on the pin remaining available to the state machine.]
  ],[
    #pic("piolite-detail-dma-transport")
    #note[*Drain.* A channel lease outlives the last instruction that requested a word.]
  ])
  #v(4mm)
  #pair([
    #signpost([Pass the pad])
    A protocol engine may know exactly when it wants to drive a pin. That still leaves the problem of who was driving it a cycle ago. The handover passes through a high-impedance state. Check that user control is stable and the GPIO bank is ready before claiming the output.

    Try a capture program before a transmitter. Watching a pin and actively driving it are different privileges. A lost drive claim can fault an otherwise correct program. A good test takes that claim away deliberately and observes both the state machine and the output enable.
  ],[
    #signpost([Return the channel])
    TX14 and RX15 identify streams. They are request numbers, not extra DMA channels. Bind a disabled machine to an available channel. When closing it down, let held data and outstanding responses drain before you give the channel to someone else.

    To diagnose a stalled transfer, record the queue level, the request direction and the channel binding. A busy CPU tells you little about any of the three. Compare a short capture that fits in the queue with a longer one that needs continuous service.
  ])
  #v(1fr)
  #lift([Three different levels of evidence],[
    The team accepted the P3 integration scope on 27 November 2026. The 28 November P4 candidate includes logic capture, serial protocols and contention tests on IHP130 and ICS55. Its records still say #code[phase_accepted=false]. P5 timing and physical qualification remain open.
  ])
]
