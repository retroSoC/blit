#import "style.typ": *
#sheet-r(35,[06   /   First build],beside:("board-minimum",),reading:("docs/development-environment.md",[Linux host setup]))[
  #chapter-mark(34)[#deck([Start building with retroSoC],size:30pt)]
  #v(2.5mm)
  #intro[You can learn a lot about a board before you own one. Make your first experiment small enough to explain in a bug report.]
  #v(2mm)
  #pic("board-minimum")
  #note[#fig("board-minimum")#h(1.3mm)Minimum TINY connection example. Find the clock, supervisor, boot memory and debug port. The diagram leaves final power, strap and passive values for board review.]
  #v(3mm)
  #pair([
    #signpost([Choose TINY])
    Start here to follow an interrupt into firmware, investigate a pin assignment or fit a buffer into SRAM. The example opposite selects IHP130 compatibility explicitly so that you can follow the Tiny quick start in the project README.
  ],[
    #signpost([Choose MINI])
    Start here to explore what happens when a second processor needs memory. First reproduce a small management firmware simulation. The HP Linux path needs its own profile, bundle and verification steps. Budget for a substantially longer run.
  ])
  #v(1fr)
  #rule(color:violet)
  #v(2mm)
  #small[*Read before running*   /   #doc("README.md")[Quick start]   ·   #doc("configs/README.md")[Profiles]   ·   #doc("publications/README.md")[Datasheets]   ·   #doc("docs/hp-rv64-validation.md")[HP validation]]
]
#sheet-r(36,[First build   /   Source notebook],fill:mist,reading:("CONTRIBUTING.md",[Contribute upstream]))[
  #deck[Keep the first log]
  #v(3mm)
  #intro(size:12.5pt)[Use the project’s Linux x86-64 environment. These are reader instructions, checked against the pinned sources. We did not run the simulations for this article.]
  #v(3mm)
  #signpost([01   /   Get the source])
  #code-panel("git clone " + repo + ".git\ncd retroSoC\ngit checkout --detach " + supplement.commit)
  #v(2mm)
  Follow the #doc("docs/development-environment.md",strong[environment guide]) to activate the locked tools. Allow network access for setup. From the project root, run only the block for your chosen profile.
  #v(3mm)
  #signpost([02A   /   TINY   /   IHP130])
  #code-panel("make CONFIG=configs/ci/ihp130-tiny.mk setup\nmake CONFIG=configs/ci/ihp130-tiny.mk doctor\nmake CONFIG=configs/ci/ihp130-tiny.mk firmware sim")
  #v(3mm)
  #signpost([02B   /   MINI   /   IHP130   /   Icarus Verilog])
  #code-panel("make CONFIG=configs/ci/ihp130.mk SIMU=IVERILOG setup\nmake CONFIG=configs/ci/ihp130.mk SIMU=IVERILOG doctor\nmake CONFIG=configs/ci/ihp130.mk SIMU=IVERILOG firmware sim")
  #v(3mm)
  #pair([
    #signpost([03   /   Read the verdict])
    Keep #code[firmware sim] together so the executable and simulation use one build variant. Save the profile, tool versions, exit status and terminal verdict. A friendly UART greeting alone cannot establish success.
  ],[
    #signpost([04   /   Share one finding])
    Explore the #doc("crt/README.md",strong[SDK]), #doc("app/README.md",strong[applications]) and #doc("app/ports/linux/README.md",strong[HP software]). Compare one driver with its manual entry. If they differ, report the exact register, expected behavior and a small reproduction. Link the revision you tested.
  ])
  #v(1fr)
  #rule(color:violet)
  #v(2mm)
  #small[Figures by retroSoC / ECOS Team, used with permission. See #doc("LICENSE")[*License*], #doc("NOTICE")[*Notice*] and #doc("ATTRIBUTIONS.md")[*Attributions*] at #code(supplement.commit.slice(0,8)). Manuals RS-TINY-DS 0.2 and RS-MINI-DS 0.5 are drafts. Source links and figure numbers are clickable throughout.]
]
