# PROPOSED MODEL — Minimal Upgrade of the Existing System

## 1. Design principle

Keep the verified experience, MAA integration, receiver owner, static copilot jobs and screen-based settlement checks. Do not replace them with a generic autonomous agent. Add a thin typed control plane that makes state, alternatives, authority, evidence and learning explicit.

```text
Observe -> Normalize state -> Generate feasible candidates -> Score/choose
        -> Acquire one controller lease -> Execute bounded action
        -> Verify business result -> Replan -> Propose learning
```

## 2. Five-layer model

### Layer A — Strategic account planning

Responsibilities:

- Maintain weekly/monthly/event deadlines and loss-avoidance goals.
- Maintain operator development goals and resource reservations.
- Compare event shop, first clears, weekly obligations, expiring resources and development value.
- Produce goals, not click sequences.

LLM role: propose candidate goals and explain trade-offs.

Deterministic role: hard boundaries, deadline arithmetic, inventory subtraction, resource reservations and score calculation.

### Layer B — Tactical task/stage planning

Responsibilities:

- Convert one strategic goal into feasible stage/job alternatives.
- Validate stage mode, squad/job compatibility, expected sanity/time and fallback options.
- Select practice/formal/reward phases explicitly.

LLM role: diagnose novel mechanics, adapt squad/job and generate one-variable experiments.

Deterministic role: JSON/schema checks, account requirement matching, version checks, attempt budget and stale-evidence rejection.

### Layer C — Execution control

Responsibilities:

- Acquire one cross-entrypoint lease before any MAA/UI action.
- Run exactly one bounded action or one declared multi-run batch.
- Expose pause/cancel and a monotonic deadline to every blocking wait.
- Preserve the current receiver/MAA adapters.

Every entrypoint, including `fight-once.ps1`, must use the same lease and owner record.

### Layer D — Observation and verification

Responsibilities:

- Record screen/OCR, MAA log, settlement, reward and post-state as separate evidence.
- Require the evidence class appropriate to the goal.
- Never promote launch/configuration to business completion.

### Layer E — Learning and memory

Responsibilities:

- Convert a run into an immutable evidence record.
- Generate a proposed rule with scope, confidence and regression case.
- Promote the rule only after review/tests; mark superseded rules explicitly.
- Keep account-specific facts separate from reusable policy.

## 3. Typed state contract

Minimum MVP state:

```yaml
snapshot_id: immutable id
captured_at: timestamp
game_data_version: observed/unknown
controller:
  owner_id: string|null
  entrypoint: receiver|fight-wrapper|manual
  in_flight: boolean
  lease_expires_at: timestamp|null
account:
  server_verified: boolean
  page: observed page
resources:
  sanity: {value, verified, observed_at}
  medicines: [{quantity, restore, expires_at, source}]
  currencies: {premium_locked: true, observed: redacted}
deadlines:
  weekly_reset: timestamp
  event_close: timestamp|null
  shop_close: timestamp|null
tasks:
  daily: {progress, claim_state, evidence}
  weekly: {progress, claim_state, evidence}
  annihilation: {map, best_kills, weekly_reward, evidence}
  event_shop: {finite_remaining, currency, evidence}
operators:
  - operator_key: local pseudonymous id
    observed_at: timestamp
    level: observed/unknown
    skills: observed/unknown
    modules: observed/unknown
    source: screen|user|historical
    confidence: high|medium|low
training:
  occupied: boolean
  target: pseudonymous id|null
  completes_at: timestamp|null
jobs:
  - job_id: content hash
    stage: string
    prerequisites: structured
    validation: untested|practice_pass|formal_pass|proxy_replay_pass|failed|superseded
    last_evidence_id: string|null
```

Unknown values remain unknown. Historical Markdown is imported as `source=historical`, never as fresh screen evidence.

## 4. Objective and constraint model

### Hard constraints

Deterministic and non-negotiable:

- No premium currency, paid purchase or non-free gacha without fresh explicit authorization.
- No source/job execution when integrity, game target or controller ownership is unknown.
- No repeated formal attempt after an unclassified settlement failure.
- No use of a known-failed or superseded proxy.
- No direct mutation of the live Skill from an unreviewed run.
- No upload of account identifiers, raw screenshots, roster/inventory exports or private paths.

### Candidate score

Use an explainable ordinal score, not an opaque model. Initial factor weights are provisional and derived from current Skill priorities:

| Factor | Range | Initial weight | Basis in current rules |
|---|---:|---:|---|
| Deadline/loss avoidance | 0-5 | 5 | Weekly annihilation, expiring medicine, event/shop close dominate. |
| Current blocker removal | 0-5 | 4 | First clear, module mission or training bottleneck. |
| Recurring account value | 0-5 | 4 | Frequently used core/operator and repeatable weekly modes. |
| Event-shop/first-clear value | 0-5 | 4 | Finite event inventory before pure resource farming. |
| Material readiness | 0-5 | 3 | Prefer existing inventory/exchange over pure farming. |
| Tactical confidence | 0-5 | 3 | Formal pass/proxy replay evidence beats untested jobs. |
| Sanity/time cost | 0-5 | -3 | Account for both resource and wall-clock opportunity cost. |
| Scarce-material consumption | 0-5 | -4 | Module blocks, catalysts and other limited resources. |
| Failure/evidence risk | 0-5 | -5 | Known leak, stale job, mode ambiguity or missing settlement evidence. |

