#import "../picks.typ": *

// 01 | A removable computer and its carrier.
#let berry = rgb("#7c234c")
#let silk = rgb("#f6f1ed")
#let blush = rgb("#ffb999")
#let lp = get-board("lpi")
#board(lp, paper:rgb("#42152e"), dark:true, accent:blush)[
  #giant([LICHEE PI 4A],s:51pt,c:silk)
  #v(2.5mm)
  #display(20pt,[A LINUX DESKTOP BUILT ON RISC-V],color:blush)
  #v(4mm)
  #block(width:136mm,height:94.5mm)[
    #point(-16,0,film("lpi",168mm))
  ]
  #v(1.7mm)
  #text(size:8.4pt,fill:silk)[LM4A in its carrier, still in the box. #h(1fr)#f-credit("lpi",tone:silk)]
  #v(4.4mm)
  #pair([
    #heading([Look for the seam],blush)
    What looks like a single computer in a foam tray is a pair of boards. Find the gold mounting holes around the square chip. Stay inside those four corners and you are looking at the Lichee Module 4A.
  ],[
    #heading([Why we picked it],blush)
    The TH1520 puts four XuanTie C910 application cores on that module. The carrier brings their work out to a display, network and keyboard. You can follow the processor story from a package marking all the way to a Linux prompt.
  ])
  #v(1fr)
  #data-strip(lp,fg:silk,accent:blush)
]
#pagebreak(weak:true)
#board(lp,paper:silk,follow:true)[
  #display(34pt,[WHERE DOES LINUX LIVE?],color:berry)
  #v(2.5mm)
  #text(size:12.5pt,weight:700)[Move one layer at a time, from the connectors on the outside to the chip that runs your program.]
  #v(4mm)
  #grid(columns:(49mm,39mm,38mm),gutter:5mm,align:center+horizon,
    cut("lpc",48mm),
    rotate(-90deg,reflow:true,cut("lm-detail",22.4mm)),
    cut("th1520",32mm))
  #v(2.5mm)
  #grid(columns:(49mm,39mm,38mm),gutter:5mm,align:center,
    label([01 / Carrier],color:berry),label([02 / Module],color:berry),label([03 / SoC],color:berry))
  #v(1.6mm)
  #small[Board + LM4A detail · #f-credit("lpc")#h(1fr)TH1520 · #f-credit("th1520")]
  #v(4mm)
  #pair([
    #heading([Ports stay on the carrier],berry)
    The full-size USB connectors and Ethernet jacks occupy the outer edge. To use a new peripheral, check both the carrier revision and the image that supplies its driver. A socket tells you where the cable fits.

    #v(2mm)
    #heading([The module holds state],berry)
    LPDDR4X stores live code and data. The eMMC holds files across power cycles. Check the actual module options before choosing a system image or planning a large build.
  ],[
    #heading([Keep the core names straight],berry)
    The C910 inside this part is an earlier design than the C950 IP on page #to(item("xuantie").page,strong(str(item("xuantie").page))). A RISC-V application can still depend on optional extensions, a particular ABI or kernel support.

    #v(2mm)
    #heading([What to save],berry)
    Before adding a desktop, get a serial log. Note the image filename, board ID and the line where the kernel starts. A blank monitor and a silent serial port are two different clues.
  ])
  #v(1fr)
  #panel(lp,fill:berry,highlight:silk)[
    Use the board guide to identify the console. Once logged in, run these two commands.
    #v(2.3mm)
    #text(font:mono,size:9pt,fill:white)[uname -m#linebreak()cat /proc/device-tree/model]
    #v(2.3mm)
    Save both results. One tells you the kernel architecture. The other names the machine described by the loaded device tree.
  ]
]

