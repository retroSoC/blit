#import "../layout.typ": *

// Cover positions use millimetres. Arrow tips are fractions of the uncropped ECOS plate.
#let lime = rgb("#D9FC21")
#let aqua = rgb("#00E5E5")
#let paper = rgb("#FAF9F4")
#let feature = item(issue.cover_story)
#let story = item("retrosoc")
#let robots = item("community")
#let die-w = 117
#let die-h = die-w * 1788 / 1796
#let die-x = (168 - die-w) / 2
#let die-y = 26.6
#let mark-width = 168mm * 352 / 644
#let mm(p) = (p.at(0)*1mm, p.at(1)*1mm)
#let at(x, y, body) = place(top + left, dx:x*1mm, dy:y*1mm, body)
#let index-type(size, body, tracking:0pt) = text(font:mono, size:size, tracking:tracking, body)
#let callout(x, y, width, name, size:15pt) = at(x,y,
  block(width:width*1mm, align(center, text(size:size,tracking:.3pt,name))))

#set page(fill: black)
#set text(fill:white, top-edge:"cap-height", bottom-edge:"baseline", hyphenate:false)
#set par(leading:4pt,spacing:0pt)

// Balance the gaps between three natural widths on a shared baseline.
#at(6,3.2,box(width:156mm)[
  #index-type(9.5pt,[OPEN SILICON MONTHLY],tracking:1.35pt)
  #h(1fr)
  #text(fill:lime,stretch:87.5%,size:10.5pt,weight:700,tracking:.45pt)[INAUGURAL ISSUE · SPECIAL EDITION]
  #h(1fr)
  #index-type(10pt,[ISSUE #issue.id],tracking:1.45pt)
])

#at(die-x,die-y,picture(cover-art.die,width:die-w*1mm))
#callout(16,13.1,30,[PLL],size:16pt)
#callout(88,13.1,53,[RAM MACROS],size:16pt)
#callout(1,76.2,23.5,[STANDARD \ CELLS],size:12.6pt)
#callout(51,149.7,44,[PAD RING],size:15.5pt)

// The short second strokes bend back from each tip, like an open pen nib.
#let arrow(start, ctrl, approach, target, wing-a, wing-b) = {
  let tip = (die-x + target.first()*die-w, die-y + target.last()*die-h)
  let offset(delta) = mm((tip.first()+delta.first(), tip.last()+delta.last()))
  for (color, weight) in ((rgb("#00000065"),1.14mm),(aqua,.77mm)) {
    place(top + left, curve(
      curve.move(mm(start)),
      curve.cubic(mm(ctrl),offset(approach),mm(tip)),
      curve.move(offset(wing-a)),curve.line(mm(tip)),curve.line(offset(wing-b)),
      stroke:(paint:color,thickness:weight,cap:"round",join:"round")))
  }
}
#arrow((31,20.9),(31.1,30.5),(-9.7,-7),(.18,.18),(-4.0,-.3),(-1.4,-3.8))
#arrow((108,20.8),(101,27.1),(-.6,-9.6),(.60,.20),(-2.2,-3.4),(2.6,-3.2))
#arrow((13,88.4),(29.4,106.5),(-16.5,13.5),(.43,.52),(-4.8,.4),(-1.4,4.6))
#arrow((70.7,147.5),(73.1,146),(-1.1,2.7),(.44,.97),(-3.6,1.9),(.85,3.75))

// Same image, same aspect ratio. Leave a sliver of black beyond the corner.
#let lens = 55mm
#let zoom = 2.05
#at(104.5,103.5,circle(radius:lens/2,stroke:1.7mm+rgb("#00000075")))
#at(104.5,103.5,block(width:lens,height:lens,radius:50%,fill:black,clip:true)[
  #place(top+left,dx:lens - 5.4mm - die-w*zoom*1mm,dy:lens - 8mm - die-h*zoom*1mm,
    picture(cover-art.die,width:die-w*zoom*1mm,height:die-h*zoom*1mm,fit:"contain"))
])
#at(104.5,103.5,circle(radius:lens/2,stroke:.9mm+lime))
#at(6.2,157.4,index-type(10.5pt,cover-credit[© #cover-owner  /  Full layout]))

// Let rehearsal headlines choose a smaller natural type size without distorting glyphs.
#at(5.4,164.5,context {
  let title = upper(feature.title)
  let width = measure(width:1000mm,display(64pt,title)).width
  let size = 64pt * calc.min(1, 153mm / width)
  jump(feature,box(display(size,title,color:paper)))
})
#at(6.2,184.4,jump(feature,text(size:15.6pt)[How to read a chip layout #h(5mm) / #h(4.5mm) #index-type(14.5pt,page-number(feature.page))]))

// Tint this instance only. The back cover uses the original white SVG.
#let logo = read("/"+find-art("wordmark").path).replace("fill=\"white\"", "fill=\"#D9FC21\"")
#at(6.3,199.6,image(bytes(logo),format:"svg",width:mark-width,alt:issue.brand))
#at(119,185.6,jump(robots,picture("robot-outline",width:42.5mm)))
#at(120,223.3,jump(robots,block(width:42mm)[
  #display(18.5pt,[ROBOTS],color:white)
  #v(1.6mm)
  #text(size:15.5pt)[A face in pixels]
]))
#at(6.2,241.7,box(width:155.6mm)[
  #jump(story,text(size:12.6pt,tracking:.25pt)[#story.title #h(3.8mm) / #h(3.5mm) #index-type(12pt,page-number(story.page))])
  #h(1fr)#index-type(11.3pt,[#issue.expected_pages PAGES],tracking:.96pt)
])
