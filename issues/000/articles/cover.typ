#import "../layout.typ": *
#let u = 168mm / 644
#let at(x, y, body) = place(top + left, dx: x * u, dy: y * u, body)
#let hit(x, y, w, h, msg, weight: 700, color: ink) = at(x, y,
  scale(x: w * u, y: h * u, reflow: true, box(display(14pt, msg, color: color, weight: weight))))
#let note(x, y, w, h, msg) = at(x, y, scale(x: w * u, y: h * u, reflow: true,
  box(text(size: 13pt, fill: ink, top-edge: "cap-height", bottom-edge: "baseline", msg))))
#let art(id, w, h) = {
  let key = if proof { "private-" + id } else { (board: "pico", pixels: "poppy").at(id, default: id) }
  let a = credit.find(a => a.id == key)
  if not proof and id == "pixels" {
    return block(width: w*u, height: h*u, clip: true)[
      #place(top+left, dx: -8*u, dy: 0pt, picture("poppy", width: (w+16)*u, height: (w+16)*u*4256/2832))
    ]
  }
  image("/" + a.path, width: w*u, height: h*u, fit: if not proof and id in ("pixels", "board") {"cover"} else {"contain"}, alt: a.title)
}
#set page(fill: lilac)
#at(0, 0, rect(width: 168mm, height: 156*u, fill: plum))
#hit(19, 10, 296, 12, "OPEN SILICON  /  RTL, EDA, boards & robots", color: gold)
#at(16, 31, image("../assets/blit.svg", width: 352*u, alt: issue.brand))
#at(383, 42, circle(radius: 49*u, fill: rgb("#372963")))
#at(370, 53, art("robot", 123, 78))
#hit(491, 69, 85, 16, "ROBOTS", color: white)
#hit(491, 94, 125, 15, if proof {"A face in pixels"} else {"Meet Poppy"}, color: white)
#at(0, 156, rect(width: 168mm, height: 27*u, fill: rgb("#20192b")))
#hit(19, 163, 168, 12.5, "THE OPEN SILICON ISSUE", color: gold)
#at(0, 162, block(width: 168mm, align(center, text(fill: white, weight: 700, size: 10.6pt, issue.title))))
#hit(455, 164, 170, 10.5, if proof {"LOCAL PROOF  /  BLIT 000"} else {str(issue.expected_pages)+" PAGES  /  EIGHT DEPARTMENTS"}, color: gold)
#let title = title-parts(item(issue.cover_story), item(issue.cover_story).break_after)
#hit(18, 189, if title.first().len() > 10 {604} else {318}, 79, title.first(), weight: 900)
#hit(16, 278, 418, 77, title.last(), weight: 900)
#hit(452, 274, 131, 17, "HOW TO READ", color: plum)
#hit(452, 299, 139, 17, "A CHIP LAYOUT", color: plum)
#note(451, 325, 140, 12, "A visual guide to the")
#note(451, 342, 127, 12, "patterns in silicon.")
#at(16, 381, art(if proof { "die" } else { "map" }, 406, 406))
#hit(442, 382, 89, 14, "LAYOUT LAB", color: plum)
#let bullet(y, w, msg, bold: false, dot: true) = {
  if dot { at(442, y+7, rect(width: 4*u, height: 4*u, fill: plum)) }
  if bold { hit(452, y, w, 15.2, msg) } else { note(452, y, w, 14.6, msg) }
}
#bullet(410, 139, "Find the pad ring", bold: true)
#bullet(437, 176, "Spot repeated blocks")
#bullet(465, 149, "Toggle metal layers", bold: true)
#bullet(492, 127, "Follow a signal")
#at(443, 536, rect(width: 40*u, height: 9*u, fill: plum))
#at(458.5, 520.5, rect(width: 9*u, height: 40*u, fill: plum))
#hit(442, 581, 107, 14, "ON THE BENCH", color: plum)
#bullet(609, 137, "Make an LED blink", bold: true)
#bullet(629, 77, "in Verilog", bold: true, dot: false)
#bullet(658, 146, "Find a path with")
#bullet(678, 121, "A* search", dot: false)
#bullet(706, 125, "Verify an RTL", bold: true)
#bullet(726, 134, "agent’s work", dot: false, bold: true)
#bullet(755, 148, "Three EDA tools")
#bullet(785, 130, "Tour the Pico", bold: true)
#bullet(814, 128, "Open silicon")
#bullet(834, 93, "roundup", dot: false)
#bullet(862, 150, "Build a robot", bold: true)
#bullet(882, 152, "that can move", dot: false, bold: true)
#at(17, 798, line(length: 405*u, stroke: 0.55pt + plum))
#hit(17, 806, 31, 10, if proof {"ECOS"} else {"BLIT"}, color: plum)
#note(54, 805, 152, 11, if proof {"Chip layout, full view"} else {"Conceptual chip layout"})
#at(34, 826, rotate(-5deg, art("board", 105, 88)))
#at(212, 826, art("pixels", 161, 90))
#if proof {
  hit(13, 922, 130, 10, "ECOS development board")
  hit(208, 922, 100, 10, "A greeting in pixels")
} else {
  at(13, 922, small[*Raspberry Pi Pico*  /  #byline("pico")])
  at(208, 922, small[*Poppy Humanoid*  /  #byline("poppy")])
}
#hit(19, 946, 174, 8, "BLIT   /   OPEN SILICON MONTHLY")
#hit(582, 946, 45, 8, "ISSUE " + issue.id)
