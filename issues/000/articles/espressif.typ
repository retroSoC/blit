#import "../layout.typ": *
#let a = item("espressif")
#let coal = rgb("#17181d")
#let paper = rgb("#faf8f3")
#let coral = rgb("#ff6258")
#let fire = rgb("#d61e2e")
#let red = rgb("#af2030")
#let smoke = rgb("#d4d3d6")
#let quiet = rgb("#46454b")
#let leaf = page-body.with([Company profile], [#strong(a.section)   /   #a.title])
#let night = leaf.with(fill:coal,dark:true,tint:coral)
#let day = leaf.with(fill:paper,tint:red)
#let ep(id, words) = source("esp-"+id,strong(words))
#let billboard(model,lines,lead,art,w,x,y) = {
  block(width:frame,height:91mm)[
    #point(-16,0,block(width:168mm,height:91mm,clip:true)[
      #point(0,0,polygon(fill:fire,(106mm,0mm),(168mm,0mm),(168mm,91mm),(69mm,91mm)))
      #point(x,y,picture(art,width:w))
      #point(16,4,block(width:76mm)[
        #big("Anton",45pt,model,color:white)
        #v(5mm)
        #for title in lines {
          display(24pt,title,color:coral)
          v(.8mm)
        }
      ])
      #point(16,56,block(width:51mm)[
        #set par(leading:5pt)
        #text(size:11pt,weight:700,fill:white,lead)
      ])
    ])
  ]
}
#let stat(value,desc) = [
  #display(24pt,value,color:white)
  #v(1.6mm)
  #label(desc,size:10pt,color:coral)
]
#let numbers(..data) = {
  v(4mm)
  rule(color:coral,weight:1pt)
  v(3mm)
  grid(columns:(1fr,1fr,1fr),gutter:3mm,..data.pos().map(s=>stat(..s)))
  v(3mm)
  rule(color:coral)
  v(4mm)
}
#let small-board(id,pos,area,caption) = [
  #block(fill:white,width:65mm,detail-window(id,pos,65mm,32mm,area))
  #v(1.65mm)
  #small[#text(fill:smoke,caption)]
  #v(1.65mm)
  #photo-credit(id,color:smoke)
]
#let dark-key(t) = subhead(t,color:coral,size:13pt)
#let key(t) = subhead(t,color:red,size:13pt)
#let diagram(model,deck,id,caption) = {
  big("Anton",34pt,[INSIDE THE #model],color:coal)
  v(2.45mm)
  intro(deck,size:11.7pt)
  v(3mm)
  align(center,picture(id,width:132mm))
  v(1.5mm)
  small[#text(fill:red,weight:700)[Blit   /   Simplified illustration]#h(2mm)#caption]
  v(3mm)
}
#night[
  #bookmark(a)
  #set text(fill:white)
  #profile-line("01",[Espressif   /   Imaging],coral)
  #billboard("ESP32-P4",("SEE. PROCESS.","DISPLAY."),[Point a camera at a solder joint. How do you get a sharp close-up onto a screen while the iron is still moving?],"ep-p4",95mm,71,2)
  #v(1.8mm)
  #small[#ep("p4ev")[ESP32-P4X Function EV Board V1.6]   /   Evaluation hardware.]
  #h(1fr)#photo-credit("ep-p4",color:smoke)
  #numbers(("400 MHz","Dual HP cores / up to"),("768 KB","HP SRAM"),("40 MHz","LP core / up to"))
  #set par(leading:5.2pt)
  #pair([
    #dark-key[Where’s the Wi-Fi?]
    Espressif gives the #ep("p4")[ESP32-P4] two high-performance RISC-V cores and a smaller low-power core. The P4 can drive a display, encode H.264 video and handle high-speed USB. Ethernet needs a separate PHY.

    For wireless, look on the board. The #ep("p4radio")[P4 has no on-chip radio]. The ESP32-C6-MINI-1 module supplies Wi-Fi and Bluetooth LE.
  ],small-board("ep-p4-map",(.233,.236),160mm,[Board detail   /   Find the square P4 package. The clock figures here apply to P4 revision 3.x.]))
  #v(1fr)
  #profile-foot(coral,smoke,[#ep("p4spec")[P4 data sheet]#h(4mm)#ep("p4ev")[Board map]])
]
#pagebreak(weak:true)
#day[
  #set text(fill:coal)
  #set par(leading:5pt)
  #profile-line("02",[ESP32-P4   /   Data path],red,light:true)
  #diagram("P4",[Follow a camera preview through the chip. The sensor sets the pace. The display has its own deadline. Memory lets the two share a frame.],"p4-flow",[One possible video pipeline. The branches are options.])
  #pair([
    #key[How many bytes?]
    An 800 × 480 RGB565 frame uses two bytes per pixel, or *750 KiB*. Two buffers take *1,500~KiB* before padding. Check your PSRAM budget before picking a panel.
  ],[
    #key[Who owns the frame?]
    After the #ep("isp")[image signal processor] adjusts the pixels, direct memory access (DMA) moves them into memory. Fill one buffer while the panel reads the other. Swap when both jobs finish.
  ])
  #v(3mm)
  #block(width:frame,fill:coal,inset:3mm)[
    #text(fill:white,size:10pt)[#text(fill:coral,weight:700)[Try it]   /   Offload rotation to the pixel processing accelerator (PPA). Count dropped frames with and without it.]
  ]
  #v(1fr)
  #profile-foot(red,quiet,[#ep("p4spec")[P4 peripherals]#h(4mm)#ep("isp")[ISP guide]])
]
#pagebreak(weak:true)
#night[
  #set text(fill:white)
  #profile-line("03",[Espressif   /   Connectivity],coral)
  #billboard("ESP32-S31",("CONNECTED","BY DESIGN"),[A wall controller might pair with a phone, join a home network and listen for a door sensor. Where do the radios fit?],"ep-s31",134mm,51,-3)
  #v(1.8mm)
  #small[#ep("s31ev")[ESP32-S31 Function CoreBoard-1]   /   Shielded WROOM-3 module.]
  #h(1fr)#photo-credit("ep-s31",color:smoke)
  #numbers(("320 MHz","Dual HP cores / up to"),("512 KB","HP SRAM"),("2.4 GHz","Wi-Fi 6"))
  #set par(leading:5.2pt)
  #pair([
    #dark-key[Look under the shield]
    Under that shield, the #ep("s31")[ESP32-S31] combines two 32-bit RISC-V application cores with a low-power core rated up to 40 MHz. The radio shares the chip with the CPUs.

    The same chip family also fits a handheld. Compare the shield with the exposed package on ESP-Mosaico on the right. Espressif #ep("mass")[announced mass production] in July 2026.
  ],[
    #grid(columns:(39mm,1fr),gutter:2.7mm,align:horizon,
       detail-window("ep-front",(.235,.187),39mm,31mm,74mm),[
         #label([Detail],color:coral)
         #v(1.6mm)
         #small[Find the S31 at left. Look below the IMU axes for the board revision.]
       ])
    #v(2mm)
    #small[ESP-Mosaico   /   ESP32-S31NRV16 package.]
    #v(1.6mm)
    #photo-credit("ep-front",color:smoke)
  ])
  #v(1fr)
  #profile-foot(coral,smoke,[#ep("s31spec")[S31 data sheet]#h(4mm)#ep("s31ev")[CoreBoard guide]])
]
#pagebreak(weak:true)
#day[
  #set text(fill:coal)
  #set par(leading:5pt)
  #profile-line("04",[ESP32-S31   /   Data path],red,light:true)
  #diagram("S31",[Start at the bottom with a sensor. Follow a reading into memory, then ask which radio link should carry it out of the device.],"s31-flow",[Functional groups. Radio modes share air time.])
  #pair([
    #key[One reading, three routes]
    Use Bluetooth LE for a phone, Thread over IEEE 802.15.4 for a hub or Wi-Fi for a server. Check stack support and radio coexistence before combining jobs.
  ],[
    #key[When to run a cable]
    A fixed panel could use the gigabit Ethernet MAC with an external PHY, or high-speed USB OTG. Check the board schematic to see which signals actually reach a connector.
  ])
  #v(3.2mm)
  #rule(color:red)
  #v(2.5mm)
  #let kit = item("boards").chapters.find(ch=>ch.key=="mosaico")
  #text(size:10pt)[*P4 or S31?* Start with P4 for a MIPI camera and display. Choose S31 for a wireless control surface. See #ep("mosaic")[ESP-Mosaico] on page #page-ref("boards",offset:kit.offset).]
  #v(1fr)
  #profile-foot(red,quiet,[#ep("s31spec")[S31 data sheet]#h(4mm)#ep("web")[Espressif]],site:"esp-web",qr:"esp-qr")
]
