#import "/templates/components.typ": *
#import "/templates/pilot.typ": plate, put, pen
#set page(..trim,margin:0mm)
#import "../../layout.typ": itinerary, depart, jump, tour, picture, issue
#let mark(title) = {
  show heading: it => []
  place(top+left,heading(level:1,bookmarked:true,tour.first().section+" / "+title))
}
#let route = (page:depart+1,x:0pt,y:0pt)
#let stop-link(stop, i) = {
  // The map wraps at 23 degrees east. Offset the closely spaced European
  // and Californian targets without moving their visible markers.
  let (lon,lat) = stop.route_point
  let dx = (0,1,-1,-.6,0,-.5,.5).at(i,default:0)
  let dy = (.85,-1,-1,.6,0,-1.05,1.05).at(i,default:0)
  let w = if i < 4 or i in (5,6) {4.2} else {6.8}
  let x = (78 + calc.rem(lon+337,360)*1524/360)/10
  let y = 72 + (97 - lat)*.533
  point(x+dx - w/2,y+dy - w/2,jump(stop,box(width:w*1mm,height:w*1mm,fill:rgb("#ffffff00"))))
}
#set text(font:sans,lang:"en",hyphenate:false)
#let bone=rgb("#fff3d5")
#let night=rgb("#071a26")
#let fire=rgb("#ff5523")
#let sheet=rgb("#fcf6e9")
#let coast=itinerary.data_url
#let detail(t,c,sz:8.6pt,sp:1.2pt)=text(font:mono,weight:600,fill:c,tracking:sp,size:sz,ligatures:false,t)
#let cent(y,body)=put(0,y,168,align(center,body))
#let fit-title(y,w,c,s)=context{
  let letter(sz)=text(font:"Anton",fill:c,size:sz,tracking:-.01em,top-edge:"cap-height",bottom-edge:"baseline",s)
  let size=100pt*(w*1mm/measure(letter(100pt),width:999mm).width)
  cent(y,link(route,box(letter(size))))
}
#let front()=plate(night)[
  #mark(itinerary.title)
  #let fg=bone
  #let hi=fire
  #point(0,0,picture(itinerary.art.first(),width:168mm,height:252mm))
  #point(12,10.5,picture("wordmark",width:20mm))
  #put(40,12.5,116,align(right,detail("PROJECT SPOTLIGHT",bone,sz:8pt)))
  #cent(172.7,text(font:sans,weight:700,fill:hi,tracking:4.7pt,size:15.8pt)[OPEN SILICON])
  #fit-title(183.5,144,fg,[WORLD TOUR])
  #cent(219.6,detail(upper(tour.first().city)+"   —   "+upper(tour.last().city),bone,sz:9.4pt,sp:2.1pt))
  #put(12,239,144,[
    #detail(str(depart),bone,sz:9pt,sp:0pt)
    #h(1fr)#link(coast,text(size:8.5pt,fill:bone)[Map data · Natural Earth])
  ])
]
#let routepage()=plate(sheet)[
  #mark(itinerary.map_title)
  #let count = str(tour.len())
  #point(13,13,detail(count+" CITIES   /   "+count+" PROJECTS",rgb("#ad3c1d"),sz:9.4pt,sp:1pt))
  #put(106,13,49,align(right,detail("BLIT   "+issue.id,night,sz:9.4pt,sp:0.8pt)))
  #point(12,29,text(font:sans,size:52pt,weight:700,tracking:-1.5pt,fill:night)[Who gets to])
  #point(12,44.3,text(font:sans,size:52pt,weight:700,tracking:-1.5pt,fill:night)[make a chip#text(fill:fire)[?]])
  #point(0,72,picture(itinerary.art.last(),width:168mm))
  #for (i,stop) in tour.enumerate() { stop-link(stop,i) }
  #put(13,162,142,[
    #jump(tour.last(),detail([#count  #upper(tour.last().city)],night,sz:8pt,sp:.4pt))
    #h(1fr)#jump(tour.first(),detail([01  #upper(tour.first().city)],night,sz:8pt,sp:.4pt))
  ])
  #put(13,178,139,[
    #set text(font:sans,weight:400,size:14pt,fill:night)
    #set par(leading:5pt)
    In Zürich, a research team counts milliwatts. In Valparaíso, a package arrives from the fab. In Cairo, a class has twelve designs and one chip to share. Meet the people who build the tools, run the workshops and power up the first boards.
  ])
  #pen(13,215,155,215,night,t:.85pt)
  #put(13,221,142,jump(tour.first(),block(width:142mm)[#display(16pt,[#text(fill:rgb("#aa3814"))[01]#h(3mm)#tour.first().city#h(2mm)/#h(2mm)#tour.first().title],color:night) #h(1fr) #display(16pt,[#tour.first().page#h(2mm)→],color:rgb("#aa3814"))]))
  #put(13,239,142,[#link(coast,text(font:sans,size:8.5pt,fill:night)[Map data · Natural Earth])#h(1fr)#detail(str(depart+1),night,sz:9pt,sp:0pt)])
]
#front()
#pagebreak()
#routepage()
