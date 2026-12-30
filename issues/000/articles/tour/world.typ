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
#import "/templates/pilot.typ": *
#import "/templates/reading.typ": reading-head, reading-foot, anchor
// A linked project name on the right, a linked department on the left.
#let station-head(r,ac,fg)=directory(reading-head([World Tour  #num(r)],r.title,ac,fg))
#let station-foot(r,fg,ac)=reading-foot(directory(anchor(r.title,ac)),fg,ac,inset:11)
#let in-copy(v,source,phrase,copy,ac) = {
  let parts=copy.split(phrase)
  assert(parts.len()==2,message:"Expected one link anchor for "+source)
  let ref=v.refs.find(x=>x.name==source)
  parts.first()
  link(ref.url,anchor(phrase,ac))
  parts.last()
}
#let artbox(x,y,w,im,high:none,pin:.5) = {
  let pic=photo(im.key)
  let height=if high==none {w*pic.height/pic.width} else {high}
  let width=calc.max(w,height*pic.width/pic.height)
  assert(width<=pic.width*size-limit+.01,message:"Image scale "+im.key)
  point(x,y,link(pic.source,block(width:w*1mm,height:height*1mm,clip:true,above:0pt,below:0pt)[
    #point((w - width)/2,(height - width*pic.height/pic.width)*pin,box(width:width*1mm,height:width*pic.height/pic.width*1mm,field-image(im.key,width:width*1mm,height:width*pic.height/pic.width*1mm,fit:"contain")))
  ]))
}
#let credit(x,y,w,im,col:carbon,accent:red) = words(x,y,w,10,8.6pt,col,[
  #im.caption #h(.6mm)#photo-line(im.key,photo(im.key).by,c:accent,size:8.45pt)
],wt:550,lead:3pt)
// Keep each reference on its original leaf. Photo sources already have
// credits, so only additional reading needs an inline anchor.
#let annotated(leaf, tone) = {
  let mark-copy(value, paragraph) = {
    let refs=leaf.refs.filter(r=>r.at("paragraph",default:none)==paragraph)
    if refs.len()==0 {return value}
    let fragments=refs.map(r=>{
      let bits=value.split(r.anchor)
      assert(bits.len()>1,message:"Missing source phrase: "+r.anchor)
      (at:bits.first().len(), name:r.anchor, url:r.url)
    }).sorted(key:x=>x.at)
    let offset=0
    for f in fragments {
      assert(f.at>=offset,message:"Intersecting references in "+leaf.title)
      value.slice(offset,f.at)
      link(f.url,text(fill:tone,underline(offset:1.4pt,stroke:.38pt+tone,f.name)))
      offset=f.at+f.name.len()
    }
    value.slice(offset)
  }
  let decorated=leaf
  decorated.intro=mark-copy(leaf.intro,0)
  decorated.blocks=leaf.blocks.enumerate().map(((i,entry))=>{
    let block-copy=entry
    block-copy.text=mark-copy(entry.text,i+1)
    block-copy
  })
  decorated
}
#let press(r,v,j) = {
  let b=v.blocks
  let im=v.images
  let face=rgb("#2a241e")
  let rust=rgb("#af3817")
  let cream=rgb("#fff8e8")
  plate(cream,[
    #if j==1 {
      artbox(0,0,168,im.last(),high:93,pin:.44)
      slab(0,83.5,72,9.5,rust)
      point(11,86.55,station-head(r,white,white))
      credit(11,96,146,im.last(),col:face,accent:rust)
      banner(10.4,105,147,45pt,face,v.title,face:"Barlow",wt:900)
      words(11,123,143,20,13.4pt,rust,v.intro,wt:600)
      pen(11,146,157,146,rust)
      for (k,pic) in im.slice(0,2).enumerate() {
        let y=151+k*41
        artbox(11,y,25,pic)
        ribbon(11,y+26.7,10pt,face,pic.caption)
        point(11,y+31.1,photo-line(pic.key,photo(pic.key).by,c:rust))
        let note=b.at(k)
        ribbon(44,y,13pt,rust,note.sub)
        let prose=if k==0 {in-copy(v,"First chip","first Pulp chip",note.text,rust)} else {note.text}
        words(44,y+6.5,113,32,11.05pt,face,prose,lead:.44em)
      }
    } else {
      banner(10.6,20,146,46pt,face,v.title,face:"Barlow",wt:900)
      words(11,38,141,14,13.4pt,rust,v.intro,wt:600)
      for (k,pic) in im.enumerate() {
        let x=11+k*81
        artbox(x,54,65,pic)
        credit(x,122,66,pic,col:face,accent:rust)
      }
      pen(13,139,13,224,rust,t:1pt)
      for (k,row) in b.enumerate() {
        let y=136+k*24.2
        point(11,y+2,circle(fill:rust,radius:2mm))
        banner(18,y,26,26pt,rust,row.sub,face:"Kalam",wt:700)
        let prose=if k==1 {in-copy(v,"Core history","RI5CY",row.text,rust)}
          else if k==3 {in-copy(v,"News archive","Basilisk",row.text,rust)} else {row.text}
        words(48,y,109,21,11.15pt,face,prose,lead:.44em)
        if k!=3 {pen(48,y+20,157,y+20,rgb("#dfbda8"))}
      }
    }
    #station-foot(r,face,rust)
  ])
}
#let inspect(r,v,j) = {
  let b=v.blocks
  let im=v.images
  let night=rgb("#101b2b")
  let seafoam=rgb("#6af5dc")
  let azure=rgb("#005db3")
  let mist=rgb("#d6e9fe")
  let cobalt=rgb("#123f77")
  let chartreuse=rgb("#dcff62")
  if j==3 {
    plate(night,[
      #point(11,7.1,station-head(r,seafoam,white))
      #banner(10.5,20,147,36pt,white,upper(v.title))
      #words(11,37,139,14,12.3pt,mist,v.intro,wt:500)
      #artbox(14,54,140,im.first())
      #credit(14,127,140,im.first(),col:mist,accent:seafoam)
      #for (k,m) in v.metrics.enumerate() {
        let x=11+k*49.7
        let tint=(seafoam,white,chartreuse).at(k)
        pen(x,139,x+46,139,tint,t:1.35pt)
        ribbon(x,143,17pt,tint,m.value)
        words(x,153,47,11,10pt,white,m.label)
      }
      #for (k,n) in b.enumerate() {
        let x=11+k*76
        ribbon(x,174,14.4pt,if k==0 {seafoam} else {chartreuse},n.sub)
        let prose=if k==1 {in-copy(v,"Heat maps","maps",n.text,seafoam)} else {n.text}
        words(x,182.5,69.5,51,11.55pt,white,prose,lead:.48em)
      }
      #station-foot(r,white,seafoam)
    ])
  } else {
    plate(rgb("#eff6ff"),[
      #banner(10.4,20,146,36pt,night,upper(v.title))
      #words(11,37,144,13,12.3pt,cobalt,in-copy(v,"Documentation","OpenROAD",v.intro,azure),wt:550)
      #artbox(14,54,140,im.first())
      #for k in range(3) {
        let x=if k==2 {87}else{11}
        let row=b.at(k)
        let y=if k==0 {111}else{185}
        if k>0 {
          artbox(x,if k==1 {154.3} else {144},70,im.at(k))
        }
        let pic=im.at(k)
        let width=if k==0 {146} else {70}
        put(x,y,width,[
          #display(10.3pt,([A],[B],[C]).at(k),color:azure)#h(2mm)
          #text(size:9pt,weight:600,fill:cobalt,pic.caption)
          #h(1fr)#photo-line(pic.key,photo(pic.key).by,c:azure,size:8.45pt)
        ])
        words(x,y+7.5,width,if k==0 {17}else{38},11.25pt,night,[
          #text(weight:750,row.sub) #row.text
        ],lead:.45em)
      }
      #pen(11,138,157,138,azure)
      #station-foot(r,night,azure)
    ])
  }
}
#let production(r,v,j) = {
  let sun=rgb("#ffcf34")
  let blacktop=rgb("#181916")
  let shade=if j==3 {sun} else {blacktop}
  let col=if j==3 {blacktop} else {white}
  let linked=annotated(v,if j==3 {rgb("#573507")} else {sun})
  let b=linked.blocks
  let im=v.images
  plate(shade,[
    #if j==3 {
      artbox(0,0,168,im.first(),high:119)
      slab(0,0,86,13,blacktop)
      point(11,5,station-head(r,sun,white))
      credit(11,123,146,im.first(),col:col,accent:col)
      banner(10.5,135,147,52pt,col,upper(v.title))
      words(11,158,142,18,12.8pt,col,linked.intro,wt:650)
      for (k,n) in b.enumerate() {
        let x=11+76*k
        pen(x,176,x+70,176,col,t:1.5pt)
        ribbon(x,179,13.5pt,col,n.sub)
        words(x,186.5,70,38,10.95pt,col,n.text)
      }
    } else {
      banner(10.5,20,146,40pt,col,upper(v.title))
      words(11,38,143,19,12pt,col,linked.intro,wt:550)
      for k in range(2) {
        let x=11+k*75
        artbox(x,58,71,im.at(k))
        credit(x,114,71,im.at(k),col:col,accent:sun)
        let n=b.at(k)
        banner(x,124,9,18pt,sun,if k==0 {"A"}else{"B"})
        ribbon(x+9,125,13pt,col,n.sub)
        words(x,133,70,31,11pt,col,n.text)
      }
      pen(11,165,157,165,sun)
      artbox(118,169,39,im.last())
      credit(66,204,50,im.last(),col:col,accent:sun)
      banner(11,171,9,18pt,sun,"C")
      ribbon(20,172,13pt,col,b.last().sub)
      words(11,180,99,23,10.5pt,col,b.last().text)
      mark(11,211,sun,[SEPARATE ACCOUNTS])
      words(11,216,103,8,8.8pt,col,[The sorting and assembly records do not track a single die.])
    }
     #station-foot(r,col,col)
  ])
}
#let studio(r,v,j) = {
  let b=v.blocks
  let im=v.images
  let marine=rgb("#123858")
  let claret=rgb("#aa312d")
  let corn=rgb("#ffcf58")
  let chalk=rgb("#fff9e8")
  let script(x,y,w,sz,t)=banner(x,y,w,sz,marine,t,face:"Kalam",wt:700)
  plate(chalk,[
    #if j==3 {
      slab(0,0,168,35,corn)
      point(11,7.1,station-head(r,claret,marine))
      script(10,15,145,44pt,v.title)
      words(11,41,141,15,13.6pt,marine,v.intro,wt:550)
      artbox(11,59,80,im.first())
      credit(11,176,82,im.first(),col:marine,accent:claret)
      for (k,m) in v.metrics.enumerate() {
        let y=59+k*41
        pen(100,y,157,y,marine)
        banner(99,y+4,53,57pt,claret,m.value)
        ribbon(100,y+28,12.4pt,marine,upper(m.label))
      }
      words(100,175,57,10,9.6pt,claret,[These slots set a limit. They do not count finished projects.],wt:600)
      for (k,n) in b.enumerate() {
        let x=11+76*k
        ribbon(x,188,13pt,marine,n.sub)
        words(x,194,70,30.8,9.95pt,marine,n.text,lead:.37em)
      }
    } else {
      script(10,18,106,38pt,v.title)
      words(11,35,138,14,12pt,marine,v.intro,wt:500)
      for (k,n) in b.enumerate() {
        let x=(79,11,90).at(k)
        let y=(58,114,172).at(k)
        let w=(78,54,67).at(k)
        let wide=(49,85,73).at(k)
        let ix=(15,72,11).at(k)
        let iy=(51,112,170).at(k)
        artbox(ix,iy,wide,im.at(k))
        credit(ix,(104,153.5,219).at(k),if k==0 {63}else{wide},im.at(k),col:marine,accent:claret)
        slab(x,y,8,7,corn)
        mark(x+2,y+2,marine,page-number(k+1),sz:9pt)
        ribbon(x+10.5,y+1.7,12.5pt,marine,n.sub)
        words(x,y+11,w,if k==1 {38}else{34},10.6pt,marine,n.text)
      }
      pen(11,110,157,110,claret)
      pen(11,164,157,164,claret)
    }
    #station-foot(r,marine,claret)
  ])
}
// A stop's reading order is data. Keep the sequence and credits on their source leaves.
// Modes: report, engineering, manufacturing and workshop.
#let routes=(
  pulp:(0,1), ihp:(2,1), lowrisc:(1,3), tiny-tapeout:(3,3),
  openhw:(0,1), chipyard:(1,5), openroad:(1,3), ac3e:(0,5),
  fossi:(0,5), ishi-kai:(2,3), xiangshan:(1,3), wafer-space:(2,3),
  shakti:(3,1), auc:(3,3),
)
#let series(r,v,j) = {
  let (kind,idx)=routes.at(r.id)
  let lead=j in (idx,idx+1)
  let left=calc.odd(j)
  let final=j==6
  let night=(kind==1 and (left or j==0)) or (kind==2 and not left)
  let fg=if night {white}else{(rgb("#2c2420"),rgb("#13263e"),rgb("#171917"),rgb("#133952")).at(kind)}
  let ac=if night {if kind==1 {rgb("#77f1d8")} else {rgb("#ffd447")}}else{(rgb("#a93412"),rgb("#005aaa"),rgb("#802304"),rgb("#9c3525")).at(kind)}
  let bg=if night {if kind==1 {rgb("#101b2b")} else {rgb("#191a18")}}else{(rgb("#fff8eb"),rgb("#eff6ff"),if lead or j==1 {rgb("#ffd44a")}else{rgb("#fcf8e9")},rgb("#fff9e8")).at(kind)}
  let linked=annotated(v,ac)
  let b=linked.blocks
  let pics=v.images
  let pulp-start=r.id=="pulp" and j==0
  let stop=if final {211} else {232}
  let id=r.id
  let face=("Barlow","Anton","Anton","Kalam").at(kind)
  let wt=(900,400,400,700).at(kind)
  let f=if kind in (0,3) {v.title.slice(0,1)+lower(v.title.slice(1)).replace("spanish","Spanish").replace("cairo","Cairo").replace("alps","Alps")}else{v.title}
  let heading(x,y,w,sz)=banner(x,y,w,sz,fg,if v.title.contains("PULP") or v.title.contains("GHz") or v.title.contains("EDA") {v.title}else{f},face:face,wt:wt)
  let micro(x,y,s)=mark(x,y,ac,s,sz:8.6pt)
  let passage(x,y,w,ht,t,sz:11pt,weight:400,col:fg)=put(x,y,w,copy(w,ht,t,sz:sz,minsz:if weight==400 {9.5pt} else {10pt},wt:weight,c:col))
  let leadin(x,y,w,ht,sz:12.6pt)=passage(x,y,w,ht,linked.intro,sz:sz,weight:600)
  let paragraph(x,y,w,ht,i)={
    let n=b.at(i)
    put(x,y,w,sized(w,ht,sz=>[
      #set par(leading:.42em,spacing:0pt)
      #set text(fill:fg,size:sz,hyphenate:false)
      #display(sz+2.7pt,n.sub,color:ac)
      #std.v(2mm)
      #if pulp-start and i==1 {in-copy(v,"Origins","PULP",n.text,ac)} else {n.text}
    ],9.5pt,if pulp-start {12.2pt} else {11.3pt},n.sub))
  }
  let filled(x,y,w,ht,k,align-x:.5,align-y:.5)={
    let pic=pics.at(k)
    let a=photo(pic.key)
    let size=calc.min(w,a.width*size-limit,ht*a.width/a.height)
    let h=size*a.height/a.width
    artbox(x+(w - size)*align-x,y+(ht - h)*align-y,size,pic)
  }
  let note(x,y,w,i)=put(x,y,w,block(width:w*1mm)[
    #set par(leading:2.2pt,spacing:0pt)
    #set text(size:8.4pt,fill:fg,weight:500,hyphenate:false)
    #let im=pics.at(i)
    #im.caption #h(.5mm)#photo-line(im.key,photo(im.key).by,c:ac,size:8.4pt)
  ])
  let photo-box(x,y,w,ht,i)={
    let a=photo(pics.at(i).key)
    let height=calc.min(ht,a.height*size-limit,w*a.height/a.width)
    let top=y+(ht - height)*.5
    let actual=height*a.width/a.height
    let inset=(w - actual)*.5
    filled(x,top,w,height,i)
    // Anchor the caption to the photograph. Allow a wider measure for portraits.
    let caption-w=calc.min(w,calc.max(actual,if w>=90 {78} else {56}))
    note(x+calc.min(inset,w - caption-w),top+height+2,caption-w,i)
  }
  let nums(x,y,w,step,horizontal:true)={
    for (k,z) in v.metrics.enumerate(){
      let xx=if horizontal {x+k*(w+3)}else{x}
      let yy=if horizontal {y}else{y+k*step}
      pen(xx,yy,xx+w,yy,ac,t:1pt)
      banner(xx,yy+2.6,w,if lead {18.8pt}else{16.4pt},ac,z.value,face:"Barlow",wt:800)
      words(xx,yy+10,w,11,9.45pt,fg,z.label,wt:500)
    }
  }
  let two(y,variant:0,top:0)={
    let h=stop - y
    if variant==0 {
      for i in range(2){
        let n=b.at(i)
        let yy=y+i*(h/2)
        pen(11,yy,157,yy,ac,t:.55pt)
        pen(11,yy,22,yy,ac,t:2pt)
        put(11,yy+4,36,display(13.3pt,n.sub,color:ac))
        passage(51,yy+4,106,h/2 - 6,n.text,sz:10.85pt)
      }
    } else {
      let size=if variant==1 {72} else if variant==2 {64} else {78}
      let x=size+16
      // Match both measures to the longer column without forcing a shorter caption to grow.
      let col(x,w,i) = {
        let n=b.at(i)
        pen(x,y,x+w,y,ac,t:.7pt)
        pen(x,y,x+11,y,ac,t:2.1pt)
        paragraph(x,y+4,w,h - 5,i)
      }
      col(11,size,0)
      col(x,157 - x,1)
    }
  }
  let start(level:35pt)={
    heading(10.6,18,146,level)
    leadin(11,35,145,20)
  }
  let framed(c,body)=plate(c,[
    #body
    #if left {point(11,7.1,station-head(r,ac,fg))}
    #if final {
      let next=if next-stop(r) {tour.at(group(r)+1)} else {item("physical-design")}
      let page=if next-stop(r){next.page}else{next.page - next.opener.pages}
      let place=if next-stop(r){next.city+"   /   "+next.at("short",default:next.title)}else{"Classroom"}
      put(11,218,146,align(right,target(page,display(11pt,[#place  →  #page],color:ac))))
    }
    #station-foot(r,fg,ac)
  ])
  let caprow(y,ht)={
    for i in range(2) {
      let px=11+i*75
      filled(px,y,71,ht,i,align-x:0,align-y:1)
      note(px,y+ht+2,71,i)
    }
  }
  let years(y,level:0)={
    if level==0 {
      for (k,t) in b.enumerate(){
        let yy=y+k*(stop - y)/4
        pen(11,yy,157,yy,ac)
        banner(11,yy+4,30,14pt,ac,t.sub,face:if kind==0 {"Kalam"}else{"Barlow"},wt:700)
        passage(45,yy+3,112,(stop - y)/4 - 4.5,t.text,sz:10.5pt)
      }
    }else{
      for k in range(2){
        let x=11+76*k
        let head=if id=="openhw"{("TECHNICAL RELEASE","GOVERNANCE").at(k)}else if id=="shakti"{("RISECREEK","RIMO").at(k)}else{("2021   /   BERKELEY","2022   /   BERKELEY").at(k)}
        micro(x,y,head)
        pen(x,y+5,x+70,y+5,ac)
        for offset in range(2){
          let i=if id=="chipyard" {(1,2,0,3).at(k*2+offset)}else{k*2+offset}
          let high=(stop - y - 9)/2
          paragraph(x,y+9+offset*high,70,high - 1,i)
        }
      }
    }
  }
  let stagger(y:56)={
    for k in range(2){
      let yy=y+k*(stop - y)/2
      let l=calc.even(k)==left
      let xx=if l {11}else{89}
      let high=(stop - y)/2
      if k==1 {pen(11,yy - 1,157,yy - 1,ac)}
      photo-box(xx,yy+2,68,high - 18,k)
      let x=if l {85}else{11}
      if lead {
        micro(x,yy+4,if id=="tiny-tapeout"{("GUATEMALA","SINGAPORE").at(k)}else{("01   /   SOFTWARE","02   /   BOARD").at(k)})
      }
      let off=if lead {12}else{5}
      paragraph(x,yy+off,72,high - off - 3,k)
    }
  }
  let triad(y,labels)={
    for (k,e) in b.enumerate(){
      let yy=y+k*55.5
      let rev=(kind==2 and k==1) or (kind==3 and k!=1)
      let x=if rev {11}else{83}
      let ix=if rev {91}else{11}
      if k>0 {pen(11,yy - 2,157,yy - 2,ac)}
      photo-box(ix,yy,66,43,k)
      micro(x,yy+1,[#page-number(k+1)  /  #labels.at(k)])
      paragraph(x,yy+9,74,44,k)
    }
  }
  pagebreak(weak:true)
  framed(bg,{
    if id=="fossi" and j==0 {
      // Keep the two programme dates together and the harbour view with its source.
      let (sat,sun,edition)=v.metrics
      heading(10.6,18,146,39pt)
      leadin(11,34,146,20,sz:12.8pt)
      slab(0,55,168,49,fg)
      mark(11,60,paper,[DOWN UNDERFLOW    /    #edition.value],sz:9pt)
      words(94,60,63,6,9pt,paper,align(right,edition.label),wt:600)
      pen(11,67,157,67,rgb("#a98e72"))
      pen(84,72,84,98,rgb("#a98e72"))
      for (k,d) in (sat,sun).enumerate() {
        let x=11+78*k
        banner(x,72,67,40pt,rgb("#ff995f"),upper(d.value))
        ribbon(x,90,15pt,paper,d.label)
      }
      let w=86
      let h=w*photo(pics.first().key).height/photo(pics.first().key).width
      artbox(11,112,w,pics.first())
      note(11,114+h,w,0)
      paragraph(103,112,54,63,0)
      pen(11,179,157,179,ac,t:.9pt)
      banner(11,191,44,21pt,ac,b.last().sub,face:sans,wt:800)
      passage(61,185,96,36,b.last().text,sz:11.4pt)
    } else if j==0 and id=="auc" {
      start()
      let c=rgb("#124568")
      // Twelve possible locations. The highlighted rectangle illustrates a choice, not a pin assignment.
      let w=5.55
      for row in range(4) { for col in range(3) {
        slab(11+col*(w+.7),56+row*(w+.7),w,w,if row==1 and col==1 {ac}else{c})
      }}
      banner(34,55,56,30pt,fg,[12 slots],face:"Barlow",wt:900)
      banner(98,55,59,30pt,ac,v.metrics.last().value,face:"Barlow",wt:900)
      words(34,68,59,12,10.5pt,fg,[#v.metrics.first().value × #v.metrics.at(1).value])
      words(98,68,58,12,10.5pt,fg,[One project at a time])
      micro(11,83,[ILLUSTRATION   /   ONE POSSIBLE SELECTION])
      artbox(11,90,100,pics.first())
      pen(116,90,157,90,ac)
      note(116,94,41,0)
      two(148,variant:1)
    } else if j==0 and id in ("chipyard","xiangshan","shakti") {
      start()
      let w=if id=="shakti" {88} else if id=="chipyard" {95} else {86}
      let high=w*photo(pics.first().key).height/photo(pics.first().key).width
      let top=if id=="xiangshan" {71} else {57}
      if id=="xiangshan" {
        micro(11,57,[YANQIHU    /    THE BOOT RECORD])
        pen(11,64,11+w,64,ac)
      }
      artbox(11,top,w,pics.first())
      note(11,top+high+2,w,0)
      let pos=18+w
      for (k,m) in v.metrics.enumerate() {
        let y=56+24*k
        let last=k==2
        point(pos,y,circle(fill:if last{ac}else{bg},radius:1.35mm,stroke:.75pt+ac))
        if not last {pen(pos+1.35,y+3,pos+1.35,y+23.6,ac,t:.68pt)}
        banner(pos+5,y,152 - pos,17pt,ac,m.value,face:"Barlow",wt:850)
        words(pos+5,y+8,152 - pos,14,9.8pt,fg,m.label)
      }
      two(131,variant:1)
    } else if j==0 and id=="lowrisc" {
      heading(11,18,146,34pt)
      leadin(11,34,145,20)
      artbox(0,55,168,pics.first())
      note(11,127,146,0)
      nums(11,137,46.5,0)
      two(159,variant:1)
    } else if j==0 and id=="tiny-tapeout" {
      heading(11,18,146,35pt)
      leadin(11,34,145,21)
      artbox(11,57,106,pics.first())
      note(11,130,145,0)
      for (i,q) in (([90],[in the room]),([75],[designs])).enumerate() {
        let y=58+i*35
        pen(122,y,157,y,ac,t:1.15pt)
        banner(122,y+4,35,41pt,ac,q.first())
        ribbon(122,y+23,11.3pt,fg,upper(q.last()))
      }
      two(142,variant:1)
    } else if j==0 and id=="openroad" {
      start()
      artbox(11,56,59,pics.first())
      note(11,103,59,0)
      banner(76,56,81,38pt,ac,[24 hours])
      passage(76,75,81,44,v.aside,sz:12.8pt,weight:550)
      two(125)
    } else if lead and id=="ihp" {
      if left {
        heading(11,18,146,34pt)
        leadin(11,34,145,19)
        filled(0,54,106,60,0)
        note(11,116,91,0)
        filled(108,54,49,38,1,align-y:0)
        note(108,85,49,1)
        years(126)
      } else {
        artbox(11,19,146,pics.first())
        note(11,94.5,146,0)
        heading(10.7,104,146,29pt)
        leadin(11,118,145,17,sz:11.7pt)
        nums(11,137,46.5,0)
        two(161,variant:2)
      }
    } else if lead and id=="lowrisc" {
      if left {
        heading(11,16,146,30pt)
        leadin(11,29,146,16,sz:11.4pt)
        artbox(16,46,136,pics.first())
        note(16,139,136,0)
        nums(11,148,46.5,0)
        two(169,variant:1)
      }else{
        start()
        triad(56,("SOFTWARE MODEL","RECONFIGURABLE LOGIC","RETURNED PARTS"))
      }
    } else if lead and id=="tiny-tapeout" {
      if left {
        start()
        triad(56,("TRY LOGIC","SEE THE DEVICES","COUNT SUBMISSIONS"))
      }else{
        start()
        stagger()
      }
    } else if lead and id=="openhw" {
      if left {
        start()
        for k in range(2) {
          let x=11+k*35
          artbox(x,62,24,pics.at(k))
          note(x,89,33,k)
        }
        artbox(88,55,68,pics.last())
        note(88,108,69,2)
        two(122)
      }else{
        start()
        caprow(55,40)
        years(110,level:1)
      }
    } else if lead and id=="chipyard" {
      if left {
        heading(11,16,146,30pt)
        leadin(11,30,144,15,sz:11.8pt)
        for (k,pic) in pics.enumerate(){
          let x=11+75*k
          filled(x,48,70,59,k,align-y:1)
          note(x,109,70,k)
        }
        for (k,n) in b.enumerate(){
          let y=121+k*25.2
          pen(11,y,157,y,ac)
          ribbon(11,y+4,12pt,ac,n.sub)
          passage(40,y+3,117,21,n.text,sz:10.6pt)
        }
      }else{
        heading(11,19,146,38pt)
        leadin(11,37,146,18)
        caprow(57,35)
        banner(11,107,147,22pt,ac,[SCµM-V   /   2.4 GHz TRANSCEIVER],face:"Barlow",wt:800)
        two(121)
      }
    } else if lead and id=="ac3e" {
      if left {
        start()
        artbox(11,56,104,pics.first())
        note(11,136,104,0)
        for (k,n) in ("DESIGN","FABRICATION","TEST").enumerate(){
          micro(121,59+k*26,page-number(k+1))
          ribbon(121,64+k*26,12pt,ac,n)
          words(121,70+k*26,36,10,11pt,fg,("Chile","Germany","Chile").at(k))
        }
        two(146,variant:1)
      }else{
        artbox(4,0,160,pics.first(),high:82,pin:.43)
        note(11,85,146,0)
        micro(11,96,[NOVEMBER 2026   /   TWO WORKSHOPS])
        heading(11,105,146,30pt)
        leadin(11,119,146,16)
        two(139,variant:2)
      }
    } else if lead and id=="fossi" {
      if left {
        heading(11,18,146,36pt)
        leadin(11,33,145,20)
        filled(11,55,99,66,0)
        note(11,124,101,0)
        banner(117,62,40,77pt,ac,[15])
        ribbon(117,93,11pt,fg,[SPONSORED])
        ribbon(117,99,11pt,fg,[SLOTS ON OFFER])
        for k in range(2){
          let x=11+k*76
          pen(x,140,x+70,140,ac,t:1.5pt)
          micro(x,145,("01   FABRICATION","02   EQUIPMENT").at(k))
          paragraph(x,155,70,65,k)
        }
      }else{
        heading(11,20,146,39pt)
        artbox(11,40,146,pics.first())
        note(11,85,146,0)
        leadin(11,97,145,23,sz:14pt)
        two(123)
      }
    } else if lead and id=="ishi-kai" {
      if left {
        start()
        filled(11,55,94,63,0)
        note(11,120,94,0)
        nums(111,56,46,23,horizontal:false)
          two(144,variant:1)
      }else{
        start()
        triad(56,("MICROSCOPE","CARRIER","WIRE BONDS"))
      }
    } else if lead and id=="xiangshan" {
      if left {
        start()
        artbox(11,56,53,pics.first())
        note(11,127,55,0)
        banner(73,56,83,42pt,ac,[2 GHz])
        micro(73,75,[TYPICAL PROCESS CORNER])
        for (k,m) in v.metrics.enumerate(){
          let y=84+14*k
          pen(73,y,157,y,ac)
          ribbon(73,y+3,14pt,fg,m.value)
          words(99,y+3,58,10,9.8pt,fg,m.label)
        }
        two(142)
      }else{
        artbox(11,20,146,pics.first())
        note(11,85,146,0)
        heading(11,96,146,32pt)
        leadin(11,112,143,21)
        two(136)
      }
    } else if lead and id=="shakti" {
      if left {
        start()
        for k in range(2){
          let x=11+k*76
          artbox(x+10,54,50,pics.at(k))
          note(x,90,70,k)
        }
        micro(11,101,[SAME IMAGE WIDTH   /   PHYSICAL SIZES MAY DIFFER])
        years(111,level:1)
      }else{
        start()
        stagger()
      }
    } else if v.type=="opening" {
      let tall=kind==0 or kind==2
      let w=calc.min(photo(pics.first().key).width*size-limit,if tall {168} else {143})
      let ht=calc.min(photo(pics.first().key).height*size-limit, if tall {93} else {80})
      let y=if tall {0}else{54}
      artbox((168 - w)/2,y,w,pics.first(),high:ht,pin:if id=="openhw" {.19}else{.5})
      if pulp-start {
        let im=pics.first()
        put(12.5,ht+2.5,143,[
          #text(size:8.65pt,weight:500,fill:fg,im.caption)
          #h(.6mm)#photo-line(im.key,photo(im.key).by,c:ac,size:8.65pt)
          #h(1fr)#link(v.refs.find(x=>x.name=="News archive").url,anchor(text(size:8.65pt)[News archive],ac))
        ])
      } else {note(11,y+ht+2,146,0)}
      if pulp-start {
        heading(10.5,ht+15,147,40pt)
        leadin(11,ht+35,138,17,sz:14.7pt)
        two(ht+55,variant:1)
      } else if tall {
        heading(10.5,ht+18,147,36pt)
        leadin(11,ht+34,144,21)
        two(ht+56,variant:1)
      }else{
        start()
        two(y+ht+13,variant:2)
      }
    }else if v.type=="dates" {
      start()
      caprow(56,42)
      let base=114
      pen(12.4,base+1,12.4,base+82,ac,t:.7pt)
      for (k,row) in b.enumerate(){
        let y=base+k*27
        point(11,y,circle(radius:1.4mm,fill:ac))
        banner(17,y,28,15pt,ac,row.sub,face:if kind==0 {"Kalam"}else{"Barlow"},wt:700)
        passage(49,y,108,25,row.text,sz:10.4pt)
      }
    }else if v.type=="notebook" {
      start()
      let w=if id=="shakti" {45} else {68}
      photo-box(11,56,w,53,0)
      pen(16+w,56,157,56,ac,t:2pt)
      passage(16+w,62,141 - w,54,v.aside,sz:14pt,weight:600,col:ac)
      two(126)
    }else if v.type=="sequence" {
      start()
      triad(56,("TRANSFER","MEMORY BANKS","GAPUINO"))
    }else if v.type=="portraits" {
      start()
      for (i,n) in b.enumerate(){
        let y=56+i*83
        let x=if i==0 {11} else {114}
        pen(11,y,157,y,ac)
        photo-box(x,y+6,43,34,i)
        paragraph(if i==0 {62}else{11},y+7,95,70,i)
      }
    }else if v.type=="pairs" {
      start()
      stagger()
    }else if final {
      if kind==0 {
        caprow(10,58)
        heading(11,92,146,33pt)
        leadin(11,107,143,19)
        two(131,variant:1)
      }else if kind==1 {
        start()
        caprow(57,54)
        two(125)
      }else if kind==2 {
        start()
        if pics.len()==2 {caprow(55,51)}else{photo-box(11,55,146,51,0)}
        two(121,variant:2)
      }else{
        start()
        stagger(y:53)
      }
    }else if id=="chipyard" and j==3 {
      start()
      artbox(11,57,68,pics.first())
      note(11,77,68,0)
      for (k,val) in v.metrics.enumerate() {
        let y=56+k*20
        pen(85,y,157,y,ac)
        ribbon(85,y+4,14pt,ac,val.value)
        words(85,y+11,72,8,10.1pt,fg,val.label)
      }
      two(122)
    }else if v.type in ("panorama","focus") {
      let stacked=v.type=="focus" or id in ("openroad","shakti","xiangshan")
      start()
      if stacked {
        photo-box(11,56,84,72,0)
        nums(101,57,56,27,horizontal:false)
        two(145,variant:if kind==0 or kind==3 {1}else{2})
      }else{
        let p=photo(pics.first().key)
        let w=calc.min(146,p.width*size-limit,64*p.width/p.height)
        let h=w*p.height/p.width
        let px=(168 - w)/2
        artbox(px,54,w,pics.first())
        note(px,56+h,w,0)
        nums(11,127,46.5,0)
        two(151,variant:1)
      }
    }else if v.type=="wide" and id in ("openhw","tiny-tapeout","ac3e","fossi","ishi-kai","shakti","auc") {
      let p=photo(pics.first().key)
      let w=calc.min(146,p.width*size-limit,78*p.width/p.height)
      let h=w*p.height/p.width
      let col=146 - w
      if col>=35 {
        heading(11,18,146,33pt)
        artbox(11,36,w,pics.first())
        note(11,38+h,w,0)
        pen(16+w,36,157,36,ac,t:1.6pt)
        passage(16+w,41,col - 5,83,linked.intro,sz:12.2pt,weight:600)
        two(132,variant:1)
      } else {
        artbox(11,if left {14.5} else {8},w,pics.first())
        note(11,(if left {16.5} else {10})+h,w,0)
        heading(11,26+h,146,31pt)
        leadin(11,39+h,146,21,sz:12pt)
        two(62+h,variant:1)
      }
    }else{
      start()
      if id in ("ac3e","fossi","shakti","ishi-kai") {
        photo-box(11,55,146,75,0)
        two(145)
      }else{
        photo-box(11,55,146,80,0)
        two(151,variant:1)
      }
    }
  })
}
#let station(id,article) = {
  let r=item(id)
  city-page(r)
  for (j,v) in article.pages.enumerate() {
    if id=="pulp" and j in (1,2) {pagebreak(weak:true);press(r,v,j)}
    else if id in ("openroad","wafer-space","auc") and j in (3,4) {
      pagebreak(weak:true)
      (openroad:inspect,wafer-space:production,auc:studio).at(id)(r,if id=="auc" {annotated(v,rgb("#8d2717"))} else {v},j)
    } else {series(r,v,j)}
  }
}