#pagebreak(weak:true)
// 02 | One specific teaching setup and a Linux-first exercise.
#let star=get-board("vf-lite")
#let midnight=rgb("#0d2446")
#let nova=rgb("#ffdb77")
#board(star,paper:midnight,dark:true,accent:nova)[
  #grid(columns:(1fr,31mm),align:bottom,
    giant([VISIONFIVE 2 #text(fill:nova)[LITE]],s:35pt,c:white),
    align(right)[#display(13pt,[THE LINUX],color:nova)\ #display(13pt,[EXPLORER],color:nova)])
  #v(3mm)
  #grid(columns:(105mm,1fr),gutter:3.6mm,align:horizon,
    picture("pick-lite-lab",width:105mm),[
      #letter([BENCH],s:9pt,c:nova)
      #v(1mm)
      #letter([NOTES],s:9pt,c:nova)
      #v(3mm)
      #rule(color:nova)
      #v(2.2mm)
      #small[*V1.1* \
      Board revision]
      #v(3mm)
      #small[*JH7110S* \
      Quad-core SoC]
      #v(3mm)
      #small[*40 pins* \
      GPIO header]
      #v(3mm)
      #small[*1 Gb/s* \
      Ethernet]
    ])

  #v(1.7mm)
  #small[VisionFive 2 Lite V1.1 and a breadboard LED.#h(1fr)#f-credit("lite-lab",tone:white)]
  #v(3.4mm)
  #data-strip(star,fg:white,accent:nova)
  #v(3.7mm)
  #pair([
    #heading([From boot log to light],nova)
    We picked the Lite because it lets you follow one signal all the way from a Linux command to a physical output. Locate the JH7110S under its silver lid, then follow the two wires from the header to the breadboard.

    This quad-core, 64-bit RISC-V board pairs LPDDR4 with Gigabit Ethernet. Confirm the fitted RAM, the boot selection and the storage option before choosing a system image.
  ],[
    #stop([1],[Boot the Lite],[Follow the Ubuntu guide for the Lite. Select the microSD boot path and connect the documented UART console.],accent:nova,fg:white)
    #v(2mm)
    #stop([2],[Read the handoff],[Save the U-Boot banner and the first kernel messages. Does Linux name the board you expected?],accent:nova,fg:white)
    #v(2mm)
    #stop([3],[Try one output],[Use the #source("picks-led",text(weight:700,fill:nova)[RuyiSDK LED guide]) to match the GPIO and wiring to your board. Change the blink interval.],accent:nova,fg:white)
  ])
]
// 03 | A storage experiment.
#pagebreak(weak:true)
#let banana=get-board("bpi")
#let b-yellow=rgb("#ffda37")
#board(banana,paper:rgb("#fff9df"),accent:news)[
  #block(width:frame,fill:b-yellow,inset:(x:3.3mm,y:3mm))[
    #grid(columns:(28mm,1fr),gutter:2mm,align:horizon,
      giant([8],s:77pt),[
        #display(32pt,[BANANA PI BPI-F3],color:news)
        #v(1.8mm)
        #display(15pt,[EIGHT CORES ON THE BENCH],color:news)
      ])
  ]
  #v(3mm)
  #block(width:frame,inset:(x:1.5mm,y:1.5mm),fill:white)[
    #picture("pick-bpi",width:133mm)
  ]
  #v(1.8mm)
  #small[The 26-pin header and the board it serves.#h(1fr)#f-credit("bpi")]
  #v(3.4mm)
  #data-strip(banana,accent:news)
  #v(4mm)
  #pair([
    #heading([One path at a time],news)
    Two Gigabit Ethernet ports and eight X60 cores make a useful file-server experiment. Start with one client on a trusted local network. A single transfer might spend most of its time waiting on the drive.
  ],[
    #heading([Check the drive],news)
    M.2 describes a form factor. Match the key, electrical interface and supported drive length to the board guide. Log the image version and storage device before swapping either one.
  ])
  #v(1fr)
  #panel(banana,fill:news,highlight:b-yellow)[Copy one folder to a local share, read it back and compare the files. Repeat with many small files of the same total size. Record elapsed time and errors separately. Keep the test data disposable.]
]

