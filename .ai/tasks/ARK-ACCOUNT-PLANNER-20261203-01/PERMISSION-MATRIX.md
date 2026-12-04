# PERMISSION MATRIX — progressive autonomy and hard resource gates

- Scope: design and isolated policy simulation only
- No live permission is granted by this document
- Live execution remains blocked until `ARK-OPS-P0-20261203-01` is accepted

## 1. Non-negotiable defaults

| Action class | Default authority |
|---|---|
| Read game state, public research, inspect sanitized logs | Allowed read-only |
| Build plans, simulate costs, compare candidates | Allowed |
| Reversible/free navigation and UI inspection | Allowed after P0 controller/ownership safeguards pass |
| Routine sanity-consuming farming / known daily tasks | Progressive autonomy; initially one verified target, budget, deadline window, bounded run count; no unattended expansion |
| Use ordinary consumables or medicine | Confirmation required until the existing Skill/receiver policy conflict is reconciled |
| Consume scarce/limited materials, module blocks, or limited event items | Explicit confirmation required |
| Spend Originium, premium currency, paid purchases, or gacha | Prohibited by default; only an exact fresh authorization for a named action may override |
| Irreversible account choice or uncertain consequence | Confirmation required |
| Change Skill policy, automation schedule, or execution permissions | Separate scoped authorization |

“Progressive autonomy” changes how often an already-safe routine action needs a
human prompt. It never lowers a hard resource class.

## 2. Autonomy tiers

| Tier | Name | Permitted output | Game mutation | Required safeguards |
|---|---|---|---|---|
| T0 | Observe only | Read verified state, public research, sanitized logs | None | Local privacy boundary |
| T1 | Recommend | Plans, simulations, ranked alternatives, approval drafts | None | Typed state and reproducibility |
| T2 | Supervised execution | Free UI plus one approved bounded action at a time | Yes, with user present | P0 lease, fresh state, action approval where required, stop control |
| T3 | Bounded routine autonomy | Daily routine and bounded sanity actions from an approved class | Yes, no consumption of protected resource classes | P0 lease, target/budget/run/time bounds, read-back, automatic downgrade |

T3 is not “full account autonomy.” It excludes premium, scarce materials,
ordinary consumables until separately reconciled, irreversible choices, base
layout changes, and policy/schedule changes.

## 3. Action-class matrix

Legend: `A` allowed, `C` confirmation, `P` prohibited, `R` read-only.

| Class | T0 | T1 | T2 | T3 | Notes |
|---|---|---|---|---|---|
| Public research / log analysis | R | A | A | A | sanitized data only |
| Plan / simulate / explain | R | A | A | A | no game mutation |
| Read game screen / OCR | R | R | A | A | verified evidence; no raw export |
| Free reversible navigation | P | P | A | A | lease + controller clear |
| Mail attachment claim | P | P | A | A | claim only; never delete mail or open links |
| Daily/weekly/event reward claim | P | P | A | A | no duplicate claim intent |
| Routine sanity farming | P | P | C | A | exact target, run cap, sanity cap, deadline window |
| Known daily task with no scarce spend | P | P | A | A | bounded, known, verified |
| Recruitment start with protected tags | P | P | C | C | no expedite ticket; preserve high-rarity opportunity |
| Ordinary medicine/food | P | P | C | C | current policy conflict unresolved |
| Event-currency purchase of finite shop item | P | P | C | C | per-event budget may be pre-approved, not open-ended |
| Scarce growth material / module block | P | P | C | C | exact amount, target, worst case |
| Training start using scarce materials | P | P | C | C | never interrupt active training |
| Module unlock/level | P | P | C | C | task prerequisite and material vector |
| Base layout / facility reconstruction | P | P | C | C | outside routine autonomy |
| Annihilation unknown/leaky proxy | P | P | P | P | manual/verified plan only until 400 and replay verified |
| Originium / premium currency | P | P | P | P | exact fresh override only |
| Paid purchase / cash | P | P | P | P | no override in routine product scope |
| Gacha, including a free pull | P | P | P | P | no inherited exception; requires fresh explicit action-specific authorization |
| Account binding / credential change | P | P | P | P | outside product |
| Skill/runtime/schedule mutation | P | P | P | P | separate scoped task |
| Live integration or permission-tier change | P | P | P | P | separate authorization and review |

## 4. Approval lifecycle

### 4.1 Request construction

An approval request must contain:

```text
request_id
action_id
target
action_class
exact resource vector
expected result
best displaced alternative
worst-case cost
reversibility / rollback
state_fingerprint
issued_at, expires_at
evidence references
```

The request is displayed in native units and includes the current value, the
post-action projected range, and protected reserve impact.

### 4.2 Approval token

```text
ApprovalToken {
  request_id,
  action_id,
  action_fingerprint,
  state_fingerprint,
  approved_by,
  approved_at,
  expires_at,
  scope = "one action"
}
```

The token is valid only when all fingerprints match. It cannot be reused after:

- action start;
- target change;
- amount/resource change;
- relevant inventory/training/shop state change;
- expiry;
- controller-owner change;
- user stop.

### 4.3 Execution sequence

