# OBJECTIVE MODEL — balanced, deadline-aware action ranking

- Status: transparent design + synthetic prototype
- Provisional weights are product parameters, not empirically optimal values
- All names and numbers below are synthetic examples

## 1. Candidate action contract

The LLM/rules layer proposes candidates; deterministic code normalizes and
evaluates them.

```text
Candidate {
  action_id, title, target,
  action_class,
  goal_deltas: {story, events, tactical, collection, routine} in [0,1],
  resources: {resource_id: amount},
  wall_time_hours,
  deadline_at, deadline_sensitive, loss_if_missed, irreversible_loss,
  bounded_runs,
  evidence_ref, confidence,
  training_slot_required
}
```

One candidate is one bounded incremental action, for example “start mastery
rank 2 -> 3 for skill S2,” not “fully build operator X.” A large goal must be
decomposed into level, elite, mastery, module, material-farming, and verification
steps.

## 2. Core utility

The required base form is:

```text
utility(a) =
    weighted_goal_delta(a)
  - resource_cost(a)
  - time_cost(a)
  - opportunity_cost(a)
  - uncertainty_risk(a)
```

Because finite reward loss is a separate product requirement, the implemented
form is:

```text
utility(a) =
    goal_benefit(a)
  + deadline_loss_avoidance(a)
  - resource_cost(a)
  - time_cost(a)
  - opportunity_cost(a)
  - uncertainty_risk(a)
```

`deadline_loss_avoidance` is not an extra goal weight; it is an explicit,
separable representation of an irreversible loss. Hard deadline feasibility is
checked before this score is computed.

All score terms are expressed in “utility points” for explanation. Native units
(sanity, LMD, item count, hours) remain the source of truth.

## 3. Goal benefit

### 3.1 Weight vector

Provisional starting weights, normalized to sum to 1:

| Dimension | Weight | Meaning |
|---|---:|---|
| `story` | 0.25 | main story, permanent stage first clears, permanent progression |
| `events` | 0.25 | time-limited stage/shop/task rewards |
| `tactical` | 0.25 | verified marginal capability for relevant modes/stages |
| `collection` | 0.15 | explicit collection goals and operator development breadth |
| `routine` | 0.10 | daily/weekly, annihilation, base, resource efficiency |

```text
goal_benefit(a) = 100 * Σ_i w_i * delta_i(a)
```

`delta_i` is normalized to `[0,1]` by the evidence layer:

| Dimension | Normalization proposal |
|---|---|
| story | fraction of target chapter/stage value secured; first clear > repeat drop |
| events | fraction of finite reward set secured before deadline |
| tactical | marginal reduction in a verified capability gap for named modes/stages |
| collection | progress toward explicitly configured acquisition/development goal |
| routine | fraction of a required routine objective closed, with hard caps respected |

Normalization rules must be versioned. A raw “stage clear” is not automatically
worth 1.0 for every goal; evidence and context determine the delta.

## 4. Deadline term

### 4.1 Hard feasibility gate

For a deadline-sensitive candidate:

```text
expected_finish = now + wall_time_hours + safety_buffer
expected_finish <= deadline_at
```

If false, the candidate is rejected before scoring.

If a finite reward is deadline-sensitive but `deadline_at` is unknown, the
candidate is rejected with `deadline:UNKNOWN`. It is never assumed to be safe.

### 4.2 Loss-avoidance score

With default parameters:

```text
remaining_hours = max(0, deadline_at - now)
urgency = clamp(
  (deadline_horizon_hours - remaining_hours)
  / (deadline_horizon_hours - deadline_safety_hours),
  0, 1
)

deadline_loss_avoidance =
  deadline_bonus_points
  * loss_if_missed
  * urgency
  * (1.0 if irreversible_loss else 0.7)
```

Defaults:

- `deadline_horizon_hours = 72`
- `deadline_safety_hours = 2`
- `deadline_bonus_points = 30`

`loss_if_missed` is `[0,1]` and must cite the finite reward set and source.
`irreversible_loss` distinguishes content/shop expiry from a temporary ranking
delay.

### 4.3 Critical band

A candidate is placed in the `critical` band when:

```text
remaining_hours <= 24 and loss_if_missed >= 0.5
```

The critical-band flag is a **lexicographic pre-sort key**, not a score bonus.
This prevents a large weighted score from hiding an approaching irreversible
loss. Within the same band, utility and tie-breakers decide.

Order:

