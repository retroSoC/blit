#import "../layout.typ": *
#let a = item("community")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/community/motion.typ": profile
#leaf[
  #set par(leading:6.6pt,spacing:9pt)
  #opener(a)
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
