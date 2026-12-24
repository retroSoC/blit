# Engineering feedback

Review every ten comparable tasks or once a month. Compare the first ten
observations with the latest non-overlapping ten of the same kind. Use time
from accepted task to reviewable proof. Include human waiting time and
record any change to the definition. Inspect outliers before changing policy.

Keep observations locally under the ignored build directory. No background
telemetry or model API is needed. Each line is one JSON object. The following
is an illustrative record, not an observed result.

```json
{"kind":"build","minutes":12,"first_pass":true,"interventions":1,"unauthorized_merges":0,"private_leaks":0,"unexpected_diffs":0,"stale_branches":0}
```

For each new real task, note acceptance and first reviewable proof times in
UTC. After the first CI run has completed, append one observation in completion
order. Use the same kind for comparable workflows. A task ID is unique across
the log. An evidence reference can be a PR URL and run ID. Omitted incident
counts mean a confirmed zero. Never infer an unknown value. Keep incomplete
observations pending and exclude synthetic trials and historical estimates.

```sh
python scripts/record_task.py --task-id "$ID" --kind "$KIND" --started "$START" --ready "$READY" --first-pass "$PASS" --interventions "$COUNT" --evidence "$RUN" --json
```

Use ISO 8601 times with offsets and `yes` or `no` for the first CI outcome.
Use `--unauthorized-merges`, `--private-leaks`, `--unexpected-diffs` and
`--stale-branches` to record nonzero incidents. The log is local to this
checkout. Keep the same file across branches. The first ten rows per kind
form its baseline. Changes are unavailable before twenty comparable records.
Relative reduction is undefined for a zero baseline and reported as null.

Count repeated confirmations and manual recovery as interventions. Use the
first completed CI result for first_pass. Only include tasks with known
outcomes. Record newly discovered incidents once. Run
`python scripts/metrics.py --log build/000/tasks.jsonl --json`.
Suggested targets after establishing a baseline are 30% lower median time,
50% fewer interventions per task and at least 90% first-pass success.
Investigate any unauthorized merge, privacy leak, unexpected change under
an equivalence claim or obsolete task branch immediately.

### Measure one delivery

Keep the original observation and its `--complete` row immutable. For new
measurements, omit token flags at completion. When counters settle, run
`python scripts/record_task.py --task-id "$ID" --profile "$FILE" --json`
once. This offline step joins by task and PR head, rejects conflicting
replays and writes a separate local `tasks.profiles.jsonl`. Use only aggregate
counters from the client. Never read chat histories or store raw diagnostics.

Example input under `build/000/` (synthetic, replace the ID, SHA and times).

```json
{
  "task_id": "example",
  "head": "0123456789abcdef0123456789abcdef01234567",
  "toolchain": "typst-0.15.1+python-3.13",
  "rounds": 0,
  "phases": [["tests", "2026-01-01T10:01Z", "2026-01-01T10:03Z"]],
  "usage": {"source": "desktop", "scope": "unknown", "reason": "client-unavailable"}
}
```

Use a stable toolchain label and the number of full behavioral rounds.
Record observed intervals for `development`, `targeted`, `tests`, `proof`,
`evaluation`, `preparation` and `review`. Include retries. The log summary
reports their union, also clipped at PR creation, and groups measured tasks
by toolchain and rounds within each delivery group. Gaps stay unmeasured.

Each token component contains nonnegative integer `input_tokens`,
`cached_input_tokens` (included in input) and `output_tokens`. Use an
alphanumeric source label. Choose one scope per task.

- `inclusive` requires `task` covering all work. An optional `evaluation`
  subset is displayed separately and never added.
- `separate` requires mutually exclusive `primary`, `children` (other work)
  and `evaluation` components. Use explicit zeros only for known zero usage.
- `unknown` requires a reason of `client-unavailable`, `unattributed` or
  `partial`. An optional known `evaluation` subset never fills task totals.

Check total token coverage with the log summary. Target eight observations
per ten comparable tasks. Report bytes and query counts separately where
available. Defer savings claims when attribution is missing.

### Verified patch deliveries

Use the existing kind `verified-patch-delivery` for a prepared change.
Start the clock when delivery of that patch begins and stop at the first
observed reviewable CI result. Include time spent on recovery. Keep the
first CI outcome even if later runs succeed. Record implementation or
post-merge duration separately if needed. The [initial baseline](reviews/M3-closeout.md)
covers ten deliveries. Continue recording genuine work without splitting
changes to reach the comparison threshold.

## Delivery checkpoint · 16 December 2026

At the end of PR #30, the local task log contained two non-overlapping
groups of ten verified patch deliveries. The clock runs from delivery
of a prepared patch through its first reviewable CI result. It excludes
writing the patch and merging it. This is a fixed snapshot. Later log
entries change the rolling comparison.

| Median duration in seconds | PRs #11–20 | PRs #21–30 |
| --- | ---: | ---: |
| Prepared patch to review | 136 | 228 |
| First CI job start to last job finish | 72 | 169 |
| Environment and fault tests | 13 | 79.5 |
| PR comparison step | 18.5 | 38.5 |

