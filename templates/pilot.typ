// SPDX-License-Identifier: MIT
#import "components.typ": *

// Full trim. All coordinates are millimetres. Fit by composition, never by clipping copy.
#let plate(ground, body) = {
  set page(margin:0mm,fill:ground)
  set text(font:sans,top-edge:"cap-height",bottom-edge:"baseline",hyphenate:false)
  set par(leading:4pt,spacing:0pt,justify:false)
  block(width:168mm,height:252mm,above:0pt,below:0pt,body)
}
#let slab(x,y,w,ht,c)=point(x,y,rect(width:w*1mm,height:ht*1mm,fill:c,stroke:none))
#let pen(x,y,u,v,c,t:.65pt)=point(x,y,line(end:((u - x)*1mm,(v - y)*1mm),stroke:t+c))
#let put(x,y,w,obj)=point(x,y,block(width:w*1mm,above:0pt,below:0pt,obj))
#let words(x,y,w,high,sz,c,body,wt:400,lead:.40em,face:sans)=context {
  let trial=block(width:w*1mm,above:0pt,below:0pt,breakable:false)[
    #set text(font:face,size:sz,weight:wt,fill:c,hyphenate:false,top-edge:"cap-height",bottom-edge:"baseline")
    #set par(leading:lead,spacing:0pt,justify:false)
    #body
  ]
  let used=measure(trial).height
  assert(used<=high*1mm,message:"Long copy on "+repr(counter(page).get().first())+" at "+repr((x,y))+" needs "+repr(used/1mm)+" mm")
  point(x,y,trial)
}
#let banner(x,y,w,sz,c,body,face:"Anton",wt:400)=context {
  let test=big(face,sz,body,color:c,weight:wt)
  let width=measure(test,width:900mm).width
  let size=calc.min(sz,sz*(w*1mm/width))
  point(x,y,box(big(face,size,body,color:c,weight:wt)))
}
#let slug(body,c,sz:8.4pt)=text(font:mono,size:sz,fill:c,weight:600,ligatures:false,body)
#let mark(x,y,c,s,sz:8.4pt)=point(x,y,box(slug(s,c,sz:sz)))
#let ribbon(x,y,sz,c,t)=point(x,y,box(display(sz,t,color:c)))
#let folio-line(left-leaf,section,colour,accent,folio-y:240) = context {
  let pg=counter(page).get().first()
  let number=display(12pt,str(pg),color:accent)
  put(11,folio-y,146,[
    #if left-leaf [#number #h(3mm)]
    #label([Blit   /   Open Silicon Monthly],color:colour,size:8.4pt)
    #h(1fr)
    #slug(section,colour,sz:8pt)
    #if not left-leaf [#h(3mm)#number]
  ])
}
