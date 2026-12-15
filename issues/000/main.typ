#import "layout.typ": issue, edition, publication
#set document(title: issue.title, description: "Open silicon and hands-on electronics / " + edition + " prototype")
#show: publication.with(issue.language)
#for (i, entry) in issue.articles.enumerate() {
  if i > 0 { pagebreak(weak: true) }
  include entry.file
}