#pagebreak(weak:true)
// 04 | From the module to a repeatable inference experiment.
#let kit=get-board("k3")
#let deep=rgb("#080b09")
#let light=rgb("#b5e600")
#board(kit,paper:deep,dark:true,accent:light)[
  #giant([K3-CoM260],s:54pt,c:light)
  #v(2.5mm)
  #display(18.7pt,[BRINGING EDGE AI TO THE WORKBENCH],color:white)
  #v(3.3mm)
  #block(width:frame,height:81mm)[
    #on-desk("com",43,40.2,84,-3deg,shade:false)
    #point(91,4,block(width:45mm)[
      #heading([Under the fan],light)
      The processor, memory and power circuitry occupy a small computer module. The fan dominates the view. Look below it for the seam between module and carrier.
      #v(3mm)
      #heading([Along the edge],light)
      The carrier gives you the ports. Match the display plug and network jack to the kit guide before ordering accessories.
    ])
  ]
  #v(2.3mm)
  #small[Cooling fan over the module. Original green marks retained.#h(1fr)#f-credit("com",tone:white)]
  #v(4mm)
  #data-strip(kit,fg:white,accent:light)
  #v(4mm)
  #pair([
    #heading([Start with the kit],light)
    Order codes matter. A CoM260 module alone cannot give you the desk setup shown here. Check that the carrier, cooling solution and storage configuration all match the instructions you intend to use. For a first setup, identify the boot medium and the recovery connection before writing an image.
  ],[
    #heading([Why we picked it],light)
    On page #to(item("spacemit").page,strong(str(item("spacemit").page))) we met the K3’s X100 and A100 cores. Here you can ask a more useful question. How much time does a complete picture take to reach the classifier, and where does that time go?
  ])
]
#pagebreak(weak:true)
#board(kit,follow:true,paper:rgb("#edf1e6"),accent:news)[
  #giant([ONE PHOTO. TWO RUNS.],s:35pt)
  #v(3mm)
  #text(size:12pt,weight:700)[Before attaching a camera, give the software a still image you can feed it again and again.]
  #v(3.4mm)
  #grid(columns:(65mm,1fr),column-gutter:4mm,align:horizon,[
    #block(width:65mm,height:54mm,clip:true,fill:white)[
      #point(-20,-5,picture("k3-kit",width:119mm,height:119mm*1080/1920))
    ]
    #v(1.3mm)
    #small[Carrier / #f-credit("k3-kit")]
  ],[
    #block(width:67mm,height:54mm,clip:true,fill:white)[
      #point(5,2,cut("com-base",56.6mm))
    ]
    #v(1.3mm)
    #small[Underside / #f-credit("com")]
  ])
  #v(4.4mm)
  #pair([
    #heading([01   /   Pick a system],shade(kit))
    Start from the image for this carrier. The K3 Pico-ITX is a different board. Canonical documents distinct installation steps even though both products use the same processor.

    #v(2mm)
    #heading([02   /   Freeze one input],shade(kit))
    For the experiment, choose a supported Bianbu image and the matching #source("picks-sdk",strong[SpacemiT AI SDK]). Save the model, label list, input file and crop dimensions together.
  ],[
    #heading([03   /   Run the example],shade(kit))
    Follow the SDK’s ResNet classification example with its supplied input first. Save the top predictions. Next use your own photograph with the same preprocessing.

    #v(2mm)
    #heading([04   /   Make a change],shade(kit))
    Crop out part of the background. Does the top label change? If you time a run, separate file loading, resizing and inference. Report the first run separately from later ones.
  ])
  #v(1fr)
  #panel(kit,highlight:light)[The model can respond to the surroundings as well as the object. Keep both crops and their predictions. A repeatable change in the label tells you where to investigate next.]
]

