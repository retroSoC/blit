// SPDX-License-Identifier: CC-BY-4.0
// Paths are exported by examples/rtl-to-gds/capture.py in five-nanometer units.
#let run = json("flow.json")
#let paint(d, c) = "<path fill='#"+c+"' fill-rule='evenodd' d='"+d+"'/>"
#let chip(view:"all", area:none, width:100%) = {
  let colors = ("4775bf","f3b441","56cdb1","ef5e84","ab90ff","ffffff")
  let viewport = if area == none {"0 0 "+str(run.side)+" "+str(run.side)} else {area}
  let paths = if view=="floor" {
    paint(run.plan,"9fbbce")
  } else if view=="cells" {
    paint(run.cells.logic,"4eb79d")+paint(run.cells.register,"ffcd48")+paint(run.cells.clock,"fa7082")
  } else {
    run.layers.enumerate().filter(((n,layer))=> view=="all" or n in view)
        .map(((n,layer))=>paint(layer.path,colors.at(n))).join("")
  }
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='"+viewport+"'><rect width='28000' height='28000' fill='#101923'/>"
  image(bytes(svg+"<g transform='translate(0 "+str(run.side)+") scale(1 -1)'>"+paths+"</g></svg>"),format:"svg",width:width,
    alt:"Blit blink, "+repr(view)+" view of the same sky130hd design")
}
