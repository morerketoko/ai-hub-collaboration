# PRODUCT SPEC — Arknights Account Planner

- Task: `ARK-ACCOUNT-PLANNER-20261203-01`
- Status: design proposal, isolated synthetic-data prototype only
- Dependency: `ARK-OPS-P0-20261203-01` must be independently accepted before
  any live integration
- User preference: balanced account development; progressive authorization
  of non-paid gameplay operations; explicit confirmation for major resource
  consumption

## 1. Product purpose

The Account Planner converts the existing narrative checklist and growth queue
into a state-aware recommendation system. It should answer three questions
every run:

1. What changed in the account since the last verified observation?
2. Among a small set of feasible actions, which produces the best balanced
   progress per unit of scarce resource and time?
3. What may the executor do now, what needs explicit approval, and what must
   stop because state or ownership is uncertain?

The planner is not a tier-list generator. It compares incremental actions using
the account's actual capabilities, deadlines, inventory, occupancy, and
verified tactical gaps.

## 2. Preference interpretation

### 2.1 Balanced development

The user preference is a product fact. The following weights are a provisional
starting proposal, not an empirical optimum:

| Goal dimension | Provisional weight |
|---|---:|
| Main story / permanent progression | 25 |
| Time-limited events / finite rewards | 25 |
| Tactical capability / roster coverage | 25 |
| Collection / operator development | 15 |
| Routine activity / resource efficiency | 10 |

The weights must be user-adjustable, visible in every ranking, and tested with
one-at-a-time sensitivity analysis. Time-limited loss is additionally modeled
by hard deadline feasibility and an explicit urgency term; it is never hidden
only inside the event weight.

### 2.2 Progressive autonomy

The intended progression is:

`observe-only -> recommend -> supervised execution -> bounded routine autonomy`

This does not grant blanket authorization. Premium currency, paid purchases,
all gacha (including a free pull), scarce materials, irreversible
choices, and policy/schedule changes remain separately gated. A higher autonomy
tier can remove per-run prompting for a bounded routine class; it cannot waive
a resource permission gate.

### 2.3 Major-resource confirmation

A confirmation request must state:

- exact action and target;
- exact amount and resource class;
- expected result;
- best alternative displaced;
- worst-case cost and irreversibility;
- state fingerprint and expiry;
- verification or rollback path.

Approval is one-action and state-bound. It is consumed when the action starts,
the target changes, the amount changes, the relevant inventory changes, or the
request expires.

## 3. Goals

- Produce a transparent candidate ranking with at least one credible
  alternative.
- Respect unknown and stale state instead of treating it as zero.
- Enforce hard feasibility and permission gates before scoring.
- Model operator growth as incremental level, elite, mastery, and module steps.
- Distinguish ordinary sanity, expiring medicine, stable medicine, farmable
  materials, rare materials, event currency, and premium currency.
- Replan only after a meaningful state, deadline, preference, occupancy, or
  failure event.
- Keep deterministic arithmetic and policy decisions outside the LLM.

## 4. Non-goals

- No claim that the provisional weights are optimal.
- No opaque single “account power” score.
- No automatic use of rare materials, premium currency, paid purchases, or
  gacha.
- No real-account ingestion, screenshot upload, or account-identifier export.
- No live MAA job creation, emulator control, schedule mutation, or Skill edit.
- No reinforcement-learning pipeline in the MVP.
- No recommendation that compensates for an undiagnosed tactical failure by
  blindly upgrading an operator.

## 5. System roles

| Component | Responsibility |
|---|---|
| Codex / LLM | Interpret user intent, propose goals, research uncertain mechanics, explain trade-offs, draft but not commit preference changes |
| Deterministic planner | Validate state, calculate resource vectors, check deadlines and training occupancy, filter candidates, score, enforce permissions, write audit records |
| Account state store | Local-first typed profile with provenance and freshness |
| MAA adapter | Execute an already-approved bounded action; never choose priorities or override gates |
| User | Approve major resources, premium/irreversible actions, and changes to policy or autonomy tier |