```text
critical band first
then final utility
then deadline loss points
then lower total raw resource consumption
```

## 5. Resource cost

### 5.1 Native resource vector

Never collapse the vector before feasibility checking:

```text
resources(a) = {
  sanity: s,
  lmd: l,
  exp: e,
  material:rare: m1,
  material:module-block: m2,
  event-currency:E: c,
  premium:originium: p,
  medicine:expiring:B: b
}
```

Hard filter:

```text
for every required resource r:
  decision_available(r) >= required(a,r)
```

Unknown, stale, conflicting, or reserved values fail closed.

### 5.2 Scalar accounting cost

For ranking only:

```text
sanity_component =
  sanity_cost_points * min(1, sanity_required / sanity_budget)

material_component =
  Σ_r shadow_points_per_unit(r) * amount_required(r)

resource_cost =
  min(100, sanity_component + material_component)
```

Default synthetic values in the prototype:

| Resource | Shadow points per unit |
|---|---:|
| sanity | budget-normalized, max 20 |
| LMD | 0.00004 |
| rare material | 8 |
| module block | 20 |
| chip | 3 |
| event currency | 0 separately; restricted to its event shop |
| premium currency | not shadow-priced; permission gate applies |

Shadow prices are tunable experiment parameters. They must be shown to the user
and must not be interpreted as market prices.

## 6. Time cost

```text
time_cost =
  wall_time_cost_points
  * min(1, wall_time_hours / wall_time_budget_hours)
```

Default: 12 points over a 24-hour planning window.

For training, wall-clock time may run concurrently with other actions. The
candidate should therefore distinguish:

- active planning time;
- occupancy time;
- completion time;
- whether another action can proceed concurrently.

The current prototype uses one wall-time field and does not claim a complete
concurrency scheduler.

## 7. Opportunity cost

Opportunity cost uses the feasible candidate pool, not a hidden global score.

### 7.1 Pre-score

First compute a score without opportunity cost to avoid circular ranking:

```text
pre_score(b) =
  goal_benefit(b)
  + deadline_loss_avoidance(b)
  - resource_cost(b)
  - time_cost(b)
  - uncertainty_risk(b)
```

### 7.2 Conflict ratio

For candidates `a` and `b` that need shared resources:

```text
resource_overlap =
  max over shared r of
  min(a_r, b_r) / max(a_r, b_r, 1)

time_overlap =
  min(a_time, b_time) / max(a_time, b_time, 1)

conflict(a,b) = clamp(0.7 * resource_overlap + 0.3 * time_overlap)
```

### 7.3 Displacement penalty

```text
opportunity_cost(a) =
  opportunity_cost_points
  * max over b != a of
    [ conflict(a,b) * max(0, pre_score(b)) / 100 ]
```

Default cap: 15 points.

This is a displacement premium, not a second physical inventory subtraction.
Physical reservations are handled separately. The output names the strongest
displacing candidate so the trade-off is inspectable.

### 7.4 Limitation

The prototype scores individual candidates, not a full multi-period portfolio.
A later optimizer may use integer programming for material and time allocation.
Until then, the planner presents a small ranked set rather than claiming a
globally optimal schedule.

## 8. Uncertainty risk

```text
uncertainty_risk =
  uncertainty_cost_points * (1 - confidence)
```

Default: 20 points.

Additional penalties or hard gates apply to:

- unknown or stale state;
- conflicting observations;
- unsupported drop rates;
- ambiguous operator ownership;
- unverified tactical tags.

Unknown/stale values that are required for feasibility are blocking, not merely
an uncertainty deduction. Score uncertainty only applies to feasible candidates
whose evidence is known but imperfect.

## 9. Operator development as incremental capability

Each upgrade is separate:

| Action | Inputs | Output evidence |
|---|---|---|
| level step | LMD, EXP, stage time | level read-back |
| elite step | chips, materials, LMD | elite/level cap read-back |
| skill rank step | books, materials, LMD | rank read-back |
| mastery step | materials, LMD, training occupancy | mastery read-back after collection |
| module unlock/level | module materials, tasks, LMD | module page read-back |

For each action, deterministic code computes:

```text
tactical_marginal =
  capability_gain
  * mode_relevance
  * substitute_scarcity
  * evidence_confidence
```

Where:

- `capability_gain`: new mechanic, range, block, uptime, damage threshold, or
  survivability that the current account lacks;
