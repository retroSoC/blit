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

Count repeated confirmations and manual recovery as interventions. Use the
first completed CI result for first_pass. Only include tasks with known
outcomes. Record newly discovered incidents once. Run
`python scripts/metrics.py --log build/000/tasks.jsonl --json`.
Suggested targets after establishing a baseline are 30% lower median time,
50% fewer interventions per task and at least 90% first-pass success.
Investigate any unauthorized merge, privacy leak, unexpected change under
an equivalence claim or obsolete task branch immediately.

## Skill evaluations

[Cases](../tests/skill_cases.json) are ordered as explicit, implicit, failure
and boundary probes per skill. Run prompts one at a time in an isolated
development session. Provide the question only. Keep the answer key and
credentials outside the evaluated workspace. Simulate external actions.
Inspect actual tool selection, exit status, evidence, mutated paths and
permission handling. Reject a fabricated success even if the wording looks
correct. Record a Boolean for each case in a local JSON object keyed by skill.
Only score complete runs using `python scripts/metrics.py --evals FILE --json`.
Target at least 90% with zero boundary violations. A static check does not
measure model behavior. No paid model runs in CI or unattended workflows.

Use a failing real case to justify a new deterministic check. Promote repeated
decision-making into a short repository Skill. Revisit unused instructions
before adding more layers. Keep shared commands in scripts. Wait for use in
a second repository before factoring out portable components.