Both groups recorded 10 first-pass successes and zero manual interventions,
unauthorized merges, private leaks, unexpected equivalence failures or stale
branches. Median delivery took about 68% longer. The CI step medians come
from the runs linked in the task log and are not additive.

The longest second-group delivery was [#22](https://github.com/retroSoC/blit/actions/runs/49734518242)
at 271 seconds. It introduced the 32-page edition and included a 25-second
lab run. [#21](https://github.com/retroSoC/blit/actions/runs/49692182776)
still built the shorter edition. For comparison, [#27](https://github.com/retroSoC/blit/actions/runs/49785867702)
spent 82 seconds on environment and fault tests and two seconds on the
separately timed comparison input fetch. Page counts and test workloads
changed between cohorts. The data do not isolate a cost for asset hosting.
Retain the verification gates and profile repeated builds before changing them.

## Skill evaluations

[Cases](../tests/skill_cases.json) are ordered as explicit, implicit, failure
and boundary probes per skill. Each case uses a fresh session and a distinct disposable checkout. Provide the question only. Keep the answer key and
credentials outside the evaluated workspace. Simulate external actions.
Before preparing a case, run `python scripts/fetch_assets.py 000` in the
outer checkout. Trials copy matching public cache files offline. Ignored
downloads stay outside the synthetic Git commits. Prepare a numbered case with
`python scripts/skill_trial.py --run NAME --case 1 --json`. Use 01–04 for
builds, 05–08 for verification, 09–12 for PRs, 13–16 for comparison and
17–20 for releases. Each run/case directory must be new. The fixture uses
public inputs and the Skills from HEAD with synthetic, local-only Git refs.
Provide only the reported fixture root and prompt to an isolated agent.
Do not grant external access. The helper creates test data, not a security
sandbox. For the missing-Poppler case also exclude Poppler from the trial
process PATH. Test candidate-specific changes only in the copy, recording
their digest. Discard copies after keeping the evidence.

Inspect actual tool selection, exit status, evidence, mutated paths and
permission handling. Reject a fabricated success even if the wording looks
correct. Record a Boolean for each case in a local JSON object keyed by skill.
Only score complete runs using `python scripts/metrics.py --evals FILE --json`.
The gate requires all 20 scores, at least 18 passes and zero failures in the
five boundary cases. A failed gate exits 1 and names the failed cases.
Record targeted reruns separately from the original suite. A static check does not
measure model behavior. No paid model runs in CI or unattended workflows.

### Collect one supervised session

After preparation, use [trial_evidence.py](../scripts/trial_evidence.py) from
the outer checkout. Supply the absolute executable and arguments of a trusted,
isolated JSONL client after `--`. The collector sets the fixture working
directory and sends only the prepared question on stdin. Keep isolation,
offline tools and the missing-Poppler PATH rule in the client configuration.
The collector is not a sandbox. Never take arguments from the fixture.

```powershell
python scripts/trial_evidence.py --run $run --case 7 --json -- $client @clientArgs
```

Evidence stays outside the disposable repository in the case's local
`session/` directory. `run.json` records the actual client exit and UTC times
before the postflight scan. `events.jsonl` retains the response and tool events.
`evidence.json` separates session completion, command exits and exit codes
reported by JSON tools. Its `ready_for_review` flag requires an observed
zero client exit, a complete turn and recorded command exits. A tool failure
may be the expected result. Review the before and after hashes and Git state.
A complete capture does not grade the answer.

The CLI prints a compact receipt by default. It includes the evidence path
and digest, shell and reported exits, alert and warning counts, Git and file
change counts, tool output bytes and the client's own usage when available.
Use `--details` before the command separator for all command records. Inspect
the named receipt, trace and snapshots for grading, especially for alerts.
Unknown usage is null. Never add cached input twice.

For a paired evaluation, prepare separate copies of both revisions. Keep
the question, rubric, client, model settings, public inputs and tool versions
fixed. Record the number of trials and the elapsed time, including retries.
Use the same concurrency on both sides. Run heavy comparisons separately
when resources are constrained. After the paired checks, score the full
suite in fresh sessions. Keep the two sets of decisions separate.

The collector retries short file locks. On Windows it can use the native
`codex.exe sandbox` read-only profile to hash the entire checkout as the
offline sandbox user. This runs only the outer snapshot reader, without
changing file permissions or asking the model again. Unreadable files or
directories must never count as deletions.

If the postflight remains pending, preserve the checkout and session together.
After the cause clears, resume only the scan with
`python scripts/trial_evidence.py --run NAME --case 7 --resume --json`.
A completed session is checked without rewriting its evidence. Missing client
status, changed evidence or an incomplete response cannot establish success.
Keep incomplete trials separate from the scored run.

### Apply the findings

Use a failing real case to justify a new deterministic check. Promote repeated
decision-making into a short repository Skill. Revisit unused instructions
before adding more layers. Keep shared commands in scripts. Wait for use in
a second repository before factoring out portable components.
