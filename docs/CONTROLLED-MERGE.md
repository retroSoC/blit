# Controlled merging

The [controller](../.github/workflows/controlled-merge.yml) is off for writes
by default. Installing this workflow or a Skill does not authorize anything.
It runs at minutes 13 and 43 UTC and accepts manual dispatch from the trusted
`main` branch. Only repository metadata is inspected. The controller never
builds PR code, downloads artifacts or accepts instructions in PR descriptions.
No model runs in Actions.

## Current delivery path

Use the protected PR process for normal delivery. The [M3 decision](reviews/M3-closeout.md)
keeps L2 under manual review. The controller can evaluate an independent
receipt, but only L1 can produce a writer handoff or pass the final writer
check. A valid L2 grant and receipt alone cannot activate automatic merging.
Keep writes disabled until the hosted report trials pass and a maintainer
separately authorizes the bounded L1 pilot.

## Bootstrap in this order

1. Manually review the engineering PRs. Confirm that [Blit CI](../.github/workflows/build.yml)
   runs successfully for a PR and a main push. Check the public artifact by
   file count, digest and origin. Exercise a deliberately failing test on a
   disposable branch and confirm the checks block automatic delivery.
2. After maintainer authorization, install the [main ruleset](main-ruleset.json)
   in GitHub. It requires an up-to-date PR, resolved review threads, no
   bypass and the specific Actions check. Check the settings against the
   existing organization policy before applying anything. The controller
   expects active **rulesets** from the branch rules API. A classic branch
   protection entry alone is insufficient. No merge queues are supported.
3. Keep `BLIT_WRITE` absent or `false`. Run the policy tests and manually
   dispatch a report. Confirm that policy denial cannot enter the writer
   job. Check the preflight on real safe candidates without merging them.
4. Only with a new, explicit, time-bounded authorization, a maintainer sets
   repository Actions variable `BLIT_GRANT` to a JSON object matching the
   example below. Only administrators should manage these settings. The
   record is non-secret. Use numeric GitHub account IDs, a unique grant ID
   and timezone-qualified dates. An initial 14-day window is suggested.
   There is no renewal. Change the grant ID whenever scope changes.
5. Test the grant with writes off. A separate maintainer action setting
   `BLIT_WRITE` to the exact string `true` permits at most one eligible L1 merge per run.
   Never bypass a GitHub denial, elevate credentials or use a PAT in CI.
   If repository permissions prevent this, merge manually.

```json
{
  "id": "disabled-example",
  "enabled": false,
  "repository": "retroSoC/blit",
  "authors": [],
  "reviewers": [],
  "levels": ["L1"],
  "starts": "2000-01-01T00:00:00Z",
  "expires": "2000-01-15T00:00:00Z"
}
```

**Emergency stop.** Disable the Controlled merge workflow, cancel queued and
running instances, set `BLIT_WRITE=false` and remove or revoke `BLIT_GRANT`.
Variables can be captured at queue time. The writer also checks the live
workflow state immediately before merging. Inspect the PR and main tip
before retrying any interrupted write. An already merged change needs a
reviewed revert PR. A failed post-merge build is an incident. Disable writes
and investigate before the next run.

## Scope and evidence

The exact allowlists live in [merge_policy.py](../scripts/merge_policy.py).
Only same-repository, non-draft PRs to main are eligible. The PR author,
commit identities and CI actors must be authorized. Unrecognized identities
and incomplete metadata fail closed. L1 covers three navigation READMEs and
inert fixtures under `tests/fixtures/data/`. Keep those fixtures out of
automatic test discovery, builds and policy configuration. L2 covers the two
existing shared template files. Mixed changes take the highest level.
Changes to permissions, Skills, tests, CI, publishing inputs and unknown
paths require a human decision. Release and tag creation always require
separate human confirmation.

Both levels require the latest matching PR run, verified job sources, a
successful `blit/verify` and `blit/equivalence`, exact output equivalence,
and a current artifact receipt. The receipt names the tested merge SHA, the
comparison report digest and run attempt. Missing or expired artifacts,
unknown sources, neutral or skipped jobs, base drift, unresolved rejections
and any changed pixels or PDF structure block the writer.

### L2 review host

A separate trusted operator runs from a clean checkout of the current main
with the matching grant, using an authorized non-author identity. The read-only
agent receives no Git credentials. Give it the PR diff, source revision tuple,
CI summary and isolated rendering evidence. Inspect all pages, both pairs of
technical pages, the remaining spread, links and any changed dependencies.
If the independent environment or visual evidence is missing, use human review.

1. On the host, run `python scripts/register_review.py --pr NUMBER --json` to
   identify the current evidence. This command has no approval side effect.
2. The independent reviewer supplies a JSON record only after an affirmative
   review. It has exactly the keys `repository`, `pr`, `base`, `head`, `tested`,
   `run`, `attempt`, `comparison` and `verdict`. Use integer PR/run/attempt,
   full SHAs, the CI comparison digest and the verdict `equivalent`. Any
   concern is a manual decision. Never turn the preflight response directly
   into an approval.
3. Only the authorized independent host can register the review with
   `python scripts/register_review.py --pr NUMBER --record FILE --submit`.
   Keep the file outside the source tree. The host verifies the GitHub
   identity, evidence and scope before posting an approved review on the
   exact commit. A rerun, changed base or new head requires fresh evidence.

The writer re-reads the candidate and compares the preflight fingerprint.
It calls `gh pr merge --squash --match-head-commit` without administrator
overrides. The head guard does not lock the base. Strict branch protection
and the live base check are both necessary. The separate read-only job
verifies the resulting SHA, as [token-triggered pushes](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow)
may not start another workflow. Check the Actions logs and GitHub merge
history when auditing a grant. Confirm the final commit and local tree
before any authorized branch cleanup.

## Acceptance checklist

Run `python -m unittest discover -s tests -p test_merge_policy.py` first.
The fixtures exercise trusted and untrusted identities, report and write
paths, stale references and reviewer evidence without contacting GitHub.
These tests never authorize or attest a live merge.

For live acceptance, record the authorization ID, UTC window, target
repository, approved identities and scope outside the PR. Check both
repository and inherited settings before each dispatch. Keep writes off
for the entire first round and use one controlled candidate at a time.

| Candidate or state | Evidence required |
| --- | --- |
| No grant, expired or revoked grant | No writer job and no remote mutation |
| Ready L1 navigation change | Exact matching revision tuple, success jobs, allow decision only |
| Changed head or main | Stale evidence rejected, fresh checks required |
| Failed, missing or skipped verification | No eligible decision |
| Unknown author, actor or out-of-scope file | Denial or manual handling |
| L2 with no valid independent receipt | No eligible decision |
| L2 with independent receipt | Verify non-author ID, head, base, tested SHA, attempt and digest. Retain manual delivery with no writer output. |

For a separately approved one-merge L1 pilot, first confirm there are no
other eligible tasks. Bind the grant to the authorized identity, L1 and
the agreed short window. Record the workflow URL, merge SHA and final
read-only verification. Disable writes and revoke the grant immediately
afterwards. Inspect main, both branch lists and the actual proof. A normal
push CI success does not demonstrate that the controlled post-merge job ran.
Keep L2 manual. A future change to this restriction requires independent
evidence, a reviewed policy change and separate authorization.
