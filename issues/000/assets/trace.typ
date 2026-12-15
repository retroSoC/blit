#import "../layout.typ": ink, plum, cyan, label, code
#let rows = csv("trace.csv", row-type: dictionary).slice(0, 10)
#let chart = block(width: 136mm, height: 51mm, fill: ink)[
  #set text(fill: white)
  #let at(x, y, body) = place(top + left, dx: x*1mm, dy: y*1mm, body)
  #let x(i) = 22 + i*10.9
  #for (i, row) in rows.enumerate() {
    let left = x(i)
    let active = i > 0 and row.led != rows.at(i - 1).led
    if active {
      at(left, 2.5, rect(width: 10.9mm, height: 46mm, fill: rgb("#503e71")))
    }
    at(left, 3, line(end: (0mm,45mm), stroke: 0.45pt + rgb("#8e79a4")))
    for (y, s) in ((5, row.edge), (25.5, row.count)) {
      at(left, y, box(width: 10.9mm, align(center, text(fill: if active {cyan} else {white}, code(s)))))
    }
    for (y, field, col) in ((19, "rst", rgb("#ffe367")), (43, "led", cyan)) {
      let high = row.at(field) == "1"
      at(left, y - (if high {5} else {0}), line(length: 10.9mm, stroke: 1.3pt + col))
      if i > 0 and row.at(field) != rows.at(i - 1).at(field) {
        at(left, y - 5, line(end: (0mm, 5mm), stroke: 1.3pt + col))
      }
    }
  }
  #for (y, field) in ((5, "EDGE"), (15, "rst"), (25.5, "count"), (38, "led")) {
    at(4, y, code(field))
  }
]
