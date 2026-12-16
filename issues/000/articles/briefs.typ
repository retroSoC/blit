#import "../layout.typ": *
#let a = item("briefs")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
#import "../assets/briefs/symbols.typ": stamp
#leaf[
  #set par(leading:6.65pt,spacing:9pt)
  #opener(a)
  #v(3mm)
  #dated([04 MAR 2026],[OpenTitan   /   From source to silicon])
  #pair([
    #display(23pt,[AN OPEN CHIP IN A CHROMEBOOK])
    #v(2mm)
    Google announced that OpenTitan had entered production and was shipping in Chromebooks. The project brings a hardware root of trust into a machine you might use at school.

    A root of trust gives the rest of the system a starting point for decisions such as which software may run. What makes this story unusual is the public trail from an architectural specification to hardware descriptions and verification material.
  ],[
    #picture("laptop",width:100%,height:49.5mm)
    #caption("CONCEPT",color:red)[An open design reaches a laptop. This illustration shows no particular board or chip layout.]
    #v(1.5mm)
    #ref("ship")
  ])
  #v(2mm)
  #text(weight:700)[Read the announcement with a notebook open.] Separate what was shipping from what the team planned to deploy next. A date and a product name make a much stronger entry than a promise about a future platform.
  #v(3.5mm)
  #pair(
    bulletin("07 MAY 2026","One door into RISC-V",ref("specs"))[
      RISC-V International announced a central library for ratified specifications. This is useful when two documents with similar names turn up in a search and you have to decide which one belongs on your desk.

      Start with the library, find the extension your code needs and write down the document version. A compiler flag names a feature. The specification tells you what a conforming implementation must do.
    ],
    bulletin("14 JUL 2026","A look at the next design",ref("roadmap"))[
      LowRISC published a roadmap for Earl Grey 2. The proposed changes include CHERI capabilities and more support for post-quantum cryptography.

      Put the roadmap beside the production announcement. Mark one feature that is planned for the next generation. When you read the project’s development branch later, check which generation the page describes before attributing that feature to a board.
    ])
]
#pagebreak(weak: true)
#leaf[
  #set par(leading:6.5pt,spacing:8pt)
  #display(43pt,[KEEP THE VERSION])
  #v(2mm)
  #intro[Three stops in the archives. Save the exact document, release or tool build that gave you an answer.]
  #v(4mm)
  #grid(columns: (1fr,1fr,1fr),gutter:gutter,row-gutter:2mm,
    ..range(1,4).map(i=>stamp(i,red)),
    bulletin("11 DEC 2026","Two ISA volumes",ref("iso"))[
      RISC-V International reported the ratification of two architecture manuals as international standards.

      Volume I covers the unprivileged architecture. Start there for the behavior of an ordinary arithmetic instruction. Volume II is the companion for privileged operations.

      The announcement identifies them as ISO/IEC 26791-1 and 26791-2. Keep the volume number in your notes. It can save someone else a long detour.
    ],
    bulletin("08 OCT 2025","A synthesis snapshot",ref("yv"))[
      The Yosys project published version 0.58. That release also supplies a useful reference point for the tiny circuit we examine later in this issue.

      We asked the tool to translate a clocked process and simplify it. A single addition in the source survives as an identifiable operation.

      Try looking for that same operation after technology mapping. Its name and the number of cells may both change.
    ],
    bulletin("02 MAR 2026","Time for a rerun",ref("iv13"))[
      Icarus Verilog published stable version 13.0. A simulator update is a good excuse to recover an older test, read its checks and see whether it still runs.

      Our lab uses a small counter. A useful test distinguishes a late transition from a missing one, even when both look steady to your eye.

      Save the compiler and runtime versions with the command and the expected outcome.
    ])
  #v(1fr)
  #block(width:100%, fill:rgb("#fce9e4"), inset:4mm)[
    #subhead([A reader’s filing system], color:red)
    #pair([
      *For news*, keep the announcement date and the organization’s own link. Separate a product that shipped from a target on a roadmap.
    ],[
      *For an experiment*, keep the source and the environment together. Compare the tool notes on page #page-ref("tools",offset:1) with the lab trace on page #page-ref("blink",offset:3).
    ])
  ]
]
