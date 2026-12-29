#import "../layout.typ": *
#import "/templates/journal.typ": journal
#let page-body=journal.with("ledger")
#let a = item("credits")
#let fonts = json("/fonts/manifest.json").fonts
#let rev = sys.inputs.at("revision",default:"unversioned source")
#let capline(title) = {
  v(2.8mm)
  block(width:100%,stroke:(top:.65pt+plum),inset:(top:1.75mm),above:0pt,below:0pt,
    label(title,color:plum,size:11.5pt))
  v(1.45mm)
}
#page-body(a.section,[Editorial record],tint:black,fill:rgb("#fbfaf4"))[
  #bookmark(a)
  #big("Anton",30pt,upper(a.title),color:black)
  #v(3mm)
  #block(fill:black,width:100%,inset:4mm)[
    #set text(fill:white)
    #label([Inaugural special   /   #issue.brand #issue.id],color:white,size:10pt)
    #v(1.8mm)
    #display(22pt,editorial,color:acid)
    #if proof [
      #v(1mm)
      #label([Local preview   /   Not for distribution], color:white, size:9pt)
    ]
    #v(1.4mm)
    #text(size:10.5pt)[Open Silicon Monthly   /   English   /   Free PDF   /   #issue.expected_pages pages]
  ]
  #v(3mm)
  #pair([
    #capline([Editorial responsibility])
    #jump(founders,strong[ECOS Team]) founded Blit and contributed its profile and #jump(item("ecos-milestones"),strong[Milestones]).

    #v(2mm)
    #block(inset:(x:2.4mm,y:1.8mm),fill:acid,width:100%)[
      #jump(item("people"),label([Article authors],color:black,size:10pt))
      #v(1.25mm)
      #staff.filter(p => "bylines" in p).map(p => p.name).join(", ",last:" and ").
    ]
    #v(2mm)

    Blit Editorial Team edited and adapted the articles. AI tools assisted writing, design and programming. #city-attribution(city-image.creator) illustrated the #jump(city-story,strong[miniature city]) with AI. Blit drew the maps. Project credits imply no endorsement.

    #capline([Technical review])
    #if issue.status=="reviewed" [
      Article review references are retained with the approved source. #issue.publication_date
    ] else [
      Editorial proof. Technical review is pending. The ECOS die labels require confirmation from the design team. No hardware measurements or independent fabrication checks are claimed.
    ]
    #capline([Run a test])
    On page #page-ref("blink",offset:item("blink").trace_offset) find the LED trace. Compare it with the saved output from the same input. For the EDA lab, keep the clock constraints, tool image and final reports together.
  ],[
    #capline([Software and evidence])
    #link(issue.repository,strong[github.com/retroSoC/blit]) \
    Source   /   #code(rev) \
    Typeset with Typst #read("/.typst-version").trim().

    #code[examples/pathfinding/] holds the two search exercises. #code[examples/blink/] contains the divider and failure probe. For the hardware flow see #code[examples/rtl-to-gds/]. The face demo runs from #code[examples/face/].

    #capline([Contribute and correct])
    #link(issue.editorial.contribute,strong[Read the contribution guide]). Explain the problem, include a diagram or program and record what you observed. Identify the rights holder for each photo.

    #link(issue.editorial.corrections,strong[Open a correction]). Cite the article, revision, location and the smallest example that shows the discrepancy. Please exclude credentials and private project files.
  ])
  #v(1fr)
  #small[*Versions*   /   This edition quotes the tool build used for each experiment. If you obtain a different result, save your command, exact revision and first mismatch before changing the example.]
  #v(3mm)
  #press-line([Reuse Blit work],[
    Original Blit writing, captions and illustrations use #link("https://creativecommons.org/licenses/by/4.0/")[*CC BY 4.0*]. Credit the work and identify changes. Our templates, scripts and executable examples use MIT. Individual source assets retain the terms opposite.
  ])
]
#pagebreak(weak:true)
#page-body(a.section,[Photography and sources],tint:black)[
  #set par(leading:4.65pt,spacing:4.5pt)
  #let small(t)=text(size:8.95pt,t)
  #big("Anton",30pt,[BEHIND THE PICTURES],color:black)
  #v(3.5mm)
  #text(size:11.5pt,weight:600)[Follow a credit to its source. Keep the notice with each crop.]
  #v(3mm)
  #pair([
    #capline([ECOS])
    #cover-credit(strong[Chip layout © ECOS.])
    #ecos("board")[Development board], #ecos("robot")[robot photograph] and #ecos("pixel-art")[pixel artwork] © ECOS.
    #robot-credit[Robot line art by Blit after a photo © ECOS.] All rights reserved. Used with permission. These assets are excluded from the Blit CC BY grant.

    #capline([Project Spotlight])
    #small[#jump(item("ecc"),strong[ECC]) run and #link(find-art("run-gcd").source_url,[plots]) by Blit Editorial Team with #source("ecos-ecc",[ECOS Chip Compiler]). E07, #jump(item("studio"),strong[Studio]) #source("studio-notes",[screens]) and stills, #jump(item("factory"),strong[Factory]) #source("factory-home",[frames]), #source("factory-library",[IP screens]) and #source("factory-silicon",[silicon photos]) © ECOS Team. #source("ics55-post",strong[ICsprout PDK]) by Yuyang Miao. Images © Yuyang Miao / ECOS Team, used in full by permission.]
    #v(1.4mm)
    #let root = supplement.repository+"/blob/"+supplement.commit+"/"
    #link(supplement.repository,strong(supplement.credit)) supplied #supplement.figures.len() original plates. See the #link(root+"LICENSE")[license], #link(root+"NOTICE")[notice] and #link(root+"ATTRIBUTIONS.md")[attributions]. Details enlarged to scale. Figure numbers link to the originals.

    #v(1.4mm)
    #small[#jump(item("osoc"),strong[OSOC]) by Blit Editorial Team. #link(find-art("osoc-mark").source_url,[Images]) © #source("osoc-home",[OSOC]) and ECOS Team. Used by permission. All rights reserved.]
    #capline([Type])
    #small[#fonts.map(f=>f.family).dedup().join(", "). SIL Open Font License 1.1. The font manifest retains version and checksum data alongside the original notices.]

    #capline([Official product artwork])
    #small[
      © SpacemiT   /   #link(find-art("k3-render").source_url)[K3 and V100 renders], #link(find-art("k3-architecture").source_url)[K3x] and #link(find-art("v100-architecture").source_url)[V100] diagrams.       © XuanTie   /   #link(find-art("c950-render").source_url)[C950 rendering and architecture].       Used with permission. All rights reserved. The six images fall outside Blit’s CC BY grant.
    ]
  ],[
    #capline([Photography])
    #for (i,id) in ("wafer","diode","pico","poppy","k3-kit","th1520").enumerate(){
      let f = find-art(id)
      grid(columns:(6mm,1fr),gutter:1mm,label(page-number(i+1),color:plum,size:8.6pt),[
        #text(size:9.2pt,weight:700,f.at("photo_label",default:f.title))
        #linebreak()
        #photo-credit(id)
      ])
      v(1.5mm)
    }
    #small[The Pico, Poppy and TH1520 crops retain their respective ShareAlike terms. The PDF carries the original Apache notice for the K3 carrier photo. Follow each product link for the technical source.]
    #capline([Founders gallery])
    #small[
      #source("ecos-official",strong[© ECOS Team])   /   #link(find-art("team-shuttle").source_url)[Four original layouts] and #link(find-art("team-mark").source_url)[17 additional layouts and the logo].
      Four of the 21 layouts involve partners. #source("ecos-archive",strong[Milestones]) uses #link(find-art("mile-20250901-05").source_url)[ECOS] material with permission. Original credits include Outerfab and MaxClerkwell. Owners retain rights outside Blit’s CC BY grant.
    ]
    #capline([Blit Picks 2026])
    #small[#jump(item("annual-picks"),strong[Guide credits]) and the attached Picks notices cover photos and crops. #link(find-art("ep-p4").rights_reference)[Espressif board images] retain #link(find-art("ep-p4").license_url)[CC BY-SA 4.0]. Blit drew the data paths.]
  ])
  #v(1fr)
  #rule(color:black)
  #v(2mm)
  #grid(columns:(39mm,1fr),gutter:4mm,label([Three images, three kinds of evidence],color:plum),text(size:9.5pt)[ECOS supplied the die image. R1 plates come from draft documents. Blit ran the divider on sky130hd. A visual match cannot establish chip identity.])
  #v(3mm)
  #block(width:100%,fill:black,inset:4mm)[
    #label([For a complete source trail],color:acid)
    #v(1.5mm)
    #text(fill:white)[See #code[credits.json], #code[issue.json] and #code[LICENSING.md]. #jump(tour.first(),strong[World Tour]) photos link to their sources and retain their original terms. #if proof [Private source proof. Do not distribute.]]
  ]
]
