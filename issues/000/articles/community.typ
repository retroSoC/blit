#import "../layout.typ": *
#let a = item("community")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "/templates/journal.typ": journal
#let leaf(body)=journal("maker",a.section,[Build log    /    Robots],fill:rgb("#102820"),tint:clover,dark:true,[
  #set text(fill:white)
  #body
])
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
  #block(height:94mm)[
    #place(top+left,dx:-9mm,block(width:154mm,fill:rgb("#cee5de"),inset:(y:2mm),picture("ecos-robot",width:154mm)))
  ]
  #robot-line
  #v(3mm)
  #big("Bungee",38pt,[A FACE IN PIXELS],color:clover)
  #v(3mm)
  #intro[The little machine on our cover has a face made of light. How few marks does it take to change its expression?]
  #v(3.4mm)
  #pair([
    #label([The face in the photograph],color:clover,size:11pt)
    #v(2mm)
    Hide the eyes. Does the mouth still look happy? Now cover the mouth. A few strokes change the expression without moving a joint.
  ],[
    #label([Our build],color:clover,size:11pt)
    #v(2mm)
    The ECOS photo inspired these three expressions. Run our grid animation in a terminal. We haven’t loaded these frames onto the robot.
  ])
  #v(3.1mm)
  #grid(columns:(1fr,1fr,1fr),gutter:2mm,..("happy","blink","curious").map(k=>align(center,face(k,38mm))))
  #v(1fr)
  #author-bio(a)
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
      Look for the angled strokes above the cheeks. How much of the dark window does the face use? The display board has holes near its corners. A bezel, a mounting screw or a ribbon cable can steal the space a drawing program treats as available.

      The photograph gives us a viewing angle. The actual pixel count, controller and initialization sequence need the module record.
    ],

    [
      #label([On the upper deck],color:clover,size:12pt)
      #v(2mm)
      Follow the loops of wire below the stack of boards. Some components disappear behind connectors. Draw the path a cable would need if you removed the top board for service. Leave clearance for the plug as well as the wire.
    ],
    detail-window("ecos-robot",(.25,.035),66mm,50mm,220mm),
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
    #display(32pt,[192 BYTES],color:clover)
    #v(3mm)
    #label([48 × 32    /    1 BIT PER PIXEL],color:white)
    #v(4mm)
    Eight pixels share a byte. One row takes six bytes. Multiply by 32 rows for the whole face.

  ])
  #v(2mm)
  #let bits=frame.frames.happy.at(10)
  #label([Row 10    /    Six bytes],color:clover) #h(1fr)#label([MSB first   ·   Column 11 in yellow],color:white)
  #v(2mm)
  #grid(columns:(1fr,)*6,gutter:1.4mm,..range(6).map(n=>block[
    #let tile=bits.slice(n*8,n*8+8)
    #grid(columns:(1fr,)*8,gutter:.22mm,..tile.clusters().enumerate().map(((i,t))=>rect(width:100%,height:5.8mm,inset:0pt,fill:if i+8*n==11 {gold}else if t=="1" {clover}else{rgb("#305347")},align(center+horizon,text(font:mono,size:9pt,fill:if t=="1" or i+8*n==11 {night}else{white},t)))))
    #v(1mm)
    #align(center,text(font:mono,size:8.6pt,fill:if n==1 {gold}else{clover},[BYTE #(n+60)]))
  ]))
  #v(3mm)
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
  #v(1.5mm)
  #small[The face and each thumbnail in this story are drawn directly from the example’s output. Green is our preview color.]
]
#pagebreak(weak:true)
#leaf[
  #maker("03","Time the blink",[Desktop preview])
  #intro[One expression can feel quite different when you change only the time it stays on screen.]
  #v(4mm)
  #let duration=frame.timeline.map(pair=>pair.last()).sum()
  #grid(columns:(1fr,)*4,gutter:2mm,..frame.timeline.enumerate().map(((n,f))=>[
    #face(f.first(),32.5mm,shade:if n==3 {gold} else {clover})
    #v(2mm)
    #display(13.4pt,[#f.last() ms],color:if n==3 {gold}else{clover})
    #v(1.5mm)
    #label([#(n+1)   /   #f.first()],color:white)
  ]))
  #v(5mm)
  #grid(columns:frame.timeline.map(t=>t.last()*1fr),..frame.timeline.enumerate().map(((i,t))=>block(width:100%,fill:(clover,white,rgb("#88bad1"),gold).at(i),inset:(y:3mm),align(center,display(12pt,str(i+1),color:night)))))
  #v(2mm)
  #label([0 ms],color:white) #h(1fr)#label([Requested duration  /  #duration ms],color:clover)
  #v(6mm)
  #grid(columns:(66mm,1fr),gutter:4mm,face(frame.timeline.at(1).first(),66mm),[
    #big("Kalam",19pt,[Hold that blink.],weight:700,color:gold)
    #v(2mm)
    Which frame gets the shortest time on screen? Compare the equal-size pictures with the four intervals below them. The white strip gives the blink its share of the sequence.
  ])
  #v(5mm)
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
  #big("Bungee",26pt,[ROBOTS YOU CAN BUILD],color:clover)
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
