// Local auxiliary reader. No extra pages in the magazine.
#import "layout.typ": *
#let base = item("studio").page
#let blue = rgb("#114bd7")
#let dark = rgb("#10223b")
#let soft = rgb("#465b70")
#set document(title:"Blit 000 / ECOS Studio / Screen references",author:editorial)
#set page(width:320mm,height:232mm,margin:0mm,fill:white)
#set text(font:sans,fill:dark,lang:"en",size:12pt)
#set par(leading:5pt,spacing:0pt)
#let mono-label(t,clr:blue)=text(font:mono,fill:clr,size:10pt,top-edge:"cap-height",bottom-edge:"baseline",t)
#let ids=("bench","hub","wizard","actions","checks","timing","reports","viewer","place","clock","route","kit")
#for (ix,key) in ids.enumerate() {
  if ix>0 {pagebreak(weak:true)}
  let f=find-art("studio-"+key)
  let clip=f.capture_kind=="video"
  let name=if clip {"Replay / "+f.title+"   "+f.time} else {f.title}
  let src=if clip {"ECOS Studio video"} else {"ECOS Studio documentation"}
  let information=if clip {"Complete frame at "+f.time+". The link opens the companion guide."} else if f.capture_version.starts-with("Desktop") {"Redesigned desktop · ba38ec47 · before execution."} else {"Earlier documentation capture. Separate from the Blit ECC run."}
  show heading: it=>[]
  block(width:320mm,height:232mm)[
    #place(top+left,heading(level:1,bookmarked:true,name))
    #point(0,0,rect(width:320mm,height:2.2mm,fill:blue))
    #point(12,10,mono-label([BLIT   /   000      ECOS STUDIO    +    SCREEN REFERENCES]))
    #point(247,10,mono-label([PLATE #page-number(ix+1)   /   12     P. #(base+f.offset)]))
    #point(12,19,display(22pt,name,color:dark))
    #point(12,34,block(width:296mm,height:166mm,fill:rgb("#edf2fa"))[
      #align(center+horizon,link(f.source_url,picture(f.id,width:282mm,height:158mm,fit:"contain")))
    ])
    #point(12,206,block(width:296mm)[
      #link(f.reference_url,text(fill:blue,weight:700,[© #f.credit_text   /   #src]))#h(1fr)#mono-label([#f.dimensions.first() × #f.dimensions.last() px],clr:soft)
      #v(2.1mm)
      #text(fill:soft,size:11pt,information)#h(1fr)#text(fill:soft,size:10.5pt,[Local editorial proof])
    ])
  ]
}
