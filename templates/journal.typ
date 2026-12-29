// SPDX-License-Identifier: MIT
#import "components.typ": *
#let journal(style,section,name,body,fill:white,tint:none,dark:false)={
 let outer=context {
   let p=counter(page).get().first()
   let verso=calc.even(p - counter("standalone-plate").get().first())
   let c=if dark {white}else{rgb("#15272d")}
   let accent=if tint!=none {tint}else{c}

   let file=style in ("tool","ecc","r1","studio","factory","hardware")
   let side-key=if verso {4.5} else {160.5}
   if style=="news" {
     point(16,5.8,rect(width:136mm,height:.9mm,fill:accent))
   }else if style=="cover" {
     for i in range(10){point(side-key,19+i*3,rect(fill:accent,width:if calc.rem(i,3)==0{3mm}else{1.5mm},height:.55mm))}
   }else if style=="workshop" {
     point(if verso {10}else{158},0,line(end:(0pt,252mm),stroke:.45pt+rgb("#e39485")))
     for y in range(30,225,step:28) {point(side-key,y,circle(radius:1.1mm,fill:rgb("#aed1e2")))}
   }else if style=="class" {
     for k in range(6){point(side-key,20+k*4.6,circle(radius:1.2mm,fill:if k==3{rgb("#e46c23")}else{accent}))}
   }else if style=="maker" {
     for i in range(4) {for j in range(4) {if calc.odd(i+j){point(side-key - 1+i*1.45,6+j*1.45,rect(width:1.25mm,height:1.25mm,fill:accent))}}}
   }else if file{
     point(if verso{0}else{164},0,rect(width:4mm,height:if style=="r1"{14mm}else{36mm},fill:accent))
   }
   point(16,if style=="news"{9}else{7},block(width:136mm)[
     #if file {
       text(font:mono,size:8.7pt,weight:600,fill:c)[#upper(section)   /   #name]
     }else{
       label(section,color:accent,size:10pt)
       h(2.6mm)
       text(size:9pt,fill:c,name)
     }
     #h(1fr)#label([BLIT  /  #if style=="tool" [LAB] else if style=="maker" [BUILD] else [000]],size:9pt,color:accent)
   ])
   point(16,239,block(width:136mm)[
     #line(length:100%,stroke:.56pt+c)
     #v(1.2mm)
     #let number=display(11pt,page-number(p),color:accent)
     #let imprint=label([Blit  /  Open Silicon Monthly],size:8.5pt,color:c)
     #if verso [#number #h(1fr)#imprint]else[#imprint #h(1fr)#number]
   ])
 }
 set page(margin:(x:16mm,top:18mm,bottom:18mm),fill:fill,background:outer)
 body
}
