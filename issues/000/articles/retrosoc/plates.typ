// Review companion. Full upstream plates in figure order, with no modified artwork.
#import "../../layout.typ": *
#let spec = supplement
#set document(title:"Blit / R1 — Complete source plates")
#set page(width: 232mm, height: 324mm, margin: 14mm)
#set text(font:sans,fill:ink,size:11pt,lang:"en")
#for (i,f) in spec.figures.enumerate() {
  if i > 0 {pagebreak()}
  let url = spec.repository + "/blob/" + spec.commit + "/"
  label([Blit   /   #item("retrosoc").section   +   Original plates],size:12pt)
  h(1fr)
  display(18pt,[Fig. #page-number(i+1)],color:plum)
  v(3mm)
  heading(level:1, text(size:19pt, f.title))
  v(1mm)
  text(size:10pt)[#spec.documents.at(f.document).document_id   /   #f.selector   ·   In this proof   #f.leaves.map(n=>str(n - 1 + item("retrosoc").page)).join(", ")]
  v(1fr)
  image("/"+f.path,alt:f.title,width:100%,height:236mm,fit:"contain")
  v(1fr)
  rule(color:plum)
  v(2mm)
  link(url+f.source,strong(f.creator))
  h(1fr)
  text(size:10pt)[#link(url+"LICENSE")[License]   /   #link(url+"NOTICE")[Notice]   /   #link(url+"ATTRIBUTIONS.md")[Attributions]]
  v(1mm)
  text(size:10pt)[Upstream rights retained. #link(url+f.source,f.source)]
}