- `mode_relevance`: relevance to named active modes/stages;
- `substitute_scarcity`: 1.0 if no verified substitute exists, lower when the
  account already covers the role;
- `evidence_confidence`: confidence in both mechanics and the claimed gap.

This is a structured alternative to a universal operator tier list. A lower
rarity operator can score higher when they fill a verified gap.

Before spending materials after a failed stage, diagnosis order is:

1. recognition/execution failure;
2. deployment order, direction, or skill timing;
3. substitute availability;
4. material/level shortfall;
5. upgrade as a confirmed remedy.

An upgrade cannot be justified solely by “failed once.”

## 10. Pareto and incomparability handling

Candidate `a` dominates `b` when:

- every goal delta is at least as high;
- every required resource amount is no greater;
- wall time is no greater;
- deadline risk is no greater; and
- confidence is at least as high,

with at least one strict improvement.

Dominated candidates are rejected with a reason. If two candidates are
incomparable:

- show both on the frontier;
- show which goal favors each;
- do not silently average away a hard deadline;
- if the utility difference is inside the combined confidence margin, mark the
  decision `UNSTABLE` and ask the user rather than manufacturing certainty.

The isolated MVP prototype demonstrates ranking and alternative explanation;
full Pareto-frontier UI is a follow-up item.

## 11. Worked synthetic example

Inputs:

- now: `2026-12-03T20:00+08:00`
- event deadline: `2026-12-05T03:59+08:00`
- event candidate: 126 sanity, 2 h, confidence 0.90
- story candidate: 72 sanity, 1.5 h, confidence 0.82
- module candidate: 48 sanity, 1 module block, 80,000 LMD, 1.25 h

### Event candidate

```text
goal_benefit          = 22.25
deadline_avoidance    ≈ 15.44
sanity cost           = 12.60
time cost             = 1.00
uncertainty           = 2.00
opportunity           ≈ 0.93
final utility         ≈ 21.16
```

### Story candidate

```text
goal_benefit          = 21.50
deadline_avoidance    = 0
sanity cost           = 7.20
time cost             = 0.75
uncertainty           = 3.60
opportunity           ≈ 2.07
final utility         ≈ 7.88
```

The event candidate wins because it captures a close finite reward while still
contributing to the event goal. The story candidate remains a credible
alternative if event currency/shop stock is already sufficient; this is why
live plan generation needs fresh shop state.

The module candidate scores lower in this synthetic snapshot because one module
block receives a 20-point accounting penalty and the training slot is occupied
for a different mastery action. It is not a universal statement about module
value.

## 12. Sensitivity analysis

The prototype perturbs each weight by ±0.10 (10 percentage points in normalized
proportion, then renormalizes) and reports the selected action and whether it
changed.

Synthetic demo result: all ten one-at-a-time perturbations keep
`event-farm-page1` selected. This demonstrates reproducibility only; it does not
prove the weights are correct.

Required interpretation:

- stable rank: the choice is not an artifact of a single small weight change;
- unstable rank: show both candidates and the dimension that changes the result;
- if two dimensions interact, run a later pairwise/global sensitivity grid;
- never tune weights silently to force a preferred answer.

## 13. Replan triggers and anti-churn

Replan when a material change occurs:

- new operator/inventory/training observation;
- training/workshop completion;
- event deadline or shop stock changes;
- stage unlock, first clear, or new verified failure;
- material receipt/consumption or reservation change;
- stale/conflicting state;
- user preference or autonomy-tier change.

Do not replan repeatedly when:

- only elapsed time changed but no deadline band or state field crossed a
  threshold;
- the top candidate and approval state are unchanged;
- a previous action is still active.

Proposed materiality thresholds:

- score rank changes;
- a deadline band changes;
- a resource falls below a required amount or protected floor;
- target/stock changes by any finite amount;
- a required observation becomes stale;
- a failure or completion event occurs.

The planner must keep the last decision fingerprint and emit “no material
change; keep plan” instead of churn.

## 14. Source and version discipline

For every resource or drop-rate input:

- record source name and version/date;
- record uncertainty and applicability;
- prefer ranges over false precision;
- do not import historical event prices as current prices;
- revalidate on game update, event rotation, or conflicting reports.

Farm projections use a range:

```text
expected_runs = ceil(required_amount / expected_drop_per_run)
low_runs      = ceil(required_amount / high_drop_per_run)
high_runs     = ceil(required_amount / low_drop_per_run)
```

Reserve the high-run estimate for permission requests until live evidence
narrows it.