#pagebreak(weak:true)
// 05 | The palm-sized Linux and RTOS board.
#let milk=get-board("duo")
#let lake=rgb("#00657c")
#let foam=rgb("#f6f8ee")
#let ocean=rgb("#003946")
#let spray=rgb("#90edd0")
#board(milk,paper:foam)[
  #grid(columns:(1fr,auto),align:horizon,[
    #big("Kodchasan",34pt,[Small board.],weight:700,color:lake)
    #v(1.7mm)
    #big("Kodchasan",34pt,[Two worlds.],weight:700,color:ocean)
  ],align(right,display(21pt,[Milk-V\ Duo S],color:lake)))
  #v(3mm)
  #block(width:frame,height:88mm)[
    #point(-16,13,rect(width:168mm,height:66mm,fill:rgb("#c5efdc")))
    #on-desk("duo",68,47,81,-8deg)
    #point(0,15,rotate(-90deg,reflow:true,letter([ETHERNET   /   USB HOST],c:lake)))
    #point(132,49,rotate(90deg,reflow:true,letter([SG2000],c:lake)))
  ]
  #v(1.5mm)
  #small[Overhead view. Trace the sockets to the two headers.#h(1fr)#f-credit("duo")]
  #v(3mm)
  #data-strip(milk)
  #v(3.5mm)
  #pair([
    #heading([Why it fits],lake)
    Imagine a networked lamp. A Linux program can take requests and write logs. A smaller real-time job can look after the pulse. Duo S gives you a compact way to explore the boundary between those tasks.
  ],[
    #heading([Read the suffix],lake)
    Choose a Duo S image for SG2000. The original Duo and Duo 256M have their own targets. Check the boot switch before choosing RISC-V software. The main Arm and RISC-V options share resources. Check the SG2000 marking near the camera connector.
  ])
]
#pagebreak(weak:true)
#board(milk,follow:true,paper:ocean,dark:true,accent:spray)[
  #giant([GIVE LINUX A HEARTBEAT],s:33pt,c:white)
  #v(3.5mm)
  #text(size:12.5pt,weight:700,fill:spray)[Can you still see the pulse while the application is busy?]
  #v(4mm)
  #grid(columns:(53mm,1fr),column-gutter:5mm,align:horizon,[
    #block(width:53mm,height:46mm,clip:true)[#point(-8,-3.6,picture("pick-duo",width:62.8mm,height:62.8mm*854/1000))]
    #v(1.4mm)
    #small[SG2000 / #f-credit("duo",tone:white)]
  ],[
    #display(16pt,[CHOOSE A BOOT PATH],color:white)
    #v(1.7mm)
    For this exercise select the RISC-V option described by #source("picks-milk",text(fill:spray,weight:700)[Milk-V]). Check the image name as well as the switch. Then use #code[uname -m] to identify the running Linux architecture.
    #v(2mm)
    #small[¹ Onboard eMMC depends on the board option. Check the fitted module before flashing.]
  ])
  #v(5mm)
  #rule(color:spray)
  #v(3.2mm)
  #pair([
    #heading([Path A   /   Linux],spray)
    Begin with the onboard LED example for your image. Find the line that drives the output and the line that waits. Change just the wait and predict what someone across the room will see.

    Keep a monotonic timestamp for each transition. Add a sensor read to the loop. Does a slow read change the longest interval between pulses?
  ],[
    #heading([Path B   /   Real time],spray)
    For a second investigation, find the RTOS example and memory map for the small core. Identify who owns the pin, how that core starts and what happens if the application reboots.

    A separate core can still wait on shared memory. Verify the communication path before assuming that moving code will solve a timing problem.
  ])
  #v(1fr)
  #panel(milk,fill:spray,highlight:ocean,fg:ocean)[Keep the first test self-contained. For a sensor, follow the board pin map and the sensor’s electrical requirements. Choose one owner for the output. Compare the largest interval as well as the average.]
  #v(2.5mm)
  #small[#source("picks-matrix")[RuyiSDK also records Zephyr 4.1.99 / BASIC / 21 SEP 2026. Each report covers one system.]]
]

