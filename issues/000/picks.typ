// SPDX-License-Identifier: MIT
#import "layout.typ": *
#let cards = item("boards")
#let line-up = cards.chapters
#let selection = item("selector")
#let guide = item("annual-picks")
#let news = rgb("#161a18")
#let linen = rgb("#f5f1da")
#let dew = rgb("#e8f1e4")
#let volt = rgb("#d9fc21")
#let photo-id(key) = if key in ("th1520","k3-kit") {key} else {"pick-"+key}
#let bnum(b) = page-number(b.number)
#let shade(b) = rgb("#"+b.tone)
#let get-board(key) = line-up.find(p=>p.key==key)
#let board-page(b) = cards.page + b.offset
#let to(n,body) = link((page:n,x:0pt,y:0pt),body)
#let see(b,body) = to(board-page(b),body)
#let film(k,w) = picture(photo-id(k),width:w)
#let f-credit(k, tone:news, short:false) = {
  let f = find-art(photo-id(k))
  let url = f.source_url
  let who = if short { f.at("creator",default:f.credit_text) } else { f.credit_text }
  text(size:8.3pt,fill:tone)[#link(url,who) / #link(f.license_url,f.license)]
}
#let letter(t,s:9pt,c:news) = text(font:mono,size:s,fill:c,top-edge:"cap-height",bottom-edge:"baseline",t)
#let giant(t,s:36pt,c:news) = big("Anton",s,t,color:c)
#let photographs = credit.filter(f =>
  "download_url" in f and (f.used_in.contains("annual-picks") or f.used_in.contains("boards") or f.used_in.contains("espressif")))

#let photo-view(k) = {
  let original = photographs.find(f => k in f.at("views", default: (:)))
  let v = original.views.at(k)
  let dir = original.path.split("/").slice(0, -1).join("/")
  v + (original: original, path: "/" + dir + "/view-" + k + ".svg",
       ratio: v.box.at(2) / v.box.at(3), canvas: v.box.map(str).join(" "))
}

#let cut(k, w) = {
  let f = photo-view(k)
  // Include the unmodified source in Typst's dependency report as well.
  assert(read("/" + f.original.path, encoding: none).len() > 0)
  image(f.path, alt: f.original.title, width: w, height: w / f.ratio, fit: "contain")
}

// Every contour is a separate movable photograph. Offsets are millimeters relative to its center.
#let on-desk(k, x, y, w, tilt, shade:true) = {
  let h = w / photo-view(k).ratio
  let dx = (x - w/2)*1mm
  let dy = (y - h/2)*1mm
  if shade {
    for n in range(10) {
      let r = n * .23mm
      place(top+left, dx:dx+.8mm - r, dy:dy+1.5mm - r,
        rotate(tilt,image(bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='"+photo-view(k).canvas+"'><path fill='" + "#261906" + "' fill-opacity='.031' d='"+photo-view(k).outline+"'/></svg>"),width:w*1mm+2*r,height:h*1mm+2*r,fit:"stretch")))
    }
  }
  place(top+left,dx:dx,dy:dy,rotate(tilt,cut(k,w*1mm)))
}
#let mark(ch) = {
  show heading: it => []
  place(top+left,heading(level:1,bookmarked:true,ch.title))
}

// These three prompts are shared between the directory and all board entries.
#import "/templates/journal.typ": journal
#let track(b)=if b.key in ("lpi","vf-lite","bpi","duo"){("LINUX","#176156")}else if b.key in ("k3","k230"){("VISION","#7e3723")}else if b.key=="xiao"{("RADIO","#3a6324")}else{("MCU","#503578")}
#let top-line(b,accent,follow) = [
  #profile-line(bnum(b), b.brand+" / "+b.best, accent,
    light: accent==shade(b) or accent==news)
]
#let proof-row(b,accent,fg) = {
  let tested = b.grade in ("GOOD","BASIC")
  let chip = if tested {"RuyiSDK"} else {b.grade}
  let note = if tested {b.result+"   /   "+b.grade} else {b.result}
  let dest = if tested {"picks-matrix"} else {b.community}
  v(1fr)
  rule(color:accent,weight:.85pt)
  v(2mm)
  block(width:frame)[
    #text(size:9pt,weight:700,fill:fg)[#source(dest)[#chip    /    #note]]
    #h(1fr)#letter(b.checked,s:8.35pt,c:accent)
  ]
  v(2.3mm)
  block(width:frame)[
    #text(size:9pt,fill:fg)[#source(b.history,b.year)#h(3.1mm)#source(b.official,strong[Board guide])#h(3.1mm)#source(b.community,strong(b.support))]
    #h(1fr)#to(selection.page,label([All boards  /  #selection.page],color:accent,size:9.3pt))
  ]
}
#let board(b,body,follow:false,paper:white,dark:false,accent:none) = {
  let fg = if dark {white} else {news}
  let ink2 = if accent==none {shade(b)} else {accent}
  journal("boards",[Blit Picks 2026],b.name,fill:paper,dark:dark,tint:ink2)[
    #point(0,-4.6,block(width:136mm)[
      #label([Try  /  #b.first],color:ink2,size:9pt)
      #h(1fr)#text(size:9.2pt,weight:600,fill:fg)[#b.limit]
    ])
    #set text(fill:fg)
    #set par(leading:5.25pt,spacing:4.1pt)
    #if not follow {mark(b)}
    #top-line(b,ink2,follow)
    #body
    #proof-row(b,ink2,fg)
  ]
}
#let heading(line,tone) = {
  display(13.5pt,upper(line),color:tone)
  v(1.6mm)
}
#let data-strip(b,fg:news,accent:none) = {
  let a = if accent==none {shade(b)} else {accent}
  rule(color:a,weight:.7pt)
  v(2.3mm)
  grid(columns:(1fr,1fr,1fr),gutter:3mm,
    ..(("PROCESSOR",b.chip),("MEMORY",b.ram),("STORAGE",b.storage)).map(t=>[
      #letter(t.first(),s:8.3pt,c:a)
      #v(1.2mm)
      #display(12.5pt,t.last(),color:fg)
    ]))
  v(2.3mm)
  rule(color:a,weight:.7pt)
}
#let stop(n,h,body,accent:news,fg:news) = {
  grid(columns:(10mm,1fr),column-gutter:2.6mm,
     display(19pt,n,color:accent),[
      #display(13.5pt,h,color:fg)
      #v(1.55mm)
      #body
    ])
}
#let panel(b,body,fill:news,highlight:volt,fg:white) = block(inset:3mm,fill:fill,width:frame)[
  #label([FIRST PROJECT   /   #b.first],size:10.2pt,color:highlight)
  #v(1.5mm)
  #text(size:9.6pt,fill:fg,body)
]
