// SPDX-License-Identifier: CC-BY-4.0
// Two optional pages for a locally expanded cover feature.
#pagebreak(weak: true)
#feature[
  #big("Anton",34pt,[REBUILD THE CROSSING])
  #v(3mm)
  #intro[Try a paper experiment. A transparent sheet for each layer makes the difference between geometry and visibility surprisingly easy to see.]
  #v(4mm)
  #pair([
    #subhead[01   /   Draw one level]
    Take two pieces of tracing paper. Draw a horizontal line on the first. Widen it into a strip with a ruler and put an A at the left end and a D at the right. Put a small alignment cross in each corner.

    Trace only the four corner marks onto the second sheet. Add two vertical strips ending at B and C. Match the corners again and mark X and Y on the table under the stack.
  ],[
    #subhead[02   /   Add the cut]
    On a third sheet draw one small square inside the overlap at Y. Number each sheet and give it a short name. Hand the stack to someone who has not seen the first drawing.

    Ask your partner to slide just the square sideways. Is it still inside both stripes? Draw a line around the places where the entire square fits. That small area tells you how much alignment matters.
  ])
  #v(5mm)
  #image(route,width:100%,alt:"Full reference drawing for the tracing exercise")
  #caption("Paper model")[Match all four corners to the original picture before testing your prediction. Only one square makes a connection here.]
  #v(4mm)
  #sidebar([A limit of the model])[
    Your drawing has no process scale. A fabricated contact has manufacturing constraints, including rules for how far metal extends beyond the cut. Check the technology documentation before using any dimension in a real layout.
  ]
]
#pagebreak(weak:true)
#feature[
  #big("Anton",34pt,[CHANGE ONE THING])
  #v(3mm)
  #intro[Choose a prediction, alter just one sheet and test the result. Keep the first drawing beside your revision.]
  #v(4mm)
  #pair(detail(540,"Crossing X"),detail(1060,"Crossing Y"))
  #caption("Reference")[Use the left window to locate X before drawing a second square. Keep the square on the right in place.]
  #v(4mm)
  #pair([
    #subhead[03   /   Join the groups]
    Make a second cut at X, with Y unchanged. Start at B and follow the turquoise strip until you reach X. The new square gives you a turn. Can you reach both ends of the gold line and then find your way back to C?

    Hold the two cut marks still. Lift the sheet carrying the horizontal strip. It is easy to see why a list of cut positions alone cannot tell you which terminals are connected.
  ],[
    #subhead[04   /   Challenge the model]
    Put all the sheets back in place. Now imagine a connection between B and C beyond the visible window. How would that change your very first prediction, when only Y had a cut?

    Under that new assumption A can reach B through Y and C. A view of the original window still looks exactly the same. Mark the added path with a different pencil so another person can tell which assumption you changed.
  ])
  #v(4mm)
  #panel([What to keep with a result])[
    Save a drawing of the layers, the rules for connecting them, the revision you used and the two terminals in question. State which parts of the circuit are outside the diagram. Those details let a second reader reconstruct your reasoning.
  ]
  #v(1fr)
  #rule()
  #v(1mm)
  #label([Also   /   Classroom]) #h(2mm) Trace a route on a different kind of grid on page #page-ref("classroom").
]
