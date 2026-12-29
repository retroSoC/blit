#import "style.typ": *

#sheet-r(7,[02   /   TINY Gen1],dark:true,reading:("docs/ip/tiny-soc.md",[TINY design contract]))[
  #signpost([In development   /   Compact control MCU],color:orchid)
  #v(4mm)
  #chapter-mark(6)[#deck([Small by design],size:53pt,color:white)]
  #v(5mm)
  #pair([
    #portrait(0,83mm)
    #note[The TINY badge from the family portrait.]
  ],[
    #set par(leading:5pt)
    #display(30pt,[128 KiB],color:orchid)
    #v(2mm)
    #intro[Four groups of local memory]
    #v(5mm)
    #display(30pt,[8 channels],color:orchid)
    #v(2mm)
    #intro[Central DMA]
    #v(5mm)
    #display(30pt,[1 hart],color:orchid)
    #v(2mm)
    #intro[Hazard3 RV32IMC]
  ],widths:(83mm,1fr))
  #v(5mm)
  #small[*Which channel count?*   /   One #doc("docs/ip/tiny-soc.md#L72",[earlier paragraph]) still says four. The #doc("rtl/tiny/top/retrosoc_tiny.sv#L1399",[DMA parameter]) and #doc("rtl/tiny/top/retrosoc_tiny.sv#L1369",[its matching guard]) both specify eight in this revision. The Gen1 highlights opposite use that count.]
  #v(1fr)
  #lift([The smallest useful camera], color:orchid,[
    #intro[How much of a picture can you keep if your entire machine has 128 KiB of local SRAM?]
    #v(3mm)
    #pair([
      Start with a hypothetical 320 × 240 sensor frame. RGB565 packs the colors into two bytes per pixel. A single tightly packed frame takes 153,600 bytes, already more than the 131,072 bytes on the chip.
    ],[
      A vivid preview can still be possible. Sample one pixel in two along both axes and the image needs 38,400 bytes before padding. You just bought enough room to ask a better question. Who will move those bytes while the CPU reads a button?
    ])
  ])
]
#sheet-r(8,[TINY   /   At a glance],beside:("tiny-gen1-highlights",),reading:("docs/ip/tiny-ics55-platform.md",[Platform notes]))[
  #pic("tiny-gen1-highlights")
  #note[#fig("tiny-gen1-highlights")#h(1.3mm)The Gen1 highlights plate groups functions around an illustrative chip mark. Several of these functions share physical pins.]
  #v(3.4mm)
  #deck([Let the peripherals do it],size:29pt)
  #v(3mm)
  #intro[Set up a transfer, do something else, then collect the result. That rhythm explains the curious mix of blocks on this MCU.]
  #v(4mm)
  #v(4mm)
  #pair([
    #signpost([Small programs])
    The Hazard3 core implements the compressed instruction extension. The standard firmware build uses RV32IM. Keeping those facts separate matters when you compare an assembly listing with what the hardware could run.

    A central direct memory access controller, or DMA, takes over repetitive transfers. PIOLITE gives short programs precise control over selected pins. PPALite sits in the path of incoming pixels, where a reduction can save memory traffic before a frame ever reaches SRAM.
  ],[
    #signpost([Two build choices])
    The project selects ICS55 as the primary wired controller profile. At startup the executable configuration uses the external SAFE24 clock. The phase-locked loop stays parked. A planned clock is a poor basis for a camera timing budget.

    IHP130 remains a compatibility profile. A result collected with its memory models belongs to that particular build. Write down the profile, simulator and firmware revision together whenever you compare runs.
  ])
  #v(1fr)
  #rule(color:violet)
  #v(2mm)
  #intro(size:11pt)[Bench question   /   After a transfer, which event proves the final word arrived? Keep that question open as you turn the page.]
]
#sheet-r(9,[TINY   /   The fabric],beside:("tiny-soc-functional",),reading:("rtl/tiny/integration/soc_topology.json",[RTL topology]))[
  #deck[Inside a tiny MCU]
  #v(2mm)
  #pic("tiny-soc-functional")
  #note[#fig("tiny-soc-functional")#h(1.3mm)Start at Hazard3. Local instruction and data traffic can reach SRAM through the memory front end. Follow the separate path down to the system fabric for peripheral access.]
  #v(2mm)
  #pair([
    A register write travels over AXI32 and through a bridge into an APB4 region. The peripheral answers in its own clock domain. The crossing logic keeps the two sides in step.
  ],[
    Clock, reset and interrupt state matter just as much as the address. A disabled block cannot respond the way your driver expects. Find the RCU before blaming the data path.
  ])
]
#sheet-r(10,[TINY   /   Address decoding],beside:("address-map","dma",),reading:("docs/ip/tiny-soc.md",[Memory contract]))[
  #deck[Where does a write go?]
  #v(3mm)
  #grid(columns:(60mm,1fr),gutter:5mm,
    detail("address-map",2.6,3.2,61.5,163,60mm),[
      #signpost([Two views])
      The map on the left uses inclusive endpoints. Starting at #code[0x30000000], four groups of 32 KiB run through #code[0x3001FFFF]. Add one to the difference to get the size.

      GPIO control and user windows reach the same bank of pads. A second address does not buy another set of pins. The RCU registers live inside SYSCTRL.

      A valid AXI access to a gap returns a decode error. Check the address first, then look at who issued it.

      #v(3mm)
      #signpost([A second requester])
      Software can configure DMA at #code[0x1000A000]. That address belongs to a peripheral register block. The data address it programs can point to SRAM. DMA then issues its own reads and writes.

      A stream can end while a write response is still outstanding. Before handing a filled buffer to another task, check the transfer result and the peripheral’s error flags. A word entering a FIFO proves only that one step succeeded.

      #v(3mm)
      #small[#fig("address-map")#h(1.3mm)*Map detail.* Bar heights are schematic. The XPI range describes an aperture. Its usable capacity depends on the device and slot configuration.]
    ])
  #v(2mm)
  #align(center,detail("dma",28.4,148,123,26.8,128mm))
  #note[#fig("dma")#h(1.3mm)*DMA detail.* Follow the write grant to the response on the right. The eight channels share a single AXI master.]
]
#chart(11,"r1-spec-memory",[Memory changes everything])[
  #signpost([Room for a second frame])
  Two sampled frames from our example occupy 76,800 bytes before padding. That leaves 54,272 bytes in TINY’s SRAM for everything else, assuming no other reservations. A linker map tells you how much is really free.

  An external PSRAM can change that budget. The Tiny option is 8 MiB on the XPI bus. A much larger address aperture appears on the previous page because the decoder reserves a range. A board can leave the socket empty.

  #v(2mm)
  #signpost([Who can see it?])
  MINI exposes a 64 MiB SDRAM window. Check the board population to find the physical capacity. Its NPU has 64 KiB of private SRAM, useful for local arithmetic and unavailable as general working space.

  In the STD column the L1 entry belongs to the Linux core. The DDR figures give minimum and preferred targets.

  #v(2mm)
  #signpost([On the linker map])
  Find the end of static data and the space set aside for the stack. Now mark both frame buffers at their aligned addresses. If the intervals overlap, change the resolution or the placement before changing the code that copies pixels.
]
#chart(12,"r1-spec-memory",[Capacity is only half the story],pro:true)[
  #signpost([The waiting game],color:brass)
  Imagine a graphics routine reading a texture. A nearby cache can satisfy repeated accesses quickly. A stream that walks through fresh data may spend most of its time waiting for the memory controller.

  PRO targets a shared coherent L2 and a private instruction and data cache per application core. The L1 figures are minima. Coherence helps cores agree on shared values. The program must still decide who writes a buffer and when another thread may read it.

  #v(2mm)
  #signpost([Try the arithmetic],color:brass)
  MAX and ULTRA propose unified memory. Their bandwidth figures are peaks. Suppose a task reads 100 MB and writes 100 MB every frame. At 60 frames a second those two transfers alone require 12 GB/s in decimal units.

  Add temporary surfaces and competing clients before comparing that estimate with a controller target. Real traffic depends on data reuse, burst length and scheduling. This is a sizing exercise.

  #v(2mm)
  #signpost([A revealing change],color:brass)
  Try processing one small rectangle at a time. A tile that fits in cache can survive several passes before being written back. The algorithm does the same arithmetic while the memory bus sees a different job.
]