#pagebreak(weak:true)
// 06 | Vision kit. Red annotations belong to the manufacturer's original.
#let cam=get-board("k230")
#let bright=rgb("#72f0cb")
#board(cam,paper:rgb("#072d30"),accent:bright,dark:true)[
  #letter([CANMV-K230   /   VISION LAB],s:11pt,c:bright)
  #v(2mm)
  #giant([GIVE YOUR PROJECT EYES],s:34pt,c:white)
  #v(3.3mm)
  #grid(columns:(82mm,1fr),column-gutter:5mm,align:horizon,[
    #block(width:82mm,height:72.25mm,clip:true)[
      #picture("pick-k-poweron",width:82mm)
      #let corner(x,y,ax,ay) = {
        point(x,y,line(end:(ax*1mm,0mm),stroke:1.05pt+bright))
        point(x,y,line(end:(0mm,ay*1mm),stroke:1.05pt+bright))
      }
      #corner(2,2,4,4)
      #corner(80,2,-4,4)
      #corner(2,70,4,-4)
      #corner(80,70,-4,-4)
    ]
  ],[
    #heading([Three checks],bright)
    #letter([01  /  SENSOR],c:bright)
    #v(.9mm)
    Can you see a live frame?
    #v(3mm)
    #letter([02  /  INPUT],c:bright)
    #v(.9mm)
    Which pixels reach the model after resizing?
    #v(3mm)
    #letter([03  /  RESULT],c:bright)
    #v(.9mm)
    Can you match a prediction to the frame that produced it?
  ])
  #v(1.6mm)
  #small[CanMV-K230 V1.0. Red marks by Canaan.#h(1fr)#f-credit("k-poweron",tone:white)]
  #v(3.5mm)
  #data-strip(cam,accent:bright,fg:white)
  #v(3.3mm)
  #pair([
    #heading([Start with a frame],bright)
    Vision brings a useful discipline to a first AI project. Save what the camera saw, then compare it with the pixels the model received. Resizing a wide frame into a square can squeeze the subject or cut it out entirely.
  ],[
    #heading([Read the silkscreen],bright)
    This is the full CanMV-K230. K230D and compact derivatives have their own memory, camera and firmware combinations. Start with the #source("picks-cam",strong[CanMV quick start]) for the matching board and verify the sensor first.
  ])
  #v(1fr)
  #panel(cam,fill:bright,highlight:news,fg:news)[Run a supplied detector on a supported object. Keep the camera fixed and change only the light. Save one missed detection beside one success. Compare the input crops before changing the threshold.]
]
#pagebreak(weak:true)
// 07 | The software target determines which architecture gets the job.
#let pico=get-board("pico2")
#let rasp=shade(pico)
#board(pico,paper:rgb("#fff5f5"))[
  #grid(columns:(1fr,auto),align:horizon,[
    #giant([PICO 2],s:50pt,c:rasp)
  ],align(right)[
    #display(23pt,[CHOOSE YOUR CORE],color:news)
    #v(1mm)
    #letter([RP2350   /   TWO TARGETS],s:9pt,c:rasp)
  ])
  #v(4mm)
  #block(width:frame,height:60mm,fill:white)[
    #point(0,27,rect(width:frame,height:7mm,fill:rgb("#ffd7e6")))
    #point(13.35,7.5,rotate(90deg,reflow:true,cut("pico",45mm)))
  ]
  #v(1.7mm)
  #small[Pico 2, top. Original Pico uses RP2040.#h(1fr)#f-credit("pico")]
  #v(3.8mm)
  #data-strip(pico)
  #v(4mm)
  #text(size:12pt,weight:700)[A familiar board outline hides a choice the earlier Pico could never offer. You can change the instruction set.]
  #v(3mm)
  #pair([
    #heading([Build for Hazard3],rasp)
    RP2350 offers a pair of Hazard3 RISC-V processors or a pair of Arm Cortex-M33 processors. Select the RISC-V target when building. The green board and a blinking LED look the same whichever architecture ran the code.
  ],[
    #heading([Check your work],rasp)
    Begin with the standard Pico 2 and the SDK blink example. In a fresh build directory select #code[pico2] and the #source("picks-pico",strong[SDK platform]) #box(code[rp2350-riscv]). Keep the ELF file as well as the flashable image.
  ])
  #v(1fr)
  #panel(pico,fill:rasp,highlight:white)[Inspect the ELF header with #box(code[readelf -h]). The machine field for this build should say RISC-V. Change the blink interval and rebuild. Can a classmate identify the architecture using only the file?]
]
#pagebreak(weak:true)
// 08 | A bare-metal experiment that fits in a pocket.
#let nano=get-board("longan")
#let fire=rgb("#ff754f")
#board(nano,paper:rgb("#1f1917"),dark:true,accent:fire)[
  #big("Bungee",29pt,[LONGAN NANO],color:fire)
  #v(1.5mm)
  #display(18pt,[BACK TO BARE METAL],color:white)
  #v(2mm)
  #grid(columns:(61mm,1fr),column-gutter:4mm,align:horizon,[
    #picture("pick-long-diagram",width:61mm)
    #v(1.6mm)
    #small[Board views · #f-credit("long-diagram",tone:white)]
  ],[
    #block(width:71mm,height:34mm)[#on-desk("longb",35,16.7,65,3deg)]
    #v(2mm)
    #small[Photo · #f-credit("longb",tone:white)]
    #v(3.6mm)
    #heading([Under the screen],fire)
    Sipeed’s product views show both sides without the display. Locate the four debug pins and the card socket in the photograph.
  ])
  #v(3.5mm)
  #data-strip(nano,fg:white,accent:fire)
  #v(4mm)
  #pair([
    #heading([Stay close to the pins],fire)
    A small display makes a good second instrument. The LED answers a single question. Has the code reached this point? The LCD can tell you how many times it got there and which branch it took.
  ],[
    #heading([Watch the variant],fire)
    Our figures describe the standard GD32VF103 board. Check the part before choosing a linker script. The Lite version has tighter memory limits. Keep the panel driver and display orientation with the project.
  ])
  #v(1fr)
  #panel(nano,fill:fire,highlight:news,fg:news)[Increment a counter in a timer callback. In the main loop, display the count and send its low bit to the LED. If the screen freezes, does the LED still change? Decide where you would put a second probe.]
]
#pagebreak(weak:true)
// 09 | The radio link is part of the experiment.
#let radio=get-board("xiao")
#let grass=shade(radio)
#board(radio,paper:rgb("#f4f7e9"))[
  #big("Kodchasan",30pt,[Tiny and connected],weight:700,color:grass)
  #v(2.3mm)
  #display(20pt,[SEEED STUDIO XIAO ESP32C3],color:news)
  #v(3mm)
  #block(width:frame,height:69mm,fill:white)[
    #point(12,5,cut("xiao-f",44mm))
    #point(80,5,cut("xiao-b",46mm))
    #point(67.6,6,line(end:(0mm,56mm),stroke:.6pt+rgb("#bac3ae")))
  ]
  #v(1.7mm)
  #small[Seeed pinout drawings · #link(find-art("pick-xiao-f").source_url)[Front] / #link(find-art("pick-xiao-b").source_url)[Back]#h(1fr)#f-credit("xiao-f")]
  #v(3.5mm)
  #data-strip(radio)
  #v(3.5mm)
  #pair([
    #heading([A number with an age],grass)
    A wireless thermometer can show the right number for the wrong reason. If the radio stops, the display may keep showing the last good reading. Give each sample a sequence number and a timestamp.
  ],[
    #heading([Allow room for radio],grass)
    The antenna is part of the build. Follow Seeed’s setup guide before switching on Wi-Fi. Use the XIAO ESP32C3 board definition in #source("picks-arduino",strong[PlatformIO]) or Arduino. Other XIAO boards can have a different CPU and pin map.
  ])
  #v(1fr)
  #panel(radio,fill:rgb("#d5ea8b"),highlight:news,fg:news)[Send one reading to a local receiver each minute. Disconnect the network for two updates. Can your receiver distinguish an old sample from a new one with an identical value? Show the age beside the number.]
]

#pagebreak(weak:true)
#include "esp-mosaico.typ"
