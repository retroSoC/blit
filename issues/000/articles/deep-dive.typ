#import "../layout.typ": *
#let a = item("agent-harness")
#import ("/templates/sections/" + a.template + ".typ"): *
#let leaf = department.with(issue.id, a)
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
  #caption("01  /  CONCEPT",color:signal)[A proposal goes around the loop only when a decision calls for another attempt. A clean result or an exhausted budget should lead to a report.]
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
  #display(34pt,[WHO SETS THE RULES?])
  #v(3mm)
  #intro[Give the agent one editable file. Put the definition of success somewhere else. Then see whether a broken candidate can fool the test.]
  #v(4mm)
  #pair([
    #chapter("01","Write the contract")
    In this example, reset is active high and synchronous. An edge with reset asserted clears the counter and output. After release the LED must change on the fourth rising edge and toggle again on the eighth. Reset must also work in the middle of a cycle.

    That paragraph gives a reviewer something to challenge. Is an edge counted before or after reset is released? At what instant should the test sample the registers? Agree on those details before a tool starts generating alternatives.

    #chapter("02","Separate the files")
    The candidate is a Verilog module. The fixed testbench supplies a clock, drives reset and checks the result. A third piece of software chooses a parameter, launches the simulator and records the outcome.

    If a proposed patch changes both the module and the expected values, pause. There may be a legitimate reason to update both. It deserves a separate review of the requirement.
  ],[
    #chapter("03","Ask for a witness")
    A report that says “timing looks wrong” leaves a lot to reconstruct. A record that says the LED was low at edge four, when the test expected it high, gives a new attempt a concrete starting point.

    Capture the smallest input that reproduces the finding. Include the exact source revision, simulator version, parameter and command. Preserve the original failing run alongside the repair so a second person can try both.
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
#leaf[
  #display(35pt,[ONE EDGE TOO LATE])
  #v(3mm)
  #pair([
    #chapter("04","Make a known mistake")
    Start with the workshop module. In a temporary copy, replace the comparison that detects the last count. Leave everything else alone. The changed version should still compile because both expressions are valid Verilog.

    What was the largest value in the old counter? With a half-period of four, the first three edges leave counts of one, two and three. On the fourth edge the old value is three.
  ],[
    #band([Only the predicate changes])[
      #label([Original])
      #v(1mm)
      #code(data.original)
      #v(3mm)
      #label([Injected error])
      #v(1mm)
      #code(data.mutation)
    ]
    #v(2mm)
    The new expression misses the comparison. The counter increments to four. Only at the next edge could the faulty circuit see that four and toggle the LED.
  ])
  #v(3mm)
  #divergence
  #caption("02  /  prediction", color:navy)[Settled LED values after reset, HALF = 4. The shaded column is the first wrong value. Edge five is a prediction because the test stops at the mismatch.]
  #v(3mm)
  #chapter("05","Collect the counterexample")
  #code-panel(data.failures.join("\n"),title:[Icarus Verilog #data.iverilog   /   Extracts from three failed simulations])
  #v(2.5mm)
  #pair([
    Each row comes from a separate run. The parameter values were one, four and seven. Each run stopped at the first toggle it should have made. The test reports the actual count and LED followed by the expected pair.
  ],[
    The smallest case is particularly useful. For a half-period of one the LED should invert at every rising edge. A design that waits an extra edge fails immediately. Keep that case for the next round.
  ])
  #links("icarus","iv13")
]
#pagebreak(weak:true)
#leaf[
  #display(33pt,[WHAT A PASS LEAVES OPEN])
  #v(3mm)
  #set par(spacing:11pt,leading:6.8pt)
  #pair([
    #chapter("06","Compare two viewpoints")
    Our reference computes the LED from the edge number. It divides by the requested half-period and looks at the parity of the result. The hardware instead waits for a counter value and toggles a stored bit. These different expressions of the same intention help catch a shared counting mistake.

    The test also reads the internal count. That makes the failure easy to explain but ties the test to this implementation. A correct countdown design could present the same LED sequence while using entirely different register values.

    Decide whether internal state belongs in the specification. For an interface-only task, keep the LED check as the acceptance test and use the internal trace for diagnosis. For a register design exercise the count itself may be part of the assignment.
  ],[
    #chapter("07","Choose when to stop")
    A second run with the original comparison restores the expected behavior for the tested parameters. It says nothing about a missing clock constraint on a board. Nor does a short run exercise every possible reset sequence.

    Give an agent a finite number of attempts. Stop early if the same mismatch keeps returning. Ask for a human decision when two plausible interpretations of the contract produce different answers.

    A timeout and a compiler error need their own labels. Otherwise an assistant may try to fix the counter when the simulator never got far enough to observe an edge. Record exactly which stage produced the result.
  ])
  #v(4mm)
  #band([Replay both sides of the test])[
    From the repository root, run the normal lab first. Then run the probe to rebuild the Yosys counts and reproduce the three deliberate failures. You need Icarus Verilog and Yosys on PATH.
    #v(2mm)
    #code-panel("python scripts/check_examples.py 000\npython examples/blink/probe.py")
    #v(2mm)
    The probe succeeds only when the temporary variants fail in the expected way. It leaves the workshop source untouched.
  ]
  #v(1fr)
  #rule(color:navy)
  #v(1.2mm)
  #small[*Scope*   This example demonstrates the harness around a possible agent. It gives no performance estimate for any model, benchmark suite or fabricated device.]
]

#pagebreak(weak:true)
#leaf(night:true)[
  #set text(fill:white,size:10pt)
  #label([Replay   /   A controlled fault],color:signal,size:12pt)
  #v(3mm)
  #display(39pt,[FOUR THINGS TO SAVE],color:white)
  #v(3mm)
  #intro[A reviewer should be able to challenge the verdict without trusting the person or program that made the change.]
  #v(5mm)
  #let log(title,mark,words) = {
    rule(color:signal)
    v(2.5mm)
    grid(columns:(32mm,1fr),gutter:4mm,
      display(18pt,title,color:signal),[
        #text(font:mono,size:9pt,fill:white,mark)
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
  #display(35pt,[WHAT WOULD FOOL IT?])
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
  #band([Build the reference first],[
    Turn to page #page-ref("blink",offset:2) for the source and page #page-ref("blink",offset:4) for the repair exercise. Preserve the unedited output beside the first failure.
  ])
]
