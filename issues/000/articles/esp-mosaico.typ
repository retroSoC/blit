#import "../picks.typ": *
#let kit = get-board("mosaico")
#let chili = shade(kit)
#let pop = rgb("#d61e2e")
#let dark = rgb("#17181d")
#let cream = rgb("#faf8f3")
#let ep(id,w) = source("esp-"+id,text(weight:700,fill:chili,w))
#let sign(t) = subhead(t,color:chili,size:13pt)
#let fact(title,value) = [
  #letter(title,s:8.5pt,c:chili)
  #v(1.35mm)
  #display(15pt,value,color:dark)
]
#board(kit,paper:cream)[
  #block(width:frame,height:86mm)[
    #point(-16,0,block(width:168mm,height:86mm,clip:true)[
      #point(0,0,polygon(fill:pop,(0mm,0mm),(118mm,0mm),(82mm,86mm),(0mm,86mm)))
      #point(16,7,block(width:88mm)[
        #giant([ESP-MOSAICO],s:40pt,c:white)
        #v(7mm)
        #display(20pt,[A LITTLE SCREEN],color:white)
        #v(.9mm)
        #display(20pt,[WITH A LOT INSIDE],color:white)
        #v(5mm)
        #block(width:57mm)[#text(fill:white,size:11pt,weight:700)[Tilt the screen and feel a tap in your palm. The motion sensor and vibration motor are already on the board.]]
      ])
      #point(86,4,picture("ep-display",width:77mm))
    ])
  ]
  #v(1.8mm)
  #small[ESP-Mosaico   /   Display and enclosure.]#h(1fr)#photo-credit("ep-display")
  #v(3.6mm)
  #rule(color:chili)
  #v(2.6mm)
  #grid(columns:(1fr,1fr,1fr),gutter:3mm,
     fact("PROCESSOR","ESP32-S31NRV16"),fact("TOUCH DISPLAY","480 × 480"),fact("WORKING MEMORY",kit.ram))
  #v(2.6mm)
  #rule(color:chili)
  #v(3.6mm)
  #pair([
    #sign[A pair of boards]
    The CoreBoard and BaseBoard stack behind a square display. The CO5300 uses quad SPI to take pixels from the S31. Touch coordinates return over I²C. Storage pairs 16 MB of SPI NOR with 1 Gbit of SPI NAND.

    The BMI270 measures acceleration and rotation. Two BMM150 sensors measure magnetic fields. For sound, follow the ES8311 codec to the NS4150B amplifier.

    Both expansion slots can stay empty. Try the #ep("sim")[Wokwi touch simulation] for a separate drawing exercise.
  ],[
    #block(width:65mm,fill:white,picture("ep-front",width:65mm))
    #v(1.5mm)
    #small[#ep("mosaic")[CoreBoard V1.0   /   Open the full board map.]]
    #v(1.3mm)
    #photo-credit("ep-front")
  ])
]
#pagebreak(weak:true)
#board(kit,paper:white,follow:true)[
  #giant([SHAKE. TILT. FLIP.],s:37pt,c:chili)
  #v(2.6mm)
  #intro([Use the onboard BMI270 to turn three hand movements into messages. You’ll need the kit and a USB data cable.],size:11.6pt)
  #v(3.2mm)
  #picture("motion-icons",width:frame)
  #v(2mm)
  #grid(columns:(1fr,1fr,1fr),gutter:4mm,
    [#sign[Shake]The acceleration magnitude changes by at least 1.6 g between samples or reaches 2.6 g.],
    [#sign[Tilt]Tip one edge up. Look for at least 0.75 g on X or Y and under 0.85 g on Z, using absolute values.],
    [#sign[Flip]Turn the unit over slowly. The Z reading needs to fall to −0.70 g or below. Watch the sign in the log.])
  #v(3.2mm)
  #rule(color:chili)
  #v(3mm)
  #grid(columns:(72mm,1fr),gutter:4mm,[
    #sign[01   /   Load the example]
    Activate ESP-IDF 6.2 or later with S31 support. Start at the #ep("bsp")[BSP root] to load #ep("demo")[imu_gesture]. Back up any firmware you need before flashing. Replace PORT with your serial port.
    #v(2.3mm)
    #block(width:100%,fill:dark,inset:2.4mm)[
      #set text(fill:white,font:mono,size:8.55pt,ligatures:false)
      #set par(leading:4.1pt)
      #for row in ("cd examples/imu_gesture","idf.py --preview set-target esp32s31","idf.py build","idf.py -p PORT flash","idf.py -p PORT monitor") {box(row);linebreak()}
    ]
  ],[
    #sign[02   /   Read the log]
    Look for #code("gesture=tilt") and three readings in g. The #ep("code")[classifier] aims to sample every 40 ms. It checks shake first, then flip, then tilt.

    An accepted change starts a 600 ms cooldown. Rest the board between trials. Holding a tilt will not keep firing the same event.
  ])
  #v(3mm)
  #grid(columns:(36mm,36mm,1fr),gutter:3mm,[
    #detail-window("ep-front",(.268,.261),36mm,26mm,74mm)
    #v(1.2mm)
    #small[Front   /   BMI270 by IMU]
  ],[
    #detail-window("ep-back",(.224,.54),36mm,26mm,81mm)
    #v(1.2mm)
    #small[Rear   /   Motor above USB]
  ],[
    #sign[03   /   Feel the tap]
    On V1.0 a match triggers the motor and orange status LED (GPIO3, active low) for 80 ms. #ep("v12")[V1.2] drops the programmable LED. Expect logs and vibration only. The charging light is separate.
  ])
  #v(2.1mm)
  #small[Details   /   #photo-credit("ep-front")   ·   #link(find-art("ep-back").source_url)[Rear view]]#h(1fr)
  #small[Source walk-through. No hardware test.]
  #v(3mm)
  #block(width:frame,inset:2.35mm,fill:rgb("#fff0ec"))[
    #text(size:9.5pt)[#text(fill:chili,weight:700)[Try it twice]   /   Flip slowly, then quickly. If the fast flip logs a shake first, look at the change in acceleration and the cooldown.]
  ]
]
