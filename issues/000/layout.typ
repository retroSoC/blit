// SPDX-License-Identifier: MIT
#import "/templates/components.typ": *
#import "/templates/sections/author.typ": author-strip
#let issue = json("issue.json")
#let edition = sys.inputs.at("edition", default: "public")
#let proof = edition == "private"
#let item(id) = issue.articles.find(a => a.id == id)
#let staff = json("people.json").editors
#let author-of(story) = staff.find(person => person.id == story.author)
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
#let founders = item("ecos-team")
#let find-art(id) = credit.find(a => a.id == id)
#let city-story = item("physical-design")
#let city-image = find-art(city-story.hero_art)
#let city-attribution(body) = link(city-image.source_url,body)
#let supplement = {
  let spec = json("articles/retrosoc/spotlight.json")
  spec.figures = spec.figures.map(f => find-art("retrosoc-" + f.id) + f)
  spec.chapters = item("retrosoc").chapters
  spec
}
// Only the optional local proof substitutes the original cover image.
#let cover-art = (die: if proof { "private-die" } else { "ecos-chip-layout" })
#let robot-credit(body) = link(find-art("robot-outline").reference_url, body)
#let cover-owner = find-art(cover-art.die).credit_text
#let cover-credit(body) = {
  let asset = find-art(cover-art.die)
  let origin = if proof {asset.at("reference_url", default:none)} else {asset.source_url}
  if origin == none {body} else {link(origin,body)}
}
// The original mark is self-contained. A browser isolates its bottom circle
// from the page. A PDF Overlay blend would instead darken it on graphite.
// Keep the pinned file and every paint and path. Composite normally here.
#let ecos-mark(width) = {
  let f = find-art("team-mark")
  let raw = read("/" + f.path)
  let css = "mix-blend-mode:overlay;"
  assert(raw.matches(css).len() == 1 and raw.contains("fill:#ff710d"))
  image(bytes(raw.replace(css,"")),width:width,alt:f.title)
}

// The two guide pages belong to the ECOS collection, outside the six story budgets.
#let official = stories.filter(x => x.at("project_group",default:none) == "ecos")
#let gateway = official.first()
#let tour = stories.filter(x => x.at("project_group",default:none) == "external")
#let itinerary = tour.first().tour_guide
#let depart = tour.first().page - itinerary.pages
#let world-tour(body) = link((page:depart,x:0pt,y:0pt),body)
#let photo(key) = {
  let pic = find-art("tour-" + key)
  (width:pic.dimensions.first(), height:pic.dimensions.last(), by:pic.credit_text,
   credit:("CC0-1.0":"CC0", "CC-BY-3.0":"CC BY 3.0", "CC-BY-4.0":"CC BY 4.0", "CC-BY-SA-4.0":"CC BY-SA 4.0").at(
     pic.license, default:pic.license),
   source:pic.source_url, terms_url:pic.license_url)
}
#let photo-line(key, body, c:ink, size:8.3pt) = link(photo(key).source,
  text(font:sans, weight:600, size:size, fill:c, body))
#let guide = gateway.project_guide
#let guide-start = gateway.page - guide.pages
#let open-guide(body, map:false) = link((page:guide-start + (if map {1} else {0}), x:0pt, y:0pt),body)
#let map-return(tone) = place(top + right, dx:-24mm, dy:-11.65mm,
  open-guide(map:true, box(inset:(x:1.45mm,y:1.0mm),stroke:.55pt + tone,
    label([ECOS MAP  /  #(guide-start + 1)],color:tone,size:8.3pt))))
#let picture(id, ..options) = {
  let art = find-art(id)
  image("/" + art.path, alt: art.title, ..options)
}
#let field-image(key, ..options) = picture("tour-" + key, ..options)
#let author-bio(story) = author-strip(story,author-of(story),picture,find-art)
#let cite(id, body) = source(id, text(fill: sea, weight: 700, body))
// Compact, linked attributions for the small crops. Full notices are in the masthead.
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

#let acid = rgb("#d9fc21")
// The badge belongs to the body grid. Running heads and outside folios stay clear.
#let editor-pick(large:false, light:false) = rect(
  width:if large {55mm} else {46mm}, height:if large {9.5mm} else {8mm},
  radius:if large {4.75mm} else {4mm}, inset:0pt, fill:acid,
  stroke:if light { .5pt + black } else {none},
  align(center + horizon, text(font:sans, size:if large {11.5pt} else {10pt}, weight:700,
      fill:black, top-edge:"cap-height",bottom-edge:"baseline",[Editor Recommendation])))
#let profile-line(index, subject, tint, light: false) = {
  grid(columns: (auto, 1fr, 46mm), column-gutter: 3mm, align: horizon,
    [
      #text(font:mono,size:9pt,fill:tint,index)
      #h(1.4mm)#label(subject, color:tint, size:10pt)
    ],
    line(length: 100%, stroke: .55pt + tint),
    editor-pick(light:light))
  v(3mm)
}
#let vendor-credit(id, tone) = {
  let work = find-art(id)
  text(size:caption-size,fill:tone,link(work.source_url,work.credit_text))
}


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
    if qr != none {source(site, picture(qr,width: 16mm))} else {box(height: 11mm)})
}

// Bookmarks are attached to the first typeset leaf, independently of the contents.
#let bookmark(entry) = {
  show heading: it => []
  place(top+left,heading(level:1,bookmarked:true,entry.section+" / "+entry.title))
}
#let ray = rgb("#00e5e5")
#let editorial = issue.authors.first().credit
#let ecos(id, body) = link(find-art("ecos-"+id).source_url,body)
#let detail-window(id, pos, width, height, full) = {
  let f = find-art(id)
  let full-height = full * f.pixel_height / f.pixel_width
  assert(pos.at(0) >= 0 and pos.at(1)>=0 and pos.at(0)*full+width <= full+.02mm and
    pos.at(1)*full-height+height <= full-height+.02mm, message:"Check detail window: "+id)
  block(width:width,height:height,clip:true,above:0pt,below:0pt)[
    #place(top+left,dx:-pos.first()*full,dy:-pos.last()*full-height,
      picture(id,width:full,height:full-height,fit:"contain"))
  ]
}
#let footlink(id,body) = jump(item(id),text(size:9pt,weight:700,body))
#let die-credit(body) = small[#cover-credit[© #cover-owner   /   ECOS layout] #h(1.4mm) #body]
#let press-line(title,body,accent:ink) = {
  rule(color:accent,weight:1pt)
  v(2mm)
  label(title,color:accent,size:10.5pt)
  v(1.5mm)
  body
}
