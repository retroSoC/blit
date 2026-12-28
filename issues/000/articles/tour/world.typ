// Open Silicon World Tour. English editorial text by Blit Editorial Team.
// The photographs and original project figures retain their individual rights.
#import "../../layout.typ": *
#let paper=rgb("#fcf8ee")
#let carbon=rgb("#171a1a")
#let orange=rgb("#ef5c23")
#let red=rgb("#a33b14")
#let gray=rgb("#48504e")
#let fog=rgb("#b9b8af")
#let chalk=rgb("#f3ecda")
#let next-stop(r)=r.id != tour.last().id
#let size-limit=25.4/300.6
#let at(x,y,w,body) = point(x,y,block(width:w*1mm,above:0pt,below:0pt,body))
#let hair(x,y,w,tone:fog,wt:.6pt)=point(x,y,line(length:w*1mm,stroke:wt+tone))
#let mono-line(t,c:carbon,sz:8.5pt) = text(font:mono,size:sz,weight:600,fill:c,ligatures:false,top-edge:"cap-height",bottom-edge:"baseline",t)
#let dry(sz,txt,c:carbon) = big("Anton",sz,txt,color:c)
#let group(r)=tour.position(q=>q.id==r.id)
#let num(r)=page-number(group(r)+1)
#let tint(r)=rgb(r.tour_accent)
#let target(n,body)=link((page:n,x:0pt,y:0pt),body)
#let directory(body)=target(item("contents").page+1,body)
#let sized(w,h,draw,minsize,maxsize,tag) = context {
  let selected=none
  for v in range(0,calc.floor((maxsize - minsize)/.2pt)+1) {
    let obj=draw(maxsize - v*.2pt)
    if measure(obj,width:w*1mm).height <= h*1mm {selected=obj;break}
  }
  assert(selected!=none,message:"Overset: "+repr(tag))
  selected
}
#let display-fit(w,txt,c:carbon,maximum:31pt)=context {
  let trial = dry(maximum,txt,c:c)
  let natural = measure(trial,width:400mm).width
  let sz = calc.min(maximum, maximum*(w*1mm/natural))
  assert(sz>=21pt,message:"Long heading: "+str(txt))
  dry(sz,txt,c:c)
}
#let copy(w,h,txt,sz:11pt,minsz:9.4pt,c:carbon,wt:400) = sized(w,h,n=>{
  set text(font:sans,size:n,weight:wt,fill:c,hyphenate:false,top-edge:"cap-height",bottom-edge:"baseline")
  set par(leading:.48em,spacing:.65em)
  txt
},minsz,sz,txt)
#let body-column(x,y,w,h,entry,accent,c:carbon) = {
  at(x,y,w,display(14.2pt,entry.sub,color:accent))
  at(x,y+6.3,w,copy(w,h - 6.3,entry.text,c:c))
}
#let city-page(r) = {
  set page(fill:paper,margin:0mm)
  let a=photo(r.photo)
  block(width:168mm,height:252mm,above:0pt,below:0pt)[
    #bookmark(r)
    #point(0,0,link(a.source,block(width:168mm,height:112mm,clip:true,above:0pt,below:0pt)[
      #let width=calc.max(168,112*a.width/a.height)*(if r.id=="lowrisc" {1.065}else{1})
      #let high=width*a.height/a.width
      #let y=if r.id=="tiny-tapeout" {0.18} else if r.id=="openhw" {1} else if r.id=="fossi" {.96} else if r.id=="ac3e" {.28} else if r.id=="shakti" {.62} else {0}
      #point((168 - width)*(if r.id=="lowrisc"{1}else{0.5}),(112 - high)*y,box(width:width*1mm,height:width*a.height/a.width*1mm,field-image(r.photo,width:width*1mm)))
    ]))
    #point(0,112,rect(width:168mm,height:1.3mm,fill:orange))
    #at(12,119,144,[#label([PROJECT SPOTLIGHT   /   EXTERNAL PROJECTS],color:carbon,size:9.4pt)
      #h(1fr)#photo-line(r.photo,a.by,c:gray,size:8.25pt)
      #h(1mm)#text(fill:gray,size:8.25pt)[/]
      #h(1mm)#link(a.terms_url,text(weight:600,size:8.25pt,fill:gray)[#a.credit])
      #if a.credit.starts-with("CC BY") or a.credit=="Pexels" [#h(1mm)#text(size:8pt,fill:gray,"/ crop")]])
    #hair(12,126,144)
    #point(12,134,dry(45pt,num(r),c:orange))
    #at(33,135.3,123,[
      #display(21pt,upper(r.city),color:carbon)
      #h(1fr)#mono-line(upper(r.country),c:red,sz:9.4pt)
      #v(2mm)
      #mono-line([OPEN SILICON WORLD TOUR],c:gray,sz:9.6pt)
    ])
    #at(11.5,158,145,display-fit(144,r.title,maximum:55pt))
    #hair(12,184,144,tone:carbon,wt:1.2pt)
    #at(12,190,144,[
      #text(weight:550,fill:gray,size:10.7pt)[By #editorial]
      #h(1fr)#target(r.page+1, label([READ THE STORY    #(r.page+1)  →],size:10.7pt,color:red))
    ])
    #let spans=(21,30,19.5,17.5,19.5,18,18.5)
    #for (i,q) in tour.enumerate() {
      let slot=calc.rem(i,7)
      let w=spans.at(slot)
      let x=12+spans.slice(0,slot).sum(default:0)
      let y=if i < 7 {202.5} else {218.6}
      let col=if q.id==r.id {red} else {gray}
      hair(x,y,w - 1.7,tone:if q.id==r.id {orange} else {fog},wt:1.1pt)
      at(x,y+2.25,w,jump(q,block(width:(w - .6)*1mm)[
        #mono-line(num(q),c:col,sz:8pt)
        #v(1.3mm)
        #label(q.city,color:col,size:9.7pt)
      ]))
    }
    #hair(12,235,144)
    #at(12,240,144,[
      #display(12pt,str(r.page),color:carbon)
      #h(1fr)#directory(mono-line([WORLD TOUR INDEX   /   03],c:red))
      #h(1fr)#label([BLIT   /   #issue.id],color:carbon,size:10pt)
    ])
  ]
}
#let figure(x,y,w,h,pic,night:false) = {
  let a=photo(pic.key)
  let col=if night {chalk} else {gray}
  let pigment=if night {rgb("#ffc299")} else {red}
  let title=[#text(weight:600)[#pic.caption]#std.h(1.1mm)#photo-line(pic.key,a.by,c:pigment,size:8.35pt)]
  point(x,y,link(a.source,block(width:w*1mm,height:h*1mm,clip:true,fill:if pic.key in ("xian-3-src","b4-7","f26-1","orh-2","b4-2","b4-3","sg-1","shm-2","sg-11","a7-5","mod4-8-src","mod5-6-src","fp-2") {paper} else if night {rgb("#262c2a")} else {rgb("#ebe9e1")})[
    #let ideal=if pic.fit=="full" {calc.min(w/a.width,h/a.height)} else {calc.max(w/a.width,h/a.height)}
    #let scale=calc.min(size-limit,ideal)
    #let wide=scale*a.width
    #let high=scale*a.height
    #point((w - wide)*pic.x,(h - high)*pic.y,box(width: wide*1mm,height:high*1mm,field-image(pic.key,width:wide*1mm,height:high*1mm,fit:"contain")))
  ]))
  at(x,y+h+1.75,w,block(width:w*1mm)[
    #set par(leading:3pt,spacing:0pt)
    #set text(size:8.45pt,fill:col,top-edge:"cap-height",bottom-edge:"baseline",hyphenate:false)
    #title
  ])
}
#let top(r,v,j,accent,c) = {
  at(0,0,136,[
    #mono-line([#num(r)   /   #upper(v.category)],c:accent)
    #h(1fr)#mono-line([#page-number(j+2)  /  08],c:c)
  ])
  at(0,7.4,136,display-fit(135.7,v.title,c:c,maximum:32pt))
  at(0,21,136,copy(136,15,v.intro,sz:12.2pt,minsz:10.6pt,c:c,wt:600))
}
#let foot(r,v,j,accent,c) = {
  let final = j==6
  let after = if next-stop(r) {tour.at(group(r)+1)} else {item("physical-design")}
  let next=if next-stop(r) {after.page} else {after.page - after.opener.pages}
  let next-name=if next-stop(r) {after.city} else {"Classroom"}
  hair(0,204.4,136,tone:accent,wt:.7pt)
  at(0,208.0,136,[
    #for (k,ref) in v.refs.enumerate() {
      if k>0 {h(3.3mm)}
      link(ref.url,underline(stroke:.35pt,offset:1.7pt,text(size:8.9pt,weight:650,fill:c,ref.name)))
    }
    #h(1fr)
    #directory(mono-line([TOUR INDEX   /   03],c:accent,sz:8.2pt))
  ])
  if final {
    point(0,188.5,target(next,block(fill:accent,width:136mm,height:12mm,inset:(x:3mm),align(horizon)[
      #label(if next-stop(r) {[Next stop]} else {[Next section]},color:white,size:10pt)
      #h(1fr)#display(13pt,upper(next-name),color:white)
      #h(3mm)#mono-line([#next  →],c:white,sz:10pt)
    ])))
  }
}
#let compose(r,v,j) = {
  let dark=v.type=="focus"
  let bg=if dark {rgb("#1b2324")} else if v.type in ("opening","panorama","finish") {paper} else {white}
  let a=if dark {rgb("#ffac6e")} else {tint(r)}
  let c=if dark {paper} else {carbon}
  let b=v.blocks
  let ims=v.images
  let fig=figure.with(night:dark)
  pagebreak(weak:true)
  page-body([WORLD TOUR],[#r.title  /  #r.city],fill:bg,dark:dark,tint:a)[
    #set par(leading:4pt,spacing:0pt)
    #set text(font:sans,fill:c,hyphenate:false)
    #top(r,v,j,a,c)
    #if v.type=="portraits" {
      for i in range(2) {
        let y=39+i*82
        let q=ims.at(i)
        let side=calc.min(39,photo(q.key).width*size-limit)
        hair(0,y,136,tone:a,wt:.8pt)
        at(0,y+4,48,mono-line(if i==0 {[01   /   SHALAN]}else{[02   /   GABER]},c:a))
        fig(0,y+12,side,side,q)
        body-column(50,y+6,86,64,b.at(i),a)
      }
    } else if v.type=="notebook" {
      let img=ims.first()
      let frame=calc.min(67,photo(img.key).width*size-limit)
      let high=calc.min(83,photo(img.key).height*size-limit)
      let border=if frame < 54 {55} else {67}
      fig((border - frame)/2,39+(83 - high)/2,frame,high,img)
      let left=border+5
      let width=136 - left
      hair(left,39,width,tone:a)
      at(left,42,width,mono-line([FIELD NOTE    /    #num(r)],c:a))
      at(left,51,width,copy(width,73,v.aside,sz:13pt,minsz:10.7pt,wt:600))
      hair(0,135,136)
      for i in range(2) {body-column(i*70.5,141,65.5,58,b.at(i),a,c:c)}
    } else if v.type=="opening" or v.type=="wide" {
      let compact = ims.first().key in ("itbig-02","jp-2011")
      if compact {
        let maxw=calc.min(136,photo(ims.first().key).width*size-limit)
        let high=if maxw < 110 {61} else {76}
        if maxw < 110 {
          fig(0,38,maxw,high,ims.first())
          hair(maxw+4,38,136 - maxw - 4,tone:a)
          at(maxw+4,43,136 - maxw - 4,mono-line([FIELD NOTE],c:a))
          at(maxw+4,51,136 - maxw - 4,copy(136 - maxw - 4,50,"Which conditions stayed the same between prediction and measurement?",sz:10.4pt,c:a,wt:600))
        } else {fig((136 - maxw)/2,39,maxw,high,ims.first())}
        for i in range(2) {body-column(i*70.5,if maxw < 110 {117}else{129},65.5,if maxw < 110 {79}else{70},b.at(i),a,c:c)}
      } else {
        fig(0,38,136,83,ims.first())
        for i in range(2) {body-column(i*70.5,135,65.5,64,b.at(i),a,c:c)}
      }
    } else if v.type=="panorama" {
      fig(0,39,136,57,ims.first())
      hair(0,108,136,tone:a)
      for (i,cell) in v.metrics.enumerate() {
        let x=i*46
        at(x,111,44,display(19pt,cell.value,color:a))
        at(x,119,44,copy(44,10,cell.label,sz:9.6pt,minsz:9pt,wt:600))
      }
      for i in range(2) {body-column(i*70.5,133,65.5,66,b.at(i),a,c:c)}
    } else if v.type=="faces" {
      let w=if r.id=="openhw" {69} else {76}
      let side=if r.id=="openhw" {23} else {26}
      for i in range(2) {
        let x=if i==0 {0} else {32}
        fig(x,39,side,side,ims.at(i))
      }
      fig(136 - w,39,w,50,ims.last())
      hair(0,90,56,tone:a,wt:1.2pt)
      at(0,95,57,mono-line(if r.id=="openhw" {[OTTAWA   /   WATERLOO]}else{[ZÜRICH   /   BOLOGNA]},c:a))
      for i in range(2) {body-column(i*70.5,111,65.5,84,b.at(i),a,c:c)}
    } else if v.type=="dates" {
      let w=if r.id=="ishi-kai" {63} else {66.5}
      for (i,art) in ims.enumerate() {fig(i*(136 - w),37,w,43,art)}
      for (i,note) in b.enumerate(){
        let y=94.5+i*26.55
        hair(0,y,136,tone:if i==0 {a} else {fog})
        at(0,y+3.8,35,display(14pt,note.sub,color:a))
        at(35,y+3.8,101,copy(101,20.4,note.text,sz:10.45pt,minsz:9.5pt))
      }
    } else if v.type=="pairs" {
      for i in range(2) {
        let y=38+i*83
        fig(i*70.5,y,65.5,62,ims.at(i))
        body-column((1 - i)*70.5,y+1,65.5,66,b.at(i),a)
      }
      hair(0,115.8,136)
    } else if v.type=="focus" {
      fig(0,38,84,81,ims.first())
      for (i,cell) in v.metrics.enumerate() {
        let y=38+27.5*i
        hair(90,y,46,tone:gray)
        at(90,y+4,46,display(22pt,cell.value,color:a))
        at(90,y+14,46,copy(46,11,cell.label,sz:9.6pt,minsz:8.7pt,c:c))
      }
      for i in range(2) {body-column(i*70.5,135,65.5,64,b.at(i),a,c:c)}
    } else if v.type=="sequence" {
      for (i,note) in b.enumerate(){
        let y=37+55.5*i
        fig(0,y,58,39.5,ims.at(i))
        at(63,y+1,8,mono-line(page-number(i+1),c:a,sz:10pt))
        at(71,y+.2,65,display(13.3pt,note.sub,color:a))
        at(63,y+7,73,copy(73,42,note.text,sz:10.55pt,minsz:9.5pt))
        if i!=2 {hair(63,y+50,73)}
      }
    } else if v.type=="finish" {
      if ims.len()==1 { fig(0,37,136,69,ims.first()) } else {
        for i in range(2) {fig(i*69.5,37,66.5,69,ims.at(i))}
      }
      for i in range(2) {body-column(i*70.5,120,65.5,64,b.at(i),a)}
    }
    #foot(r,v,j,a,c)
  ]
}
#let station(id,article) = {
  let r=item(id)
  city-page(r)
  for (j,v) in article.pages.enumerate() {compose(r,v,j)}
}