1. Planner proposes a candidate.
2. Deterministic gate computes resource vector, unknown/stale checks, and worst
   case.
3. User approves the exact request.
4. Executor reacquires fresh state and the P0 lease.
5. Fingerprints must match; otherwise return `APPROVAL_STALE`.
6. Consume token immediately before action start.
7. Read back actual consumption and result.
8. If actual differs beyond tolerance, stop and downgrade the tier.

A lower tier may still perform the action with approval if its other safeguards
pass; tier promotion is not required to ask the user.

## 5. State and controller gates

All game-mutating tiers require:

- P0 lease held by this executor;
- no competing MAA/controller;
- no active battle or unresolved action unless it is the exact target;
- target page/context observed;
- required state fields fresh;
- no unresolved conflict between game screen and runtime log;
- stop path available.

The P0 expected contract is:

- acquire/renew/release lease;
- owner identity and expiry;
- controller/battle preflight;
- exclusive command channel;
- evidence record for every owned interval.

This task designs against that contract but must not implement, simulate a real
lease, or bypass it.

## 6. Per-class promotion gates

Promotion is per action class, not a single account-wide switch.

| Transition | Evidence proposal |
|---|---|
| T0 -> T1 | schema validation; deterministic tests; dry-run only |
| T1 -> T2 | P0 accepted; ownership preflight; at least 3 supervised trial runs; zero permission or controller violations; correct rollback |
| T2 -> T3 for routine sanity | at least 10 supervised bounded runs; exact target/run/sanity match; read-back in every run; no unexplained failure; user grants class-specific tier |

The numbers are provisional. The decision record must name the evidence.
No promotion occurs automatically from elapsed time alone.

## 7. Immediate stop / downgrade conditions

Stop before the next action when any of these occurs:

- unknown/stale/conflicting field required by the action;
- controller ownership ambiguous;
- P0 lease lost or expired;
- unexpected resource deduction;
- wrong target, wrong amount, wrong run count, or wrong battle;
- approval fingerprint mismatch;
- an action starts without a required approval;
- active training would be interrupted;
- annihilation proxy has a known leak or is not verified at 400;
- event/shop deadline changed and invalidates the plan;
- user says stop;
- model score conflicts with a hard gate.

Downgrade:

| Event | Action |
|---|---|
| First unexplained operational mismatch | T3 -> T2 immediately; preserve audit evidence |
| Second unexplained mismatch | T2 -> T1 |
| Any permission bypass or premium/scarce unauthorized spend | T3/T2 -> T0; incident report; new explicit user decision required |
| Controller conflict | Stop; do not auto-retry; reacquire only after ownership verified |
| Stale state | Stop affected class; other independent read-only analysis may continue |

Recovery requires:

- root cause;
- evidence;
- regression or checklist change;
- a supervised re-run;
- user approval to restore a tier.

## 8. Resource-specific rules

### 8.1 Ordinary sanity

- only after higher-value finite work has been checked;
- exact stage/target and bounded runs;
- natural sanity before consumable restoration;
- run count based on actual single-run cost and current balance;
- smaller final batch when full repeat groups do not fit;
- no stone refresh.

### 8.2 Medicine and food

The existing narrative Skill permits bounded use of surplus/expiring medicines,
while the public receiver/wrapper policy observed in the prior audit is more
restrictive. Until that conflict is reconciled by a reviewed policy, Account
Planner defaults to **explicit confirmation for every medicine batch**.

The request must include:

- batch ID and expiry;
- unit restoration;
- number of units;
- why the target is valuable now;
- resulting sanity and bounded runs;
- fallback if sanity exceeds the useful batch.

### 8.3 Event currency and finite shop

- Event currency is scoped to its event; it is not generic LMD.
- A per-event finite shop budget may be confirmed after stock/deadline review.
- The approval does not authorize premium or non-event currency use.
- Re-read stock and total price before each batch because shop pages can rotate.

### 8.4 Scarce materials and module blocks

- show current count, protected floor, material requirement, and missing amount;
- show whether the upgrade is the confirmed remedy for a tactical gap;
- show substitute operators and opportunity cost;
- no “upgrade to compensate” after an undiagnosed failure;
- approval expires on any relevant inventory change.

### 8.5 Premium and gacha

- default is prohibited;
- no routine tier can permit them;
- only a fresh, specific, user-authored authorization can permit a named action;
- a free label is evidence of cost, never permission; require fresh explicit consent even when the cost is zero;
- no ten-pull, no follow-up pull, no paid refresh.

## 9. Audit record

Every proposed and executed action records:

```text
timestamp
state_fingerprint
plan_fingerprint
candidate scores and alternative
permission class and gate results
approval request/token IDs
lease interval
predicted resource vector
actual resource delta
target and bounded run count
verification source
stop/downgrade events
```

Sensitive values remain local. Public reports include only synthetic examples,
outcomes, and sanitized policy evidence.

## 10. Policy precedence

```text
system/user safety rules
  > permission matrix and scoped authorization
  > P0 controller/ownership gate
  > hard feasibility and unknown/stale gates
  > objective score
```

A high score can never override a higher layer. If two rules conflict, the
planner stops and reports the conflict rather than choosing the more permissive
interpretation.
