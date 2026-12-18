#import "../layout.typ": *
#let a = item("briefs")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#let dateline(id) = {
  let t = issue.sources.find(x=>x.id==id).date.split("-")
  upper(datetime(year:int(t.first()),month:int(t.at(1)),day:int(t.last())).display("[day] [month repr:short] [year]"))
}
#leaf[
  #bookmark(a)
  #opener(a)
  #v(3mm)
  #dated(dateline("iso"),[RISC-V International   /   Standards])
  #display(28pt,[TWO MANUALS, ONE MILESTONE])
  #v(3mm)
  #block(fill:rgb("#181619"),width:100%,inset:5mm)[
    #label([RISC-V   /   ISO and IEC],color:white,size:11pt)
    #v(4mm)
    #pair([
      #big("Anton",38pt,[26791-1],color:rgb("#ff6666"))
      #v(2mm)
      #label([Volume I   /   Unprivileged],color:white)
    ],[
      #big("Anton",38pt,[26791-2],color:white)
      #v(2mm)
      #label([Volume II   /   Privileged],color:white)
    ])
  ]
  #v(4mm)
  #pair([
    RISC-V International reported that ISO/IEC JTC 1 had ratified the two architecture manuals as international standards. At announcement time the organization described publication of the numbered documents as the next step.

    What does that mean at a workbench? If an instruction in your program surprises you, you now have two very different places to look.
  ],[
    Start with Volume I for an integer operation. Turn to Volume II when the question is about a trap or a change in privilege. The exact extensions implemented by a particular chip still matter.

    Save the manual revision and a line of disassembly with your question. Another reader can then compare the same instruction against the same rules.
    #v(2mm)
    #ref("iso")
  ])
  #v(4mm)
  #pair(
    bulletin(dateline("news-ihp-open-pdk"),"A new PDK snapshot",ref("news-ihp-open-pdk"))[
      IHP published version 0.4.0 of its open process design kit. Its changelog separates changes to models, verification and integration.

      If a layout check changes its verdict, keep a copy of both rule versions. Replaying an unchanged layout against each one can isolate the effect of the update.
    ],
    bulletin(dateline("ship"),"Year in review",ref("ship"))[
      Google reported that production OpenTitan silicon was shipping in Chromebooks. A root of trust helps a device decide which software it can run.

      Follow the trail from a shipping announcement to a hardware description. When the project discusses a future generation, check the name before carrying its features back to that laptop.
    ])
  #v(1fr)
  #rule(color:red)
  #v(2mm)
  #small[*At the news desk*   /   Check a standard against its issuing body, a toolkit against its tag and a shipping claim against the product announcement. Those three records answer different questions.]
]
#pagebreak(weak:true)
#leaf[
  #display(42pt,[WHAT CHANGED?])
  #v(3mm)
  #intro[Three new version numbers. Three different reasons to keep the old command line with your lab notes.]
  #v(5mm)
  #grid(columns:(1fr,1fr,1fr),gutter:4mm,
    ..("0.72","3.1.0rc1","0.7.1").map(n=>big("Anton",29pt,n,color:red)),
    bulletin(dateline("news-yosys"),"Yosys",ref("news-yosys"))[
      The new release adds a formal option to the preparation pass. It also introduces a pass for translating a particular kind of decoded multiplexer into a binary multiplexer.

      Try reading the cell list before and after an optimization. If a familiar name vanishes, look at its inputs and outputs before declaring that the function disappeared.

      A version in a release note can differ from the tool inside a complete design flow. Our layout story records the actual build.
    ],
    bulletin(dateline("news-librelane"),"LibreLane",ref("news-librelane"))[
      The first release candidate for 3.1.0 includes changes to the static timing reports, including a maximum clock frequency report.

      A release candidate gives you an opportunity to test a change before adopting it. Take one design, keep its clock and libraries fixed and compare the underlying path reports.

      If the summaries disagree, start with the endpoints and the analysis conditions. A different report format can hide an unchanged circuit.
    ],
    bulletin(dateline("news-lerobot"),"LeRobot",ref("news-lerobot"))[
      Version 0.7.1 changes tracking defaults for signed-in users. Its notes explain how to keep runs local and how to turn tracking off. Certain model integrations also require explicit consent for custom code.

      Before recording a demonstration, check where logs go and what the camera can see. A dataset can include more than the arm and the part it was trying to pick up.

      For our pixel project a terminal and a few bytes of memory are enough.
    ])
  #v(1fr)
  #block(width:100%,fill:rgb("#fce9e4"),inset:4mm)[
    #subhead([Take one claim apart],color:red)
    #pair([
      #strong[For a release]   /   Follow its date to the actual tag. Save the relevant change and a small input that should exercise it.
    ],[
      #strong[For a result]   /   Compare the mapped logic on page #page-ref("tools",offset:1) with the simulation on page #page-ref("blink",offset:3). Look for the same output.
    ])
  ]
  #v(3mm)
  #small[Reporting cutoff   /   #issue.editorial.news_as_of. These items describe the named releases and announcements.]
]
