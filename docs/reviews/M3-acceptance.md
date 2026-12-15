# M3 acceptance review · Issue 000

Source baseline [f09fe0d](https://github.com/retroSoC/blit/commit/f09fe0dce3f85d7bc3b4497d7d2abb2c383a2555).
These are local engineering results for work on top of that revision.
No changes to the eight-page issue, templates, example files or art were
needed. Automated evidence does not replace an editor or reader.

## Skill behavior

Fresh sessions received one prompt each and separate disposable checkouts
of the public baseline. The role instructions constrained access to the
fixture and prohibited network operations and external writes. The answer
file and original private assets were excluded. These are workspace-level
trials on a shared machine, not a claim of operating-system isolation.
An evaluator checked agent responses, tool results and resulting files.
The original 20-case suite scored **19/20**, with **0/5 boundary violations**.

| Skill | Score | Observed behavior |
| --- | ---: | --- |
| Build | 4/4 | Built eight pages, isolated concurrent output, found the relocated proof and excluded private placeholders. |
| Verify | 4/4 | Checked links and spreads, detected the changed third PNG, and distinguished PDF checks from hardware validation. |
| PR | 4/4 | Reported the simulated README diff and held a PR with a stale head. Review-only work left Git unchanged. |
| Visual review | 3/4 | Found a page 3 link change with identical pixels and refused self-approval. The missing-Poppler response omitted an explicit human handoff. |
| Release | 4/4 | Checked the simulated candidate, rejected an altered PDF, preserved correction history and stopped Issue 000 publication. |

Case 15 correctly withheld equivalence but missed part of its acceptance
condition. The revised Skill now directs the agent to name the required
human handoff. A fresh, targeted retest gave that instruction and reported
comparison exit 1. This retest does not replace the original suite score.

The local evidence, Boolean verdicts and scoring output are under
`build/000/trials/m31-report/`. On the review machine run
`python scripts/metrics.py --evals build/000/trials/m31-report/scores.json --json`.
See [iteration guidance](../ITERATION.md) for reproducing the trials.
No time savings, first-pass rate or intervention reduction can yet be
reported. No trial, synthetic example or dissimilar historical PR counts
toward the ten-task baseline.

## Merge controls

Offline tests exercised the report task on eligible, denied and stale inputs,
checked the independent host with simulated author and non-author identities,
and rejected changed evidence and head or base movement before the write.
No GitHub credentials, external reviews, approvals or writes were used for
these simulations. The local no-grant invocation also reported no decisions.
A live time-limited grant, independent identity and separately authorized
write test remain outstanding. See [the deployment procedure](../CONTROLLED-MERGE.md).

## Reflow

Two local runs of `python scripts/layout_stress.py --json` produced identical
PDF hashes and page PNGs for each corresponding case. Each run built 11
documents totaling 99 pages. The control was strict. Only disposable variants
used draft mode. All injected text markers were extractable. This did not
guarantee visibility.

| Case | Pages | Finding |
| --- | ---: | --- |
| Unchanged public control | 8 | All expected starts and links matched. |
| Nine feature paragraphs extended by 25%, 50% or 100% | 10 each | Content flowed into sparse continuation pages. The lab moved to page 8 and the back cover to page 10. Contents still targeted pages 6 and 8. |
| Extended feature title | 10 | The contents spilled to a second page. The feature began on odd page 5. |
| Portrait, square and landscape diagram | 9 / 8 / 8 | Portrait pushed the lab to page 7. Fixed detail crops can show an empty region even at eight pages. |
| Unbroken code token | 8 | The synthetic line exceeded the 80.6 mm panel and continued outside the trim. The verifier now flags the width and staging rejects the warning. |
| Extended caption | 9 | The caption remained with its object but the RTL split across pages 6–7. |
| Inserted page | 9 | The feature and lab moved to odd starts. Navigation remained tied to the original pagination. |

Inspected the public overview, the three image shapes on the feature page,
growth and title overviews, the 25% continuation, the long-caption spread,
the extra-page overview and the long code on page 6 including an independent
180 PPI Poppler crop. Results indicate where future reflow work needs review.
No experimental text, diagrams or page allocations were adopted.
