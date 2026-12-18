#import "../layout.typ": *
#let index = item("contents")
#let feature = item(issue.cover_story)
#let tints = (briefs:rgb("#bd2228"),feature:plum,classroom:sea,tools:ink,deep-dive:rgb("#185373"),
  workshop:rgb("#005879"),hardware:rgb("#14774b"),community:rgb("#006349"))
#let row(entry) = {
  let tone = tints.at(entry.template, default: plum)
  rule(color:plum,weight:.55pt)
  v(1.8mm)
  jump(entry,grid(columns:(14mm,1fr),gutter:2mm,
    display(21pt,page-number(entry.page),color:tone),
    [
      #label(entry.section, size:10pt,color:tone)
      #v(1.4mm)
      #display(15pt,entry.title)
      #v(1mm)
      #text(size:9.5pt,entry.deck)
    ]))
  v(3mm)
}
#page-body([Front Matter], index.title,fill:rgb("#f7eff9"))[
  #display(52pt,upper(index.title))#h(1fr)#display(30pt,issue.id,color:plum)
  #v(3mm)
  #jump(feature,block(width:100%,height:78mm,fill:plum,clip:true)[
    #point(52,-6,rotate(-13deg,picture(cover-art.die, width: 96mm, height: 96mm, fit: "contain")))
    #point(4,4,label(feature.section,color:gold,size:11pt))
    #point(4,13,display(57pt,page-number(feature.page),color:white))
    #point(4,35,block(width:39mm,text(size:13pt,weight:700,fill:white,feature.title)))
    #point(4,64,label([Choose a layer],color:gold))
  ])
  #v(4mm)
  #for entry in stories.slice(0,4) {row(entry)}
  #v(1fr)
  #rule(color:plum)
  #v(1mm)
  #label([On the cover])
  #small[#cover-credit[Chip layout © #cover-owner.] The feature uses a teaching diagram. Credits on page #page-ref("back").]
]
#pagebreak(weak:true)
#page-body([Front Matter], [From the editor],fill:rgb("#f7eff9"))[
  #grid(columns:(1fr,1fr,1fr,1fr),gutter:gutter,
    block(width:100%,height:38mm,fill:white,align(horizon,picture("disk",width:100%))),
    picture("diode",width:100%,height:38mm),
    picture("pico",width:100%,height:38mm),
    block(width:100%,height:38mm,clip:true)[#place(top+left,picture("poppy",width:31mm,height:46.6mm))])
  #v(1.2mm)
  #grid(columns:(1fr,1fr,1fr,1fr),gutter:gutter,
    ..("disk","diode","pico","poppy").map(id=>small[#byline(id)]))
  #v(2.2mm)
  #for entry in stories.slice(4) {row(entry)}
  #v(1fr)
  #rule(color:plum,weight:1.2pt)
  #v(2.5mm)
  #pair([
    #display(18pt,[FROM THE EDITOR])
    #v(1.4mm)
    A square of colored lines can feel like a secret language. Start with a question small enough to answer. Where does this wire go? What changes when I hide a layer?

    On another page our rover asks a similar question of a maze. Try drawing its path before reading the solution. Your first guess is worth keeping.
  ],[
    #subhead(issue.title)
    *Open Silicon Monthly* is a free PDF magazine for students and makers. This English prototype brings together eight ways to explore an idea, from a dated dispatch to a working simulation.

    The R1 spotlight adds an independent tour of six designs. Original figures retain upstream rights. Sources are linked throughout.
  ])
]
