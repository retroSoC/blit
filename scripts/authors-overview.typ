// SPDX-License-Identifier: MIT
#set page(width:198mm,height:305mm,margin:(x:10mm,y:10mm),fill:rgb("#F4F4EF"))
#set text(font:"Barlow",size:10pt,fill:rgb("#191A20"),top-edge:"cap-height",bottom-edge:"baseline")
#set par(spacing:0pt,leading:4pt)
#let data = json("bands.json")
#let issue = json("/issues/000/issue.json")
#let index = json("/issues/000/people.json")
#let mono(body,sz:8.5pt)=text(font:"IBM Plex Mono",size:sz,body)
#block(width:100%,fill:rgb("#171717"),inset:4mm)[
  #set text(fill:white)
  #text(weight:900,stretch:87.5%,size:26pt)[ARTICLE AUTHORS]
  #h(1fr)#text(fill:rgb("#D9FC21"),weight:700)[BLIT   /   ISSUE 000]
  #v(2.5mm)
  #mono[#data.len() SIGNED ARTICLES    /    #data.map(d=>d.author).dedup().len() AUTHORS] #h(1fr)#mono[BYLINE REVIEW]
]
#v(5mm)
#for (i,record) in data.enumerate() {
  let entry=issue.articles.find(a=>a.id==record.article)
  let person=index.editors.find(a=>a.id==entry.author)
  let profile=person.bylines.at(entry.id)
  let number=str(record.page)
  grid(columns:(38mm,136mm),gutter:4mm,align:left+horizon,
    [
      #text(weight:900,stretch:87.5%,size:16pt)[#("0"*(3 - number.len())+number)]
      #h(1.5mm)#text(fill:rgb("#5F6367"),weight:600,size:8.2pt,upper(profile.format))
      #v(2mm)
      #text(weight:700,size:9.6pt,entry.section)
    ],
    image("band-"+number+".png",width:136mm))
  if i < data.len() - 1 {v(1fr)}
}
#v(4mm)
#line(length:100%,stroke:.5pt+black)
#v(2mm)
#mono[EDITORIAL PROOF    /    AUTHOR PROFILES]#h(1fr)#mono[#issue.expected_pages PAGES]
