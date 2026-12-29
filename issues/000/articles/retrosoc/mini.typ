#import "style.typ": *
#sheet-r(25,[04   /   MINI Gen2],dark:true,reading:("docs/lp-hp-architecture.md",[LP and HP roles]))[
  #signpost([In development   /   Heterogeneous Linux SoC],color:orchid)
  #v(4mm)
  #chapter-mark(24)[#deck([Two cores, \ two roles],size:54pt,color:white)]
  #v(5mm)
  #grid(columns:(62mm,1fr),gutter:6mm,portrait(1,62mm),[
    #signpost([LP   /   Hart 0],color:orchid)
    #display(23pt,[Hazard3],color:white)
    #v(2mm)
    A 32-bit manager owns startup, reset and admission to shared resources.
    #v(4mm)
    #signpost([HP   /   Hart 1],color:orchid)
    #display(23pt,[OpenC906],color:white)
    #v(2mm)
    A 64-bit application hart can run a Linux image or a separate RT-Thread build.
  ])
  #note[MINI’s design portrait. Its package remains undecided.]
  #v(5mm)
  #small[*Hart*   /   A RISC-V hardware thread has its own instruction stream and registers. Here the two harts also have different word sizes. The management software cannot simply pass a native pointer and assume that both sides interpret it the same way.]
  #v(1fr)
  #lift([An asymmetric partnership],color:orchid,[
    #pair([
      What happens if the application hangs just after turning on the display? With a single controller the same program that got into trouble may have to get itself out. MINI leaves a smaller machine in charge even when the larger one runs a sophisticated operating system.
    ],[
      Think of two firmware images with different responsibilities. One establishes the conditions in which the other may run. That division gives a designer a place to enforce a recovery policy even if the application stops answering. It also creates a communication problem.
    ])
  ])
]
#sheet-r(26,[MINI   /   Functional architecture],beside:("mini-functional",),reading:("publications/datasheets/soc-architecture.json",[Connection data]))[
  #deck([Meet in the middle],size:25pt)
  #v(1.6mm)
  #align(center,pic("mini-functional",w:132mm))
  #note[#fig("mini-functional")#h(1.3mm)1   Find LP at upper left.   2   Trace the HP bridge on the right.   3   Follow the central AXI64 path into MEM. Use the legend for crossings and gateways. See plate 28 at full scale.]
]
#sheet-r(27,[MINI   /   Startup],beside:("mini-boot",),reading:("docs/ip/hp-platform.md",[HP platform]))[
  #deck([Who boots Linux?],size:40pt)
  #v(3mm)
  #intro[The first processor to run is the one that never enters Linux.]
  #v(3mm)
  #pic("mini-boot")
  #note[#fig("mini-boot")#h(1.3mm)The supplied boot chain. Follow the top row to the right, then read back along the lower row. The LP loader keeps authority over the application.]
  #v(4mm)
  #pair([
    #signpost([Before release])
    Management firmware reads a bundle visible through XPI. It checks the header and payload checksums before placing OpenSBI, a device tree, the kernel and an initial filesystem in external SDRAM. A CRC can catch corruption. It cannot establish who prepared the image.

    With memory and the entry point ready, LP can release the application hart from reset.
  ],[
    #signpost([The first message])
    OpenSBI uses its fixed jump path into the kernel. There is no U-Boot stage in this example. The first Linux console uses the supervisor binary interface even though OpenSBI talks to UART1 underneath.

    The two harts can exchange a command and arguments through shared registers. A doorbell interrupt prompts the other side to look.
  ])
  #v(3mm)
  #grid(columns:(93mm,1fr),gutter:3mm,pic("hp-mailbox"),[
    #signpost([The mailbox])
    A sequence number lets the receiver distinguish a new event from a stale one. Large payloads stay in memory. Pressing the doorbell moves no bytes for you.
  ])
  #v(3mm)
  #small[*Interrupt check*   /   The RT-Thread run exercises the C906 internal timer and the PLIC path for the mailbox interrupt. Match the interrupt controller and hart to the active profile before reusing an older test. See the #doc("docs/hp-rv64-validation.md",[10 October OpenC906 record]).]
]
#sheet-r(28,[MINI   /   Evidence],fill:mist,beside:("sdram-detail-axi-channels",),reading:("docs/hp-rv64-validation.md",[HP test records]))[
  #pic("sdram-detail-axi-channels")
  #note[#fig("sdram-detail-axi-channels")#h(1.3mm)The SDRAM controller buffers five AXI channels. A write address, write data and the corresponding response have distinct paths.]
  #v(3.4mm)
  #deck[The last line of the log]
  #v(3mm)
  #v(4mm)
  #pair([
    #signpost([A boot is a sequence])
    A serial banner proves the console works. Next ask whether the kernel enabled virtual memory, initialized its timer and unpacked the filesystem. A broken interrupt path can strand the system after a promising first line.

    The OpenC906 record for #code[hp-linux-sim] under Verilator uses the IHP130 HP profile. Look for #code[HP_LINUX_INIT_PASS], then #code[HP_LINUX_READY] and a terminal #code[SIM_TEST_PASS code=0].
  ],[
    #signpost([Match the experiment])
    The smoke workload also emits a ready marker. Its later GA2D and cache checks belong to that workload. A regular Linux boot ends at its own ready event. Read the run target before interpreting the words.

    If the application stops responding, the manager can restrict access and control reset. Investigate outstanding traffic and ownership first. A late write can outlive the program that started it.
  ])
  #v(1fr)
  #lift([Read the dated OpenC906 section],[
    The same validation file includes older VexiiRiscv runs. Keep them separate. The Linux result cited above is upstream simulation evidence for a specific configuration. Blit did not repeat the run or measure hardware.
  ])
]
#chart(29,"r1-spec-graphics",[Graphics, media and edge AI])[
  #signpost([A still image])
  A camera on MINI writes a buffer through its capture path. JPEG reads from memory. The two engines have no private wire between them. The application has to agree with each about where one row ends and the next starts.

  #v(2mm)
  #align(center, detail("jpeg",117.8,80.8,34,20,36mm))
  #v(1.2mm)
  #note[*JPEG detail.* Packing turns coded symbols into a stream of bits.]

  #v(2mm)
  #signpost([A moving window])
  Use GA2D to compose a foreground and background. A small changing region may cost less than copying a whole screen. Budget for both reads and the final write.

  #v(2mm)
  #align(center,detail("ga2d",98.4,110.8,53.6,20,49mm))
  #v(1.2mm)
  #note[*GA2D detail.* Blending works on pixels. JPEG handles still images. Neither claim implies video playback.]

  #v(3mm)
  #doc("docs/ip/ga2d.md",strong[Try one rectangle.]) Give it a border and a nonzero origin. A solid fill on an empty surface can hide an incorrect stride. A patterned border makes a write into the next row much easier to spot.
]
#chart(30,"r1-spec-graphics",[What does the engine accelerate?],pro:true)[
  #signpost([Listen to a sample],color:brass)
  Two details from MINI show why engine counts need context. The audio unit can stage samples for I²S. Check the selected codec and firmware before promising playback.

  #v(2mm)
  #align(center,detail("apu",75,118,34.5,21.2,34mm))
  #v(1.2mm)
  #note[*MINI APU.* The interface routes samples to and from queues.]

  #v(2mm)
  #align(center,detail("npu",118,148,32.8,21.5,34mm))
  #v(1.2mm)
  #note[*MINI NPU.* An INT8 array needs packed patches and a schedule.]

  #v(2mm)
  #signpost([Read the targets],color:brass)
  Each proposed ProRes unit serves encode and decode. AV1 is decode only. MAX targets two 8K60 displays plus one 5K60. ULTRA targets up to four at 8K60. Connector routing, resolution and refresh constrain these combinations.

  #v(3mm)
  #doc("docs/ip/apu.md",strong[Codec check.]) The audio contract describes WAV/PCM and native FLAC decoding and defers MP3. The #doc("docs/ip/npu.md",strong[NPU contract]) covers a different data path. A model still needs a supported operator set and suitable buffer placement.
]
#chart(31,"r1-spec-connectivity",[Connecting the system])[
  #signpost([From port to plug])
  A USB connector on the front of a case looks like a single component. Trace the path backwards. The board must route the signals, provide protection and connect the physical interface to the controller.

  On MINI the USB 2.0 controller needs an external ULPI transceiver. Include that part in any cost or pin estimate. Network and display links also depend on the board.

  #v(2mm)
  #signpost([Then check the driver])
  MINI uses separate HP profiles for Linux and RT-Thread, with management firmware on LP. A bare-metal demonstration of the NPU or GA2D leaves a Linux driver to be checked separately.

  On TINY the camera and audio group use alternate pin settings. If you need both, go back to the pin list. Look for a different way to acquire the signal before spending time on the software.

  #v(2mm)
  #signpost([One cable test])
  Take a photo of both ends of your test cable. Record the device role, power source and enumeration log. That small record can distinguish a missing connection from a controller that detected a device but could not identify it.
]
#chart(32,"r1-spec-connectivity",[Start with a working peripheral],pro:true)[
  #signpost([Design backwards],color:brass)
  Choose a device a reader can name. A removable audio recorder needs somewhere to put samples, a way to move recordings off the machine and a way to know when a file is safely closed.

  The PRO concept names interfaces for storage and expansion. It also identifies a Linux software direction. A complete proposal would connect a particular device, board connector, controller and driver to a repeatable test.

  #v(2mm)
  #signpost([Mind the empty cells],color:brass)
  MAX and ULTRA list a Thunderbolt capability as a target. Their host connections and software remain subject to definition. An empty design decision cannot tell you how many ports a workstation could expose.

  Write down the smallest experiment that would settle the question. For the recorder, copy a known file from removable storage, verify it, then repeat while audio capture is active. Give the result a board and driver revision.

  #v(2mm)
  #signpost([Check recovery],color:brass)
  What will the recorder do when the medium fills? A visible error and a playable partial file can be more useful to a musician than a faster interface whose failure behavior remains unknown.
]
