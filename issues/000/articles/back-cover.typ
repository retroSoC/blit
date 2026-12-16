#import "../layout.typ": *
#let a = item("back")
#let revision = sys.inputs.at("revision",default:"manual proof")
#let fonts = json("/fonts/manifest.json").fonts
#page-body(a.section,[Credits and reuse],fill:plum,dark:true)[
  #set text(fill:white)
  #set par(leading:6.4pt,spacing:8pt)
  #place(top+right,picture("wordmark",width:40mm))
  #let t = title-parts(a,2)
  #headline(t,43pt,dark:true)
  #v(3.5mm)
  #intro[What did you expect your circuit to do? What did it actually do? The distance between those answers can make a great story.]
  #v(4mm)
  #pair([
    #subhead([01   /   Bring a question],color:gold)
    Pick a puzzle another maker could try. A counter that waits one clock too long or a board that wakes up with its LED on is plenty. Tell us what first caught your eye.
  ],[
    #subhead([02   /   Share the evidence],color:gold)
    Include a small example, tool versions and a diagram. Separate simulated results from bench observations. Credit every borrowed asset and tell us how it can be reused.
  ])
  #v(3mm)
  #text(fill:ink,panel([Contributor guide],fill:gold)[
    See #code[CONTRIBUTING.md] at #link(issue.repository, text(weight:700,issue.repository.replace("https://",""))). For a first exercise, change the blink period on page #page-ref("blink",offset:item("blink").trace_offset) and explain how you verified it.
  ])
  #v(4mm)
  #pair([
    #subhead([Production   /   #issue.id],color:gold)
    *#issue.title*  /  #issue.status \
    #issue.authors.first().role. #issue.authors.first().review.

    #text(fill:gold)[Source]  #revision \
    #text(fill:gold)[Typeset]  Typst #read("/.typst-version").trim() \
    #text(fill:gold)[Format]  168 × 252 mm, digital proof
    #v(2mm)
    #subhead([Type   /   SIL OFL 1.1],color:gold)
    #small[#fonts.map(f=>f.family).dedup().join(", "). Notices, versions and hashes are in #code[fonts/manifest.json].]
    #v(2mm)
    #subhead([Original diagrams],color:gold)
    #small[Blit’s concept art, KLayout geometry and teaching diagrams are original. The maps use our A\* trace. The timing plot uses Icarus Verilog 13.0 simulation data.]
  ],[
    #subhead([Photography],color:gold)
    #set text(size:8.6pt)
    #for photo in credit.filter(r=>r.at("photo_label",default:none) != none) {
      strong(photo.photo_label); h(1mm); photo-credit(photo.id,color:white); parbreak()
    }
    #v(1mm)
    Names link to sources. Profiles on pages #page-ref("spacemit")–#page-ref("xuantie",offset:1) credit photos in place. Crops retain the original terms. See #code[credits.json] and the attached K3 license.
    #v(2mm)
    #if proof [
      #text(fill:gold,weight:700)[Local cover proof only.] The supplied robot, chip, board and pixel images have unconfirmed creators and rights. Do not distribute.
    ] else [
      #text(fill:gold,weight:700)[Public proof.] The cover combines a conceptual chip map and robot illustration with two photographs. No private reference images are included.
    ]
  ])
  #v(1fr)
  #rule(color:lilac)
  #v(1.6mm)
  #text(size:9pt)[Original Blit prose, captions and artwork use #text(weight:700,fill:gold,link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0]). Credit the source and identify changes. Templates, scripts and executable examples use *MIT*. Third-party works retain their own terms. See #code[LICENSING.md].]
]
