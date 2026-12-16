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
#let title-parts(entry, n) = {
  let words = upper(entry.title).split(" ")
  (words.slice(0, n).join(" "), words.slice(n).join(" "))
}
