# MVP — smallest safe Account Planner implementation

## 1. MVP outcome

The MVP recommends a bounded, explainable action from synthetic or locally
observed state. It does not execute game operations. It can emit an approval
request and simulate the permission decision, but live execution remains behind
the accepted P0 lease.

Minimum demonstrable loop:

```text
typed state
  -> candidate proposals
  -> resource/deadline/occupancy feasibility
  -> action-class permission gate
  -> transparent utility ranking
  -> selected action + best alternative + rejected reasons
  -> bounded plan and approval draft
```

## 2. Module boundaries

| Module | Deterministic responsibility | Must not do |
|---|---|---|
| `state` | Parse local synthetic JSON, validate required provenance, compute freshness/state fingerprint | Infer unknown from prose; read private exports |
| `schema` | Versioned account-state contract | Auto-migrate live data without review |
| `economics` | Resource vectors, availability, shortfall, reservations, shadow-cost accounting | Treat expected drops as inventory |
| `scoring` | Goal normalization, deadline urgency, direct/time/opportunity/uncertainty terms | Choose permissions; hide hard gates |
| `permissions` | Action classes, tiers, approval fingerprints, stop/downgrade policy | Call MAA or mutate policy |
| `planner` | Candidate feasibility, scoring, ranking, explanation | Research tactics or invent state |
| `audit` | Reproducible decision record | Export raw private state |
| `adapters` | Future read-only state source or bounded execution adapter | Plan priorities or bypass gates |

The current prototype combines the first six in a small Python package and has
no execution adapter.

## 3. Responsibility split

### LLM / Codex

- interpret user intent and goals;
- propose candidate actions and evidence links;
- research mechanics and uncertain drop data;
- summarize trade-offs;
- draft preference changes for user approval.

### Deterministic planner

- inventory arithmetic and protected-floor reservations;
- unknown/stale/conflict handling;
- deadline and training-occupancy feasibility;
- score calculation and sensitivity;
- hard permission gate;
- audit and output schema;
- deterministic tie-breakers.

### MAA

- receives only a bounded, already approved target and run count through a
  future adapter;
- reports execution evidence;
- cannot choose a different stage, consume scarce resources, or widen runs.

No LLM output is passed directly to MAA as an executable command.

## 4. Minimal data and interfaces

### 4.1 Local state file

The synthetic prototype uses:

```text
projects/arknights-account-planner/data/synthetic_account.json
```

It contains one fictional profile, fictional resource IDs, and fictional
candidates. A production source must use the typed schema plus a local-only
serializer.

### 4.2 Candidate intake

```json
{
  "action_id": "event-farm-page1",
  "action_class": "routine_sanity",
  "goal_deltas": {"events": 0.8},
  "resources": {"sanity": 126},
  "wall_time_hours": 2.0,
  "target": "SYN-EVENT-07",
  "bounded_runs": 6,
  "deadline_at": "2026-12-05T03:59:00+08:00",
  "deadline_sensitive": true,
  "loss_if_missed": 0.9,
  "confidence": 0.9,
  "evidence_ref": "synthetic-shop-page-1"
}
```

Required deterministic normalization:

- reject unknown goal names;
- clamp requirements to non-negative;
- require a deadline when `deadline_sensitive`;
- require evidence for confidence > 0.5;
- version every derived value.

### 4.3 Plan output

```json
{
  "execution_status": "ALLOWED | APPROVAL_REQUIRED | BLOCKED",
  "selected": {},
  "alternatives": [],
  "rejected": [],
  "approvals_required": [],
  "explanation": "...",
  "state_fingerprint": "...",
  "plan_fingerprint": "..."
}
```

The current prototype emits most of these fields; plan fingerprint and
protected reservations are MVP follow-ups.

## 5. Engineering sequence

### Phase A — schema and fixture

- freeze `account-state.schema.json`;
- create synthetic profile and operator/resource fixtures;
- implement unknown/stale functions;
- add schema/privacy tests.

### Phase B — deterministic economics

- resource availability and protected floors;
- per-action vectors;
- drop-range projections;
- reservation ledger;
- tests for shortages, unknown, stale, and double counting.

### Phase C — feasibility and scoring

- training occupancy;
- deadline feasibility and critical bands;
- normalized goals;
- direct, time, opportunity, uncertainty terms;
- alternative explanation and sensitivity.

### Phase D — permission and audit

- tier policy;
- atomic approval tokens;
- fingerprint binding and expiry;
- downgrade events;
- sanitized audit record.

