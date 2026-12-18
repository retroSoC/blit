#import "style.typ": *

#chart(14,"r1-spec-compute",[Choosing the right compute engine])[
  #signpost([Give every core a job])
  A camera doorbell sleeps most of the time. When someone presses the switch, it has to capture an image and ring the bell. Add a network service that keeps a searchable archive. Which task justifies a second CPU?

  TINY has one Hazard3. It can receive an interrupt while hardware moves the pixels. MINI can leave control work on Hazard3 and run an application on the 64-bit OpenC906. The software sees two very different machines.

  STD would put Linux, real-time work and management on three cores. That division is a roadmap target. A reader choosing hardware for a class can start with the first two columns.

  #v(2mm)
  #signpost([Count the right things])
  MINI’s INT8 engine has 64 dense and eight depthwise multiply-accumulate lanes. Those are resources for different shapes of work. An idle lane contributes nothing. To predict a frame rate you still need a clock, a schedule and the cost of feeding each tile.

  #v(2mm)
  #signpost([One more question])
  What if the archive is on a remote server? A smaller device might handle acquisition and leave the searchable index elsewhere. Moving a software boundary can change your choice of processor without changing a single pixel.
]
#chart(15,"r1-spec-compute",[A big number needs a workload], pro:true)[
  #signpost([Challenge the chart],color:brass)
  Suppose you are editing a sound recording. A filter can split samples into blocks. Updating the waveform on screen can run independently. Moving a playhead in response to a click still has to feel immediate.

  PRO proposes four Linux cores alongside a manager. MAX and ULTRA instead describe a mix of faster and smaller cores. Their management and real-time roles remain open. The totals alone tell you little about the latency of that click.

  #v(2mm)
  #signpost([A useful comparison],color:brass)
  Hold the signal length, filter, sample format and buffer size constant. Ask how many blocks finish before the next audio deadline. Include the time to move samples into and out of an accelerator.

  The GPU counts and neural engine widths at right are concept targets. Neural cores, arithmetic lanes and trillions of operations per second describe different things. A benchmark would also need to say how it counted each multiply and add.

  #v(2mm)
  #signpost([Keep the input fixed],color:brass)
  A quiet passage and a dense mix exercise different paths in some audio programs. Save the clip with your test. A colleague should be able to repeat the same operation on the same samples.
]
