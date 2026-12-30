#import "style.typ": *
#let stop(i,name,status,subtitle,body) = {
  let shade = if i==2 {violet} else {brass}
  rule(color:shade,weight:1.25pt)
  v(2.7mm)
  grid(columns:(46mm,1fr),gutter:5mm,[
    #portrait(i,46mm)
    #v(2mm)
    #block(width:46mm,inset:(x:2mm,y:1.6mm),fill:shade,text(font:mono,size:8.6pt,fill:white,status))
  ],[
    #display(29pt,name,color:shade)
    #v(1.8mm)
    #display(13pt,subtitle,color:charcoal)
    #v(2.4mm)
    #body
  ])
}
#sheet-r(33,[05   /   Future directions],fill:wheat,reading:("publications/datasheets/tiny/r1-roadmap.json",[R1 plan]), credits=>[
  #chapter-mark(32)[#deck([Beyond the embedded edge],size:32pt)]
  #v(3mm)
  #intro[The four portraits on these pages come from the family chart. Use them to compare design briefs. None has a runnable profile in this snapshot.]
  #v(1fr)
  #stop(2,[STD],[ROADMAP],[Graphical Linux for industrial systems],[
    On a factory panel, a slow animation looks bad. A late control action can matter much more. STD proposes keeping the panel software, time-sensitive work and system management on separate cores.

    Its targets include a graphical Linux environment, a 1080p60 display and a DDR memory system. The design question is how to protect control traffic during a full-screen redraw. A useful demonstration would log response times while the interface is at its busiest.
  ])
  #v(1fr)
  #stop(3,[PRO],[CONCEPT],[Computing for creative workloads],[
    Imagine dragging an edit point while a video preview plays. The timeline feels responsive only if the editor, codec and graphics path can share memory without starving one another.

    PRO pairs the idea of four coherent RV64 application cores with a separate manager. The media plan includes hardware video processing. To evaluate the idea, time a seek from the instant the editor requests it until the first correct frame appears. Then repeat while exporting another clip.
  ])
  #v(1fr)
  #note[The family positioning document groups PRO among future targets. The dated R1 chart uses the more specific Concept label, which we follow here. #credits]
])
#sheet-r(34,[Future directions   /   Professional Compute],metal:true,reading:("publications/datasheets/tiny/r1-specifications.json",[R1 concept targets]), credits=>[
  #deck([How big is the working set?],size:31pt)
  #v(3mm)
  #intro[One way to choose a machine is to watch what it has to throw away and fetch again. That can matter more than the number of cores.]
  #v(1fr)
  #stop(4,[MAX],[CONCEPT],[Graphics and AI at scale],[
    A scene artist changes the lighting and requests another preview. The geometry and textures hardly change. If they stay close to the processors, the machine can spend the next pass computing new light instead of fetching the same surfaces again.

    MAX proposes more graphics resources and a large unified memory pool. An AI researcher might ask the same question about repeatedly used weights. For either workload, count the bytes crossing the memory interface between successive passes.
  ])
  #v(1fr)
  #stop(5,[ULTRA],[CONCEPT],[The workstation ambition],[
    A simulation must keep track of the current state, the next state and often a history of intermediate results. Doubling the resolution in all three dimensions multiplies the number of cells by eight before you add a single extra variable.

    ULTRA pushes the memory target to 512 GB. A large model or a simulation could put that capacity to work. First account for temporary buffers and software overhead. The proposed limit says nothing about how fast a particular solver will converge.
  ])
  #v(1fr)
  #note[Compare #tag(6)[compute], #tag(12)[memory], #tag(30)[media] and #tag(32)[interfaces]. Figures are design targets where specified, without measured performance claims. #credits]
])
