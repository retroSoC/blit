#import "../layout.typ": *
#let a = item("agent-harness")
#import ("/templates/sections/" + a.template + ".typ"): *
#import "/templates/journal.typ": journal
#let leaf(body,night:false)=journal("deep",a.section,[Verification   /   Controlled fault],body,fill:if night {rgb("#101628")}else{rgb("#f6f3ee")},dark:night,tint:if night {rgb("#7bf1ef")}else{rgb("#a4212d")})
#let chapter(n,title) = {
  label([#n   /   #title],color:rgb("#a4212d"),size:13pt)
  v(1.7mm)
}
#import "../assets/deep-dive/loop.typ": pipeline,divergence
#let data = json("../assets/tools/bench.json")
#let fault-source = read("/" + a.program).split("\n").find(s=>s.contains("good, late ="))
#assert(fault-source != none and fault-source.contains(data.original) and fault-source.contains(data.mutation),
  message:"Re-run the mutation probe before quoting its output.")
#leaf(night:true)[
  #bookmark(a)
  #set text(fill:white,size:10pt)
  #display(33pt,[HOW AN RTL VERIFICATION],color:white)
  #v(1.5mm)
  #display(32pt,[HARNESS CATCHES A BUG],color:signal)
  #v(4mm)
  #intro[A divider can compile, run and blink at the wrong rate. What should an automated assistant be allowed to call a success?]
  #v(4mm)
  #pipeline
  #caption("01  /  CONCEPT",color:signal)[Follow one proposed edit around the loop. Retry only if the verdict permits it. Report a clean result or an exhausted budget.]
  #v(3mm)
  #pair([
    You ask a coding agent to make a light change state every four rising edges. It writes a counter, chooses a comparison and runs a compiler. The process returns zero. Does the light change on time?

    To see why the question survives a clean compile, consider a counter that starts at zero and advances through four before it resets.
  ],[
    The circuit is legal. It even repeats perfectly. The trouble is hidden in the word *through*. A counter that visits zero through four has five states.

    An agent needs a way to receive that observation in a form it can act on. The surrounding program that prepares the files, runs the checks and collects the evidence is its harness.
  ])
  #v(1fr)
  #author-bio(a)
]
#pagebreak(weak:true)
#leaf[
  #big("Anton",31pt,[WHO SETS THE RULES?],color:navy)
  #v(3mm)
  #intro[Give the agent one editable file. Put the definition of success somewhere else. Then see whether a broken candidate can fool the test.]
  #v(4mm)
  #block(width:frame,fill:navy,inset:3.4mm)[
    #label([Contract   /   HALF = 4],color:signal)
    #h(1fr)#text(font:mono,size:9.2pt,fill:white)[RESET   0     EDGE 4   1     EDGE 8   0]
  ]
  #v(4mm)
  #pair([
    #chapter("01","Write the contract")
    The active-high reset is synchronous. A rising edge with reset high clears both registers, even in the middle of a cycle. Count from the first rising edge after release.

    Decide exactly when to sample the registers before a tool starts generating alternatives.

    #chapter("02","Separate the files")
    The candidate module is editable. A fixed testbench drives clock and reset and checks the result. A script sets the parameter, starts simulation and records the outcome.

    If a patch also changes the expected result, review that requirement separately.
  ],[
    #chapter("03","Ask for a witness")
    “Timing looks wrong” gives you little to investigate. “LED low at edge four, expected high” identifies the first mismatch.

    Save the smallest failing input, source revision, simulator version, parameter and command. Keep the failed run and the repair so a second person can try both.
    #v(2mm)
    #band([What belongs in the harness?])[
      *Stable inputs* include the interface, reset sequence, expected behavior and test cases.

      *Editable work* is the candidate design and a short explanation of the proposed change.

      *Recorded outputs* include diagnostics, exit status and a trace for the first disagreement.
    ]
  ])
  #v(5mm)
  #strip([A question for the reviewer], [The boundary of a test],fill:navy)
  #v(2.2mm)
  #pair([
    Ask which part of the task the agent can change. In a software repository the surrounding tools may include a linter and a build. A design harness also needs a notion of simulated time.
  ],[
    An evaluation suite such as VerilogEval supplies a set of problems. Before comparing any two published scores, check the task version, allowed attempts and definition of a pass.
  ])
  #v(1fr)
  #rule(color:navy)
  #v(2mm)
  #small[*Further reading*   #ref("harness")   /   #ref("eval")  #h(1mm) The diagram is Blit’s teaching model. We used a controlled edit for this experiment. No language model was evaluated.]
]
#pagebreak(weak:true)
#import "/templates/pilot.typ": *
#let midnight=rgb("#101628")
#let ice=rgb("#7bf1ef")
#let fault=rgb("#ff786f")
#let quiet=rgb("#c4d7ed")
#let verdict-red=rgb("#a4212d")
#plate(midnight,[
  #mark(11,10,ice,[DEEP DIVE  /  04     CONTROLLED EDIT])
  #mark(131,10,quiet,[HALF = 4])
  #banner(10.4,22,96,50pt,white,[ONE EDGE])
  #banner(10.4,42,96,50pt,white,[TOO LATE])
  #banner(113,21,44,101pt,fault,[04])
  #mark(113,55,fault,[FIRST BAD EDGE])
  #words(11,65,145,15,11.3pt,quiet,[In a temporary copy of the Workshop divider, change only the test for the last count. Both versions compile. Watch what happens when the old count reaches three.])
  #pen(11,82,157,82,quiet)
  #for (k,row) in (("ORIGINAL",data.original,ice),("INJECTED ERROR",data.mutation,fault)).enumerate() {
    let x=11+k*77
    mark(x,86,row.last(),row.first())
    mark(x,93,white,row.at(1),sz:12pt)
  }
  #let ticks=(1,2,3,4,5)
  #slab(107,103,23,42,fault)
  #slab(130,103,19,42,rgb("#253246"))
  #put(120,98,38,align(center,slug([PREDICTION],ice,sz:7.9pt)))
  #for (k,s) in ("RISING EDGE","EXPECTED LED","LATE LED").enumerate(){
    mark(11,108+k*13,if k==0 {quiet} else if k==1 {ice}else{fault},s,sz:10pt)
    for i in ticks {
      let value=if k==0 {i}else{if i>=3+k {1}else{0}}
      let x=35.5+i*20
      put(x - 7,106.8+k*13,20,align(center,display(17pt,str(value),color:if i==4 {midnight}else if i==5 {quiet}else{white})))
    }
    if k!=2 {pen(11,115+k*13,157,115+k*13,rgb("#566079"))}
  }
  #words(11,148,145,11,9.45pt,quiet,[*FIG. 02*  /  Values after reset. The run stops at the mismatch on edge 4. Both values in the shaded fifth column are predictions.])
  #words(11,160,146,18,11pt,white,[The count climbs through 1, 2 and 3. At edge 4 the original clears the count and flips the LED. The edit increments to 4 and leaves the LED low. It would see 4 and flip only on the next edge.])
  #mark(11,180,fault,[05  /  FIRST FAILURES     ICARUS VERILOG  #data.iverilog])
  #for (k,row) in data.failures.enumerate() {
    mark(11,188+k*6,ice,[HALF = #((1,4,7).at(k))],sz:9.5pt)
    mark(36,188+k*6,white,row,sz:9.5pt)
  }
  #words(11,209,146,16,10.4pt,quiet,[Each run missed its first toggle. Read count and LED, then the expected pair. Keep HALF = 1 in the next round. It demands a flip on every active edge and exposes the delay immediately.])
  #put(11,228,146,[#set text(fill:ice);#slug([SOURCES],quiet) #h(2mm) #for id in ("icarus","iv13") { let item=issue.sources.find(s=>s.id==id); link(item.url,text(fill:ice,weight:650,size:9pt,underline(offset:1.7pt,item.title))); h(3mm) }])
  #folio-line(true,[DEEP DIVE    /    FAILURE TRACE],quiet,ice)
])
#pagebreak(weak:true)
#plate(rgb("#f6f3ee"),[
  #mark(11,10,verdict-red,[DEEP DIVE  /  06     THE VERDICT])
  #banner(10.4,21,146,41pt,midnight,[PASS, WITH LIMITS])
  #words(11,41,144,24,14pt,midnight,[Restoring the original comparison puts the LED back on time for the three tested settings. A short simulation cannot cover every reset sequence or catch a missing board clock constraint.],wt:600)
  #pen(11,66,157,66,verdict-red,t:1.4pt)
  #for (k,n) in (
    ("Two ways to count",[The reference divides the edge number by the half-period and checks the parity of the quotient. The hardware waits for a counter value and toggles a stored bit. Independent methods make a shared counting error less likely.]),
    ("What counts as correct?",[Checking the internal count helps explain the failure but binds the test to this implementation. A countdown divider could give the same LED sequence. For an interface task, judge the LED and keep the trace for diagnosis. A register exercise may require the count too.]),
    ("When to stop",[Limit the agent’s attempts. Stop early if the same mismatch recurs. Ask a person to settle competing interpretations of the contract. Record the stage that failed. A timeout or a compiler error calls for its own label. The simulator might never have seen an edge.])
  ).enumerate() {
    let y=(72,100,133).at(k)
    if k==2 {mark(11,y,verdict-red,[07 / RETRIES]);y+=6}
    let right=(72,100,133).at(k)
    words(11,y,39,22,13.5pt,verdict-red,n.first(),wt:750)
    words(55,right,102,if k==0 {26} else {32},10.6pt,midnight,n.last())
    if k!=2 {pen(11,(95,128).at(k),157,(95,128).at(k),rgb("#bdc0bf"))}
  }
  #slab(0,170,168,47,midnight)
  #pen(11,190.5,157,190.5,ice,t:.45pt)
  #mark(11,175,ice,[REPLAY    /    ICARUS VERILOG + YOSYS ON PATH])
  #words(11,182,145,10,10pt,white,[From the repository root, run the lab first. Then rebuild the Yosys counts and reproduce the three deliberate failures.])
  #mark(11,194,white,"python scripts/check_examples.py 000",sz:10pt)
  #mark(11,200,white,"python examples/blink/probe.py",sz:10pt)
  #words(11,208,146,6,9pt,ice,[The probe passes only for the expected failures. It leaves the workshop module untouched.])
  #words(11,222,145,12,9.6pt,midnight,[*Scope*   We tested the harness around a possible agent. These results give no performance estimate for a model, a benchmark suite or a fabricated device.])
  #folio-line(false,[DEEP DIVE    /    VERIFICATION],midnight,verdict-red)
])
#pagebreak(weak:true)
#leaf(night:true)[
  #set text(fill:white,size:10pt)
  #label([Replay   /   A controlled fault],color:signal,size:12pt)
  #v(3mm)
  #big("Anton",33pt,[FOUR THINGS TO SAVE],color:white)
  #v(3mm)
  #intro[A reviewer should be able to challenge the verdict without trusting the person or program that made the change.]
  #v(5mm)
  #let log(title,mark,words) = {
    rule(color:ice)
    v(2.5mm)
    grid(columns:(32mm,1fr),gutter:4mm,
      display(18pt,title,color:ice),[
        #text(font:mono,size:9pt,fill:if title==[TEST] {fault}else{ice},mark)
        #v(2mm)
        #words
      ])
    v(7mm)
  }
  #log([TASK],[HALF = 4   /   first high on edge 4],[
    Count active rising edges after a sampled reset. Keep a record of the reset sequence and when the testbench reads the outputs. Keep the stimulus identical between builds.
  ])
  #log([PATCH],fault-source.trim(),[
    The probe copies the divider to a temporary directory and changes one predicate. The original file and the reference test never change. This is a deliberately injected fault.
  ])
  #log([TEST],data.failures.at(1),[
    Icarus runs the edited design against the same reference. Save the parameter and the complete first mismatch. A compiler error would have stopped us before any edge could provide this evidence.
  ])
  #log([VERDICT],[Reject edit   /   restore baseline],[
    Run the published source again with the same clock and parameter. The normal lab must pass independently. Then vary the parameter. A fix tailored to edge four might still fail with one or seven.
  ])
  #v(1fr)
  #label([Test record   /   Blit Editorial Team],color:signal)
  #v(1.5mm)
  #small[This replay uses deterministic source mutation and simulation. No model made the edit. Use it as a test for a future agent integration.]
]
#pagebreak(weak:true)
#leaf[
  #big("Anton",32pt,[WHAT WOULD FOOL IT?],color:navy)
  #v(3mm)
  #intro[Try reviewing the testbench as if it were the only part of the design that might be wrong.]
  #v(5mm)
  #chapter("08","Find the observation point")
  #let bench = read("/"+item("blink").example.testbench).split("\n")
  #let n = bench.position(line=>line.contains("task check"))
  #code-panel(bench.slice(n,n+9).map(line=>line.slice(4)).join("\n"),title:[Excerpt from the fixed SystemVerilog bench])
  #v(4mm)
  #pair([
    #chapter("09","Change a premise")
    Read a register before the simulator has applied its scheduled update. The result can look like a one-cycle failure even if the counter is correct. That is why the bench waits after the rising edge. A different time unit or a much shorter clock would call for another sampling review.

    The bench also examines the internal count. Ask which parts of its verdict should survive if someone substitutes a countdown implementation.
  ],[
    #chapter("10","Keep a second test")
    A loop can overfit a short test without solving the task. Save at least one input that exercises a different behavior. For this divider try asserting reset when the output is already high. The ordinary lab includes precisely that case.

    A clean result still belongs to the tests you ran. An engineer must decide whether the interface covers reset, startup, parameter range and the failure behavior that matters on the board.
  ])
  #v(1fr)
  #block(width:frame,inset:3.2mm,fill:navy)[
    #label([Sample order   /   Published testbench],color:signal)
    #v(2.7mm)
    #grid(columns:(1fr,1fr,1fr),gutter:3mm,
      text(fill:white)[*1*   Rising edge],
      text(fill:white)[*2*   Wait 1 ns],
      text(fill:white)[*3*   Check output])
  ]
  #v(3mm)
  #band([Build the reference first],[
    Compare the divider on page #page-ref("blink",offset:2) and the repair exercise on page #page-ref("blink",offset:4). Keep the original result beside the first failure.
  ])
]
