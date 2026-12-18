#import "../layout.typ": *
#let a = item("community")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/community/motion.typ": profile
#let frame = json("../assets/community/frames.json")
#let source-code = read("/"+a.program)
#let face(mood,wide,shade:clover) = {
  let unit = wide/frame.width
  let rows = frame.frames.at(mood)
  block(fill:black,width:wide,height:frame.height*unit)[
    #for (y,row) in rows.enumerate(){
      for (x,b) in row.clusters().enumerate(){
        if b=="1" {
          place(top+left,dx:x*unit,dy:y*unit,rect(fill:shade,width:.92*unit,height:.92*unit))
        }
      }
    }
  ]
}
#let robot-line = small[#ecos("robot")[© ECOS   /   Desktop robot photograph. Original watermark retained.]]
#leaf[
  #bookmark(a)
  #display(52pt,[A FACE IN PIXELS],color:white)
  #v(3mm)
  #intro[The little machine on our cover has a face made of light. How few marks does it take to change its expression?]
  #v(5mm)
  #block(height:94mm)[
    #place(top+left,dx:-9mm,block(width:154mm,fill:rgb("#cee5de"),inset:(y:2mm),picture("ecos-robot",width:154mm)))
  ]
  #robot-line
  #v(5mm)
  #pair([
    #label([The face in the photograph],color:clover,size:11pt)
    #v(2mm)
    Cover the two eyes with your thumb. Does the tiny mouth still look happy? Then hide the mouth and look at the angled strokes above the cheeks. Which detail did most of the work?

    This is a useful starting point for a robot interface. You can change the impression of a machine before you move a single joint.
  ],[
    #label([Our build],color:clover,size:11pt)
    #v(2mm)
    We drew a different face on a small grid and wrote a program to play three expressions. You can reproduce the experiment with a terminal. No cable, display driver or robot is required.

    The ECOS photograph inspired the exercise. The graphics below come from our software and have not been loaded on the photographed device.
  ])
  #v(1fr)
  #grid(columns:(1fr,1fr,1fr),gutter:2mm,..("happy","blink","curious").map(k=>face(k,42mm)))
]
#pagebreak(weak:true)
#leaf[
  #maker("01","Look behind the smile",ecos("robot")[ECOS photo])
  #intro[Identify the parts of the machine that will matter when the drawing has to share a real enclosure with moving parts.]
  #v(5mm)
  #grid(columns:(66mm,1fr),gutter:4mm,row-gutter:5mm,
    detail-window("ecos-robot",(.58,.05),66mm,57mm,285mm),
    [
      #label([At the front],color:clover,size:12pt)
      #v(2mm)
      The display sits on a board with holes near the corners. The face occupies only part of the dark window. A bezel, a mounting screw or a ribbon cable can steal the space a drawing program treats as available.

      The photograph gives us a viewing angle. The actual pixel count, controller and initialization sequence need the module record.
    ],
    detail-window("ecos-robot",(.25,.035),66mm,50mm,220mm),
    [
      #label([On the upper deck],color:clover,size:12pt)
      #v(2mm)
      Follow the loops of wire below the stack of boards. Some components disappear behind connectors. Draw the path a cable would need if you removed the top board for service. Leave clearance for the plug as well as the wire.
    ],
    detail-window("ecos-robot",(.262,.485),66mm,61mm,213mm),
    [
      #label([Under the frame],color:clover,size:12pt)
      #v(2mm)
      A pale horn projects from a blue servo case. Trace an arc around its center on a copy of the photograph. Does the horn approach a cable or the edge of the frame?

      This is a clearance question. The motion range and safe pulse settings need the exact actuator specification.
    ])
  #v(1fr)
  #small[Three details from #ecos("robot")[the ECOS original]. Full photograph and watermark on the facing page.]
]
#pagebreak(weak:true)
#leaf[
  #maker("02","Pack a row", [Software study])
  #set text(size:10pt)
  #intro[Choose 48 columns and 32 rows. A pixel is either lit or dark. The grid is ours, so we get to choose how the bytes work.]
  #v(4mm)
  #grid(columns:(81mm,1fr),gutter:4mm,face("happy",81mm),[
    #display(31pt,[192 BYTES],color:clover)
    #v(2mm)
    Eight pixels fit into one byte. A row takes six bytes. Multiply by 32 rows and the entire picture fits into 192 bytes.
  ])
  #v(4mm)
  #let lines = source-code.split("\n")
  #let start = lines.position(s=>s.contains("def dot("))
  #code-panel(lines.slice(start,start+4).map(s=>s.slice(4)).join("\n"),title:[Writing a pixel   /   excerpt from face.py])
  #v(4mm)
  #pair([
    #label([First find the byte],color:clover)
    #v(2mm)
    Number both axes from zero at the upper left. Pixel (11, 10) belongs to row ten. Skip sixty bytes to reach that row. The first eight columns occupy one more byte. Our pixel belongs to byte 61.

    The bounds check matters. A negative coordinate can have a perfectly valid meaning to Python when it indexes a buffer from the end.
  ],[
    #label([Then find the bit],color:clover)
    #v(2mm)
    Eleven leaves a remainder of three when divided by eight. Shift the high bit three places right. The mask is hexadecimal 10. OR it into the byte to light that pixel while preserving the other seven.

    The next frame starts with a clean buffer, so an old eye cannot leave a trail when it moves.
  ])
  #v(1fr)
  #strip([Row 10   /   Six bytes],[MSB first],fill:rgb("#164f42"))
  #v(2mm)
  #let bits = frame.frames.happy.at(10)
  #text(font:mono,size:9pt,fill:clover,range(6).map(n=>bits.slice(n*8,n*8+8)).join("  "))
  #v(3mm)
  #small[The face and each thumbnail in this story are drawn directly from the example’s output. Green is our preview color.]
]
#pagebreak(weak:true)
#leaf[
  #maker("03","Time the blink",[Desktop preview])
  #intro[One expression can feel quite different when you change only the time it stays on screen.]
  #v(4mm)
  #grid(columns:(1fr,1fr),gutter:4mm,
    ..frame.timeline.enumerate().map(((n,f))=>[
      #face(f.first(),66mm,shade:if n==3 {rgb("#ffe367")} else {clover})
      #v(1mm)
      #label([#(n+1)  /  #f.first()    #f.last() ms],color:clover)
    ]))
  #v(4mm)
  #code-panel("python "+a.program+" --play\npython "+a.program+" --pbm build/000/faces")
  #v(3mm)
  #pair([
    #label([Inspect the frames],color:clover)
    #v(2mm)
    The first command plays the sequence with its intended durations. The second also writes three PBM images. In that file format a set bit means black, so the exporter reverses the bits for a bright face on a dark background.
  ],[
    #label([Your edit],color:clover)
    #v(2mm)
    Change the blink from 100 to 400 ms in a working copy. Play the sequence with the timing option. Does it feel more like a pause? The timestamps are requested delays. Actual terminal refresh depends on the host.
  ])
  #v(1fr)
  #small[Before a hardware port, confirm the panel size, bit order, addressing direction and driver. The ECOS firmware and transport are outside this demonstration.]
]
#pagebreak(weak:true)
#leaf[
  #set par(leading:6.6pt,spacing:9pt)
  #display(33pt,[ROBOTS YOU CAN BUILD],color:white)
  #v(3mm)
  #intro[Three ways to give code a body, from a printed skeleton to a pair of eyes that seem to follow you.]
  #v(3mm)
  #pair([
    #label([01  /  Humanoid],color:clover,size:10pt)
    #v(1mm)
    #display(20pt,[POPPY],color:white)
    #v(2mm)
    Look at the spaces in this robot’s legs. You can see the joints, the cables and the structure that ties them together. Try to trace the load from one foot up to the hip.

    Poppy Humanoid is a research and education project with printed parts and 25 actuators. Its public repository includes assembly resources and a bill of materials. Count the actuators in that list before estimating what it takes to reproduce the build.

    Start small. Choose one joint, find the parts that surround it and sketch where the cable will bend. A good drawing includes the space a moving part will need.
    #v(2mm)
    #text(fill:clover,weight:700,source("poppy")[Project repository])
  ],[
    #picture("poppy",width:100%,height:145mm,fit:"cover")
  ],widths:(span(2),1fr))
  #v(2mm)
  #small[Poppy Humanoid   /   #photo-credit("poppy",color:white)]
]
#pagebreak(weak:true)
#leaf[
  #maker("02","SO-101",source("arm")[LeRobot assembly guide])
  #pair([
    #profile(arm:true)
    #caption("Concept",color:clover)[A follower reaches for a block.]
  ],[
    Imagine moving one arm by hand while a second arm copies it. The LeRobot SO-101 guide treats the two roles separately. The follower uses six motors with the same gearing. The leader uses a mix so that you can move it by hand while it supports its own weight.

    That difference is easy to miss in a photograph. Check the parts list for each role before collecting motors. Record the joint names and IDs as you go.
  ],widths:(58mm,1fr))
  #v(3.5mm)
  #maker("03","Reachy Mini",source("reachy")[Platform guides])
  #pair([
    What makes a movement look like a question? Try a small head tilt, a pause and a return to center. Change just the pause. Show the two sequences to a friend without telling them which one you prefer.

    The Reachy Mini documentation offers a wireless model, a USB-connected Lite model and a simulation route using MuJoCo. The last option lets you explore a gesture before choosing hardware.
  ],[
    #profile()
    #caption("Concept",color:clover)[A tabletop robot tilts its head.]
  ],widths:(1fr,58mm))
  #v(1fr)
  #rule(color:clover)
  #v(2mm)
  #label([Field notes   /   What would you record?],size:12pt,color:clover)
  #v(1.5mm)
  Keep a description of the starting pose, the motion you requested and what you observed. A short clip can show a hesitation that a final photograph hides. A simulator can reveal an awkward sequence, but a physical build adds cable tension, friction and weight. Tell other makers which version you tried.
  #v(2.5mm)
  #small[Public project profiles selected by Blit. The illustrations describe ideas and do not reproduce the machines. No interviews or submissions are implied.]
]