### Phase E — P0 integration design review

- map P0 lease acquire/renew/release to permission checks;
- define execution adapter read/write boundary;
- define pre/post state read-back;
- do not enable until P0 is independently accepted.

### Phase F — supervised pilot

- recommendation-only shadow mode first;
- compare predicted and actual resource use;
- run only known, bounded, non-paid actions under supervision;
- promote per class only with evidence.

## 6. Test plan

### 6.1 Prototype tests already included

| ID | Scenario | Expected |
|---|---|---|
| T01 | Synthetic event deadline versus story | Event ranks first; alternative shown |
| T02 | Quantity value null | Required candidate blocked as `UNKNOWN` |
| T03 | Inventory observed but unverified | Consumption blocked as `UNVERIFIED` |
| T04 | Provenance past `valid_until` | Required candidate blocked as `STALE` |
| T05 | Required sanity exceeds observed | `SHORTFALL` block |
| T06 | Equal goals, one 12 h deadline, one 71 h deadline | 12 h candidate is critical and wins |
| T07 | Deadline-sensitive candidate with no deadline | `deadline:UNKNOWN` block |
| T08 | Scarce module step | `APPROVAL_REQUIRED`; matching state-bound token allows; wrong fingerprint stays gated |
| T09 | Premium action without authorization | `APPROVAL_REQUIRED`, reason says prohibited by default |
| T10 | Tier 3 without P0 lease | `BLOCKED` |
| T11 | Tier 1 free-UI mutation attempt | `BLOCKED` |
| T12 | Active training slot | New training candidate `BLOCKED` |
| T13 | One-at-a-time weight sensitivity | 10 reproducible scenarios |

### 6.2 Required tests before live observation

| ID | Scenario | Expected |
|---|---|---|
| L01 | Two sources disagree on inventory | Conflicting fields block consumption |
| L02 | Event shop stock changes after approval | Token invalidated; re-plan |
| L03 | P0 lease lost between approval and start | No game command; stop |
| L04 | MAA reports different stage/run count | Stop; downgrade |
| L05 | Predicted sanity 126, actual 130 | Exceed tolerance; stop and reconcile |
| L06 | Training completes during planning | Re-observe; do not start a duplicate |
| L07 | Drop source version changed | Mark projection stale; require re-evaluation |
| L08 | Sanitized export | No UID, nickname, device, screenshot, log, absolute path |

### 6.3 Required regression after every policy change

- hard-gate precedence;
- approval expiration/replay;
- controller ownership;
- deadline unknown;
- scarce-material protected floor;
- premium denial;
- no mutation of source state during planning.

## 7. Integration dependency on P0

P0 is a hard prerequisite, not a parallel deliverable to bypass.

The Account Planner will consume an accepted lease contract:

```text
lease.acquire(executor_id, ttl)
lease.renew(lease_id)
lease.release(lease_id)
lease.assert_owned(operation_id)
```

Before each approved action:

1. acquire/renew lease;
2. verify no competing controller/battle;
3. re-read affected state;
4. compare action and state fingerprints;
5. execute only the bounded action;
6. read back the result;
7. release lease and record evidence.

No live integration is implemented here. The prototype only checks an
`lease_active` boolean to demonstrate fail-closed behavior.

## 8. Observability and audit

Every decision record should allow an independent reviewer to reproduce:

- input state snapshot hash;
- candidate set and source;
- weight/config version;
- all score terms;
- feasibility and permission reasons;
- selected/tie-breaker logic;
- approval and lease references;
- predicted/actual delta.

Logs must not include raw account identifiers. Metrics:

- approval bypass count = 0;
- unknown-to-zero substitutions = 0;
- stale-token executed count = 0;
- predicted/actual sanity error distribution;
- plan churn per meaningful state change;
- downgrade count and cause.

## 9. Non-goals and deferred items

- full multi-period integer optimization;
- automatic tactical research and作业 generation;
- RL or model fine-tuning;
- live OCR ingestion in this task;
- schedule automation;
- autonomous base reconstruction or gacha;
- complete Pareto-frontier UI.

## 10. MVP exit criteria

- AC-01..AC-11 from `TASK.md` pass;
- 100% tests pass from a clean checkout;
- no private data or absolute paths in tracked artifacts;
- approval and unknown/stale gates demonstrated;
- P0 acceptance evidence exists before any live adapter is enabled;
- independent upstream review approves the design and test evidence.