## 6. Planning loop

1. **Observe**: load only fresh, provenance-labelled fields.
2. **Detect changes**: compare state fingerprint with the previous checkpoint.
3. **Generate**: have the LLM/rules layer propose a small candidate set.
4. **Normalize**: convert proposals into typed actions and resource vectors.
5. **Filter**: reject unknown/stale inputs, shortages, occupied training,
   deadline infeasibility, controller conflicts, and permission blocks.
6. **Score**: compute goal benefit, deadline loss avoidance, direct costs,
   opportunity cost, and uncertainty.
7. **Explain**: show the selected action, best alternative, rejected actions,
   and pending approvals.
8. **Bound**: emit target, maximum runs, sanity budget, expected finish time,
   stop conditions, and verification criteria.
9. **Execute**: only through the P0 lease and permission gate.
10. **Reconcile**: read back actual consumption and result; replan only if the
    state materially differs.

## 7. User-facing output

### 7.1 Normal recommendation

```text
Decision: farm finite event rewards (bounded)
Target: synthetic event stage E-07
Budget: 126 sanity, maximum 6 runs, expected 2 h
Why: deadline approaching; best balanced gain per resource unit
Alternative: clear one unfinished story stage (lower final utility)
Verification: event currency delta, sanity delta, shop stock delta
Unknowns: none
Execution: recommendation only by default; allowed only in the separate bounded T3 simulation
```

### 7.2 Approval required

```text
Action: unlock one module step for synthetic operator BETA
Consumes: 1 module block, 80,000 LMD, 48 sanity
Expected: module level 1; tactical delta +0.45 after substitute overlap
Alternative considered: event farming; the shared budget fits both in this snapshot
Worst case: the listed resources are spent without the expected tactical improvement; no guaranteed refund
Approval: exact action + current state fingerprint; expires in 20 minutes
Execution: blocked until approval
```

### 7.3 Unknown or stale state

```text
Decision: stopped
Reason: inventory field `material:module-block` is UNKNOWN/STALE
Affected candidate: module upgrade
Safe next step: re-observe the inventory field or choose a candidate that does
not consume it
```

## 8. UX rules

- Place the decision and execution status before the detailed score table.
- Always show the best credible alternative and the primary trade-off.
- Show native resource units; utility points are an explanation aid, not a
  currency or an account-power metric.
- Show confidence and evidence age for every non-trivial claim.
- Show “unknown” explicitly; never render a substituted zero.
- Show hard failures separately from low-score alternatives.
- Keep approval requests atomic and impossible to batch into a blanket grant.

## 9. Success measures for a later live pilot

- Zero approvals bypassed or replayed against changed state.
- Zero unknown fields converted to zero.
- All executed actions have target, bounded run count, resource budget, and
  read-back evidence.
- Recommendation explanations remain stable under small weight perturbations
  or explicitly report rank instability.
- At least one measured comparison between predicted and actual resource use.
- No increase in unexplained tactical failures or wasted scarce materials.

These are pilot metrics, not claims about the current prototype.

## 10. Risks and mitigations

| Risk | Mitigation |
|---|---|
| LLM invents operator capability or inventory | Typed schema; unknown remains unknown; evidence link required |
| Score hides a hard deadline | Deadline feasibility gate + urgency band + loss term |
| Weights encode unstated user preference | Visible tunable parameters; sensitivity report |
| Optimizer overuses scarce materials | Confirmation gate + protected-floor policy + opportunity cost |
| OCR drift or stale state | Provenance/freshness; stop before consumption |
| Two controllers operate the game | P0 lease required before any execution tier |
| Planner churn | Replan triggers and a minimum materiality threshold |
| Utility optimization substitutes for tactical diagnosis | Record failure cause first; upgrade only after capability-gap diagnosis |

## 11. Rollout boundary

MVP is recommendation-only and synthetic-data tested. Live observation,
supervised execution, and bounded routine autonomy require separate acceptance
after P0. This task does not authorize or implement any of those transitions.
