# M3 acceptance · 2026-12-16

## Reviewed proofs

The project owner reviewed both proofs and accepted their content and layout
without reporting an issue. The owner selected that review as the final
editorial and visual decision for this prototype and its local rehearsal.
The [reviewed source](https://github.com/retroSoC/blit/commit/180f1f70b9a505c653d3572abc79a6ba4e44baa8)
identifies the checkout used for both. We checked these SHA-256 digests against
the delivery records and files.

| Proof | Pages | PDF SHA-256 |
| --- | ---: | --- |
| Public Issue 000 | 8 | `e1dec0f722d5759f61a9d6b4117b5c294931e10db8e26cc1786ccbbe73f05183` |
| Local editing rehearsal 999 | 10 | `275b870a73d263da94b0b0a4bd655cd4f967215722dc2975c6ff6983edea7497` |

The [engineering inspection](Editorial-reflow.md) covers navigation, the
two enlarged crossing details and the relocated lab. The project owner gave
an overall verdict. No separate reader sessions, device settings or
task-by-task responses were reported. Further [reader feedback](../READER-REVIEW.md)
will inform future edits. Keep the ten-page rehearsal local.

The decision applies to the files above. A rebuild at a later revision
updates the colophon and can change the PDF hash. Issue 000 remains a
prototype. Technical sign-off for publication, redistribution of excluded
artwork and formal release approval remain outside this decision.

## Delivery evidence

The [public build](https://github.com/retroSoC/blit/actions/runs/49690134757)
passed on the reviewed revision. The first ten real deliveries, PRs #11
through #20, form the local `verified-patch-delivery` baseline. The median
was 136 seconds from starting delivery of a prepared patch to observing
the first successful PR checks. All ten passed on their first run. No
manual recovery, unauthorized merge, private leak, unexpected rendering
change or stale task branch was recorded in that group.

This sample excludes implementation time and subsequent merging. The
[measurement procedure](../ITERATION.md) requires a second non-overlapping
group of ten before evaluating change. No improvement is claimed.

## Operating decision

Protected PRs with the required `blit/verify` check and a head-locked
squash merge are the accepted delivery path. Shared template changes stay
under manual review. No automated L2 write is allowed.

The [earlier controller run](https://github.com/retroSoC/blit/actions/runs/49551332898)
completed the report and skipped both write and post-merge jobs. The
repository and inherited Actions settings had no merge grant or write
switch at closeout. Offline tests do not certify a live writer or an
independent review host. The [activation checks](../CONTROLLED-MERGE.md#acceptance-checklist)
remain mandatory before enabling automation. Neither proof approval nor
ordinary PR delivery grants that authority.
