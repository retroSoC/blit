// SPDX-License-Identifier: MIT
#import "/templates/components.typ": *
#let issue = json("issue.json")
#let edition = sys.inputs.at("edition", default: "public")
#let proof = edition == "private"
#let item(id) = issue.articles.find(a => a.id == id)
#let credit = json("credits.json").assets.filter(a => a.at("edition", default: edition) == edition)
#let source(id, words) = link(issue.sources.find(s => s.id == id).url, words)
#let page-body = sheet.with(issue.id)
#let page-of(article, offset: 0) = article.page + offset
#let jump(article, body) = link((page: page-of(article), x: 0pt, y: 0pt), body)
#let ref(id) = {
  let record = issue.sources.find(s => s.id == id)
  link(record.url, text(size: 8.5pt, weight: 700, fill: sea, underline(offset: 1.7pt, stroke: .4pt, record.title)))
}


#let stories = issue.articles.filter(x => x.at("in_toc", default: false))
#let find-art(id) = credit.find(a => a.id == id)
#let supplement = {
  let spec = json("articles/retrosoc/spotlight.json")
  spec.figures = spec.figures.map(f => find-art("retrosoc-" + f.id) + f)
  spec
}
// Local source proofs and publicly pinned exports share the reviewed artwork.
#let cover-art = if proof {
  (robot: "private-robot", die: "private-die", board: "private-board", pixels: "private-pixels")
} else {
  (robot: "ecos-robot", die: "ecos-chip-layout", board: "ecos-board", pixels: "ecos-pixel-art")
}
#let cover-owner = find-art(cover-art.die).credit_text
#let cover-credit(body) = if proof { body } else { link(find-art(cover-art.die).source_url, body) }
#let picture(id, ..options) = {
  let art = find-art(id)
  image("/" + art.path, alt: art.title, ..options)
}
#let cite(id, body) = source(id, text(fill: sea, weight: 700, body))
// Compact, linked attributions for the small crops. Full notices are on the back.
#let byline(id) = {
  let a = find-art(id)
  link(a.source_url, a.at("short_credit", default: a.credit_text))
}
#let photo-credit(id, color: ink) = {
  let a = find-art(id)
  text(size: caption-size, fill: color)[#link(a.source_url, a.credit_text)  /  #if a.license_url != none {link(a.license_url, a.license)} else {a.license}]
}
#let links(..ids) = {
  v(1fr)
  line(length: 100%, stroke: .65pt + ink)
  v(1.1mm)
  label([Sources], color: ink)
  for id in ids.pos() {h(3mm); ref(id)}
}
#let page-ref(id, offset: 0) = str(page-of(item(id), offset: offset))

// Inserts share only a disclosure and a resource line. The QR links to the same site.
#let profile-foot(accent, color, links, site: none, qr: none) = {
  rule(color: accent)
  v(2mm)
  grid(columns: (1fr, auto, auto), align: horizon, gutter: 3mm,
    [
      #label([Independent profile by Blit], color: accent)
      #v(1.3mm)
      #text(fill: color,size: caption-size)[No sponsorship or affiliation.]
    ],
    text(size: 9.4pt,links),
    if qr != none {source(site, picture(qr,width: 16mm))} else {box(height: 16mm)})
}
