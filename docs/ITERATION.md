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

### Verified patch deliveries

Use the existing kind `verified-patch-delivery` for a prepared change.
Start the clock when delivery of that patch begins and stop at the first
observed reviewable CI result. Include time spent on recovery. Keep the
first CI outcome even if later runs succeed. Record implementation or
post-merge duration separately if needed. The [initial baseline](reviews/M3-closeout.md)
covers ten deliveries. Continue recording genuine work without splitting
changes to reach the comparison threshold.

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

Use a failing real case to justify a new deterministic check. Promote repeated
decision-making into a short repository Skill. Revisit unused instructions
before adding more layers. Keep shared commands in scripts. Wait for use in
a second repository before factoring out portable components.
