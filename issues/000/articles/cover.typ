#import "../layout.typ": *

#let u = 168mm / 644
#let at(x, y, body) = place(top + left, dx: x * u, dy: y * u, body)
// Keep the established optical fit for the masthead strips, main title and folio.
#let hit(x, y, w, h, msg, weight: 700, color: ink) = at(x, y,
  scale(x: w * u, y: h * u, reflow: true, box(display(14pt, msg, color: color, weight: weight))))
#let feature = item(issue.cover_story)
#let title = title-parts(feature, feature.break_after)
#let band = 406 * u
#let column = 184 * u
#let indent = 10 * u

#set page(fill: lilac)
#at(0, 0, rect(width: 168mm, height: 156*u, fill: plum))
#hit(19, 10, 296, 12, "OPEN SILICON  /  RTL, EDA, boards & robots", color: gold)
#at(16, 31, image("../assets/blit.svg", width: 352*u, alt: issue.brand))
#at(383, 42, circle(radius: 49*u, fill: rgb("#372963")))
// Keep the robot and its watermark in the same frame.
#at(359, 49, picture(cover-art.robot, width: 146*u))
#at(491, 68, label([Robots], size: 16pt, color: white))
#at(491, 93, display(14.5pt, [A face in pixels], color: white, weight: 700))
#at(0, 156, rect(width: 168mm, height: 27*u, fill: rgb("#20192b")))
#hit(19, 163, 168, 12.5, "THE OPEN SILICON ISSUE", color: gold)
#at(0, 163.8, block(width: 168mm, align(center,
  jump(feature, label([Cover Story   /   #page-number(feature.page)], size: 11pt, color: white)))))
#hit(455, 164, 170, 10.5, str(issue.expected_pages)+" PAGES  /  EIGHT DEPARTMENTS", color: gold)
#hit(18, 189, if title.first().len() > 10 {604} else {318}, 79, title.first(), weight: 900)
#hit(16, 278, 418, 77, title.last(), weight: 900)
#at(16, 381, picture(cover-art.die, width: band, height: band, fit: "contain"))

// The rail has one measure. Continuation lines align with the first word.
#let reading-list(heading, entries, gap: 11pt) = block(width: column)[
  #set par(leading: 4.5pt, spacing: 0pt)
  #set text(size: 11.5pt, hyphenate: false, top-edge: "cap-height", bottom-edge: "baseline")
  #label(heading, size: 12.5pt)
  #v(4mm)
  #grid(columns: (indent, 1fr), row-gutter: gap,
    ..entries.enumerate().map(((i, entry)) => (
      pad(top: 1.02mm, rect(width: 4*u, height: 4*u, fill: plum)),
      if calc.even(i) { display(12.5pt, entry, weight: 700) } else { entry }
    )).flatten())
]
#let rail = block(width: column, breakable: false)[
  #pad(left: indent)[
    #set par(leading: 4.25pt, spacing: 0pt)
    #label([How to read \ a chip layout], size: 14.5pt)
    #v(2.7mm)
    #text(size: 10.5pt)[A visual guide to the \ patterns in silicon.]
  ]
  #v(7.1mm)
  #reading-list([Layout lab], (
    [Find the pad ring],
    [Spot repeated blocks],
    [Toggle metal layers],
    [Follow a signal],
  ))
  #v(4.7mm)
  #let cross = block(width: 40*u, height: 40*u)[
    #place(left + horizon, rect(width: 40*u, height: 9*u, fill: plum))
    #place(center + top, rect(width: 9*u, height: 40*u, fill: plum))
  ]
  #{
    let story = item("retrosoc")
    jump(story, grid(columns:(27*u,1fr),gutter:2mm,align:horizon,
      scale(65%,reflow:true,cross),
      [
        #set par(leading:3pt)
        #display(11.3pt,[The retroSoC R1 Family],color:plum)
        #v(1.6mm)
        #text(size:9.5pt)[Six designs. One open platform.]
        #v(1.5mm)
        #label([Page #story.page],size:9pt)
      ]))
  }
  #v(4.7mm)
  #reading-list([On the bench], (
    [Make an LED blink #box[in Verilog]],
    [Find a path with #box[A\* search]],
    [Verify an RTL #box[agent’s work]],
    [Three EDA tools],
    [Tour the Pico],
    [Open silicon roundup],
    [Build a robot #box[that can move]],
  ), gap: 13.5pt)
]
#at(442, 278, context {
  assert(measure(rail).height <= 650*u, message: "Reflow the cover reading list before the footer.")
  rail
})

#at(16, 798, line(length: band, stroke: .55pt + plum))
#at(16, 806, block(width: band)[
  #label(cover-owner, size: 9.5pt)
  #h(1mm)#text(size: 9.5pt)[Chip layout, full view]
  #h(1fr)
  #let notice = text(size: caption-size, fill: plum, weight: 700)[Cover images © #cover-owner]
  #if proof { jump(item("back"), notice) } else { cover-credit(notice) }
])
#at(48, 829, rotate(-5deg, picture(cover-art.board, width: 99*u, height: 85*u, fit: "contain")))
#at(222, 826, picture(cover-art.pixels, width: 157*u, height: 91*u, fit: "contain"))
#at(14, 922, box(width: 169*u, align(center, small[*ECOS development board*])))
#at(210, 922, box(width: 181*u, align(center, small[*A greeting in pixels*])))
#hit(19, 946, 174, 8, "BLIT   /   OPEN SILICON MONTHLY")
#hit(582, 946, 45, 8, "ISSUE " + issue.id)
