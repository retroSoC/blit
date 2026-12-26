// ECOS Factory / companion, outside the magazine page count.
#import "layout.typ": *
#let story = item("factory")
#let releases = credit.filter(a => "factory" in a.used_in and a.storage == "github-release")
#let plates = releases.sorted(key: a => a.offset)
#let night = rgb("#101536")
#let sun = rgb("#ffdf48")
#let pale = rgb("#f5f7fd")
#let slate = rgb("#445778")
#let descriptions = (
  departures: "The Templates column lists the options available on each run at the snapshot date.",
  catalog: "Search by function and check the status of the individual block.",
  ring: "Factory’s Frame plan distinguishes the pad count, package pins and user signals.",
  submission: "Sample only. The two files belong to Sensor Bridge A7, the site’s demonstration design.",
  order: "Sample only. Check the live schedule for availability. The demo pairs Frame with a run listed for MPW.",
  production: "Sample only. The demo’s dates illustrate production stages and do not predict a live delivery.",
  t1: "The layout and the package carry different evidence. Look for the run identifier below ECOS T1.",
  display: "QSPI drove this test pattern. ECOS also reported UART1 and I²C issues on C2."
)
#let tag(c,txt)=text(font:mono,fill:c,weight:600,ligatures:false,size:11pt,top-edge:"cap-height",bottom-edge:"baseline",txt)
#set document(title:"ECOS Factory / Screen and silicon references",author:editorial)
#set text(font:sans,size:12pt,fill:night,lang:"en")
#set par(spacing:0pt,leading:4pt)
#show heading: it=>[]
#for (i,a) in plates.enumerate(){
  let key = a.id.slice("factory-".len())
  let w=a.at("plate_mm",default:if key in ("ring","order","submission","production") {198} else {305})
  let shot=picture(a.id,width:w*1mm)
  let note=if "plate_note" in a {a.plate_note} else {descriptions.at(key)}
  let h=w*a.dimensions.last()/a.dimensions.first()
  let paper=w+24
  let ph=h+74
  set page(width:paper*1mm,height:ph*1mm,margin:0mm,fill:pale)
  block(width:paper*1mm,height:ph*1mm)[
    #place(top+left,heading(level:1,bookmarked:true,a.title))
    #point(0,0,rect(width:paper*1mm,height:16mm,fill:night))
    #point(12,6,block(width:w*1mm)[
      #tag(sun,[ECOS FACTORY    /    #page-number(i+1) OF #plates.len()])
      #std.h(1fr)#tag(white,[BLIT 000   /   P. #(story.page+a.offset)])
    ])
    #point(12,21.8,block(width:w*1mm,display(if w < 250 {15pt} else {19pt},a.title,color:night)))
    #point(12,33,link(a.source_url,shot))
    #point(12,39+h,block(width:w*1mm)[
      #link(a.reference_url,text(weight:750,fill:slate)[© #a.credit_text   /   #a.capture_kind])
      #std.h(1fr)#tag(slate,[#a.dimensions.first() × #a.dimensions.last() PX])
      #v(3mm)
      #text(size:12pt,note)
    ])
    #point(12,ph - 10,block(width:w*1mm)[
      #tag(slate,if a.offset==9 {"REPORT   /   22 SEP 2026"} else {"CAPTURE   /   26 DEC 2026"})
      #std.h(1fr)#tag(slate,[LOCAL EDITORIAL PROOF])
    ])
  ]
}
