#import "layout.typ": issue, editorial, publication
#set document(title: issue.title, author: editorial, description: "Open Silicon Monthly / Inaugural special" +
  if issue.status == "reviewed" {""} else {" / Editorial proof"})
#show: publication.with(issue.language)
#for (i, entry) in issue.articles.enumerate() {
  if i > 0 { pagebreak(weak: true) }
  if "project_guide" in entry {
    include entry.project_guide.file
    pagebreak(weak: true)
  }
  if "tour_guide" in entry {
    include entry.tour_guide.file
    pagebreak(weak: true)
  }
  if "opener" in entry {
    include entry.opener.file
    pagebreak(weak: true)
  }
  if "prelude" in entry {
    include entry.prelude.file
    pagebreak(weak: true)
  }
  include entry.file
}