`candidate_score = sum(factor * weight)`, after hard constraints.

Unresolved preferences remain parameters, not invented facts: preferred operator archetypes, willingness to spend scarce module blocks, acceptable overnight duration and desired balance between collection, high-difficulty progress and efficiency.

## 5. Operator development scoring

For each owned six-star candidate, create one record per proposed upgrade step, not one record per operator:

```text
candidate = operator + exact skill/module/level step
benefit = blocker removal + recurring mode coverage + marginal mechanic gain
cost = materials + currency + training occupancy + sanity/time to acquire missing items
risk = uncertain current level + unverified mechanic need + scarce-resource use
opportunity_cost = highest alternative benefit delayed by the same resource vector
```

Promotion rules:

1. Observe current level/skill/module from the game before final ranking.
2. Reserve resources for deadline-critical goals first.
3. Compare exact incremental steps, e.g. mastery 1->2 versus module 1->2, rather than “max this operator”.
4. Do not spend to fix a tactical failure until route/wave/position evidence shows stats are the limiting factor.
5. Re-score after every material receipt, completed training, event deadline change or newly observed operator.

## 6. Priority recalculation triggers

Replan immediately when any of the following changes:

- controller owner, current page or in-flight task;
- verified sanity/medicine amount or expiry;
- weekly/event/shop deadline or reward state;
- training completion or material receipt;
- operator/job prerequisite mismatch;
- practice/formal/settlement result;
- game-data/MAA/source-manifest version;
- two observations disagree or confidence drops below the action threshold.

Do not replan merely because a process callback arrived; wait for the required business evidence or classify the result unknown/interrupted.

## 7. Retry, stop and confidence policy

### Retry classes

- **Transport/transient UI:** one automatic retry after a fresh observation.
- **Job incompatibility:** stop that job; select at most one materially different validated alternative.
- **Tactical leak/failure:** no blind replay. Practice or one-variable adaptation first.
- **Settlement unknown after resource spend:** stop formal attempts until the post-state is reconciled.
- **SSS probabilistic run:** retain bounded retry, but enforce the controller deadline inside the blocking module.

### Confidence thresholds

| Action | Minimum evidence |
|---|---|
| Read-only planning | historical/user evidence allowed, labeled. |
| Start practice/free attempt | fresh page + stage + job preconditions, medium confidence. |
| Spend sanity/formal attempt | fresh stage/mode + resource + squad/job compatibility, high confidence. |
| Consume expiring medicine | verified item/expiry + declared target + projected spend, high confidence. |
| Spend scarce upgrade material | fresh operator state + exact marginal benefit/cost + post-readback, high confidence. |
| Promote reusable Skill rule | at least one verified result plus explicit scope and regression case; two independent cases for general rules. |

## 8. Deterministic versus LLM responsibilities

### Keep deterministic

- source/profile/job integrity;
- controller lease and deadlines;
- premium-resource boundaries;
- inventory arithmetic and expiry sorting;
- candidate scoring calculation;
- retry budgets and stop states;
- evidence classification and completion gates;
- redaction and upload allowlist;
- regression execution and rule promotion state.

### Delegate to the LLM

- generate candidate goals from current observations;
- research current mechanics and job alternatives;
- diagnose novel tactical failures;
- propose squad/job modifications;
- explain opportunity-cost trade-offs;
- draft learning proposals and unresolved questions.

The LLM may propose, but deterministic gates decide whether the proposal is executable.

## 9. Smallest useful MVP

1. **Freeze a baseline:** place the Skill and referenced receiver files in a private/versioned source package or immutable local snapshot with hashes. Do not copy raw logs/account data.
2. **Add `state.json`:** observations with timestamps, source and confidence; keep account details local and pseudonymous.
3. **Replace only `plan.ps1`:** emit ranked candidates and reasons while preserving the existing priority factors.
4. **Add one shared lease command:** both receiver and `fight-once.ps1` must acquire it.
5. **Add job sidecars:** content hash, stage, prerequisites, validation state, evidence ID and supersession.
6. **Add bounded cancellation:** pass owner deadline/cancel token into battle and SSS waits.
7. **Add `learning-proposals/`:** runs may create proposals; a separate promotion command updates the live Skill after schema/regression checks.
8. **Add regression fixtures:** at minimum the known launch-vs-settlement, practice-vs-formal, proxy-leak, task-reward and manifest-drift cases.

This MVP keeps the current MAA/runtime investment and turns the LLM from a checklist interpreter into a planner operating over explicit state and deterministic safety gates.
