# STATE SCHEMA — local-first Account Profile

- Normative machine schema:
  `projects/arknights-account-planner/schema/account-state.schema.json`
- Prototype is synthetic-only. The schema is intended for a future local store;
  it is not evidence that a live ingestion path exists.

## 1. Design rules

1. **Unknown is not zero.** Missing, null, conflicting, stale, and unsupported
   values remain unknown. No planner arithmetic may substitute `0`.
2. **Every decision field carries provenance.** At minimum: source,
   `observed_at`, verification state, confidence, and optional `valid_until`.
3. **Raw state stays local.** Public collaboration exports may contain synthetic
   IDs and sanitized shape only.
4. **Derived values are labelled.** Tactical tags, marginal values, and
   material equivalents must name their source facts and algorithm version.
5. **Reservation is explicit.** Inventory quantities are physical observations;
   planned or already approved reservations are separate ledger entries.
6. **User goals are configuration.** Collection targets exist only when the
   user explicitly supplies them.

## 2. Top-level object

| Field | Type | Notes |
|---|---|---|
| `schema_version` | string | `1.0.0` |
| `profile_id` | string | local pseudonym; never UID, nickname, or device serial |
| `synthetic` | boolean | exports and tests must be `true` |
| `observed_at` | timestamp | aggregate snapshot time |
| `timezone` | string | `Asia/Shanghai` for the current product |
| `operators` | operator[] | owned and explicitly tracked unowned goal operators |
| `inventory` | map resource_id -> quantity | typed by stable local resource IDs |
| `base` | base | facilities and drone state |
| `training` | training | zero or one active training job |
| `progress` | progress | story, events, annihilation, daily, weekly |
| `events` | event[] | shop, deadlines, stage progress |
| `collection_goals` | string[] | user-configured only |
| `capabilities` | capability[] | derived tactical tags with evidence |

## 3. Provenance envelope

```json
{
  "source": "maa_ocr",
  "observed_at": "2026-12-03T19:58:00+08:00",
  "verification": "verified",
  "confidence": 0.97,
  "valid_until": "2026-12-04T02:00:00+08:00"
}
```

| Field | Meaning |
|---|---|
| `source` | `game_screen`, `maa_ocr`, `public_game_data`, `user_supplied`, `historical_inference`, `planner_derived` |
| `verification` | `verified`, `unverified`, `inferred`, `conflicting`, `unknown` |
| `confidence` | 0..1 or null; a confidence of 1 does not extend `valid_until` |
| `valid_until` | hard freshness boundary for decisions that consume state |

Decision-state function:

```text
verification in {unknown, conflicting}       -> UNKNOWN
confidence is null                           -> UNKNOWN
observed_at > now                            -> UNKNOWN
valid_until is known and now > valid_until   -> STALE
verification = unverified                    -> UNVERIFIED
otherwise                                    -> FRESH
```

`UNVERIFIED` may support research or recommendation but cannot alone authorize
a resource-consuming action. `UNKNOWN` and `STALE` block any candidate that
depends on the field.

## 4. Quantity and inventory

```json
{
  "value": 1,
  "unit": "count",
  "provenance": { "...": "..." }
}
```

- `value: null` is unknown. It is distinct from `value: 0`.
- `unit` prevents arithmetic between incompatible quantities.
- Resource IDs are namespaced categories, for example:
  - `sanity`
  - `lmd`
  - `exp`
  - `material:rare`
  - `material:module-block`
  - `event-currency:<event_id>`
  - `medicine:expiring:<batch_id>`
  - `medicine:stable`
  - `premium:originium`
  - `premium:gacha-ticket`

Inventory records physical available quantity only. A separate deterministic
reservation ledger must record:

- planned consumption;
- approved-but-not-started consumption;
- protected reserve;
- event currency locked to a specific shop;
- uncertain drop expectations.

Avoiding double counting:

```text
decision_available(r) =
  observed_quantity(r)
  - approved_reservations(r)
  - protected_floor(r)
```

Farm estimates and unopened random boxes are expectations, not inventory.
Workshop byproducts and shop exchanges are added once, at receipt time.

## 5. Operators

Each operator stores facts, not a tier rank:

- `owned` (boolean/null)
- `rarity` (1..6/null)
- `elite` (0..2/null)
- `level` (integer/null)
- `skills[skill_id] = {rank: 1..7|null, mastery: 0..3|null}`
- `modules[module_id] = {unlocked: boolean|null, level: 0..3|null}`
- one provenance envelope covering the observation

The schema permits unowned goal operators so collection planning is possible,
but an unowned operator cannot be used as a current tactical substitute.

Derived fields are not written back into raw operator facts:

- marginal capability gain;
- tactical overlap/substitute score;
- material requirement vector;
- expected acquisition cost;
- evidence confidence.

Those belong to `Candidate` records and audit output.

## 6. Training, base, and occupancy

`training` contains zero or one active job:

```json
{
  "operator_id": "SYN-OP-ALPHA",
  "skill_id": "S3",
  "target_mastery": 3,
  "completes_at": "2026-12-04T06:00:00+08:00",
  "provenance": { "...": "..." }
}
```

- An occupied slot makes any other training-start candidate infeasible.
- Never interrupt an existing job unless a separate, explicitly approved policy
  allows it.
- Starting training is not the same as mastering the skill. Completion must be
  read back from the operator detail.

Base facilities store occupancy, production item, completion time, and
provenance. Planner acceleration decisions must compare the actual bottleneck
and available drone quantity; base layout changes are outside routine autonomy.

## 7. Progress, events, and shops

Progress uses stable map/stage IDs and explicit status values rather than prose:

- `unopened`, `available`, `cleared`, `three_star`, `reward_claimed`
- annihilation: best kill count, weekly-cap progress, stage reward state,
  map deadline
- daily/weekly: completed item IDs, claimable item IDs, expiry

Event shops store every finite item separately:

- page number;
- finite/unlimited flag;
- remaining stock;
- unit price and currency ID;
- priority class.

“First two pages cleared” is derived by summing finite stock, not stored as a
free-text claim.

## 8. Tactical capability

Capability tags are planner-derived and evidence-linked, for example:

```json
{
  "tag": "sustained-lane-hold",
  "level": 0.72,
  "operators": ["SYN-OP-BETA", "SYN-OP-GAMMA"],
  "evidence": "verified clears plus explicit range/block/skill-cycle review",
  "provenance": { "...": "..." }
}
```

Tags are not universal truth. A tag must state:

- mode/stage applicability;
- source operator facts;
- verified evidence vs inference;
- review date;
- expiration/recheck trigger when game mechanics change.

If a tactical failure has not been diagnosed, the planner must not increase an
operator's score merely to compensate for recognition or execution uncertainty.

## 9. Privacy and export boundary

Never collect or export:

- in-game UID, nickname, friend code, account binding data;
- device serial, emulator path, MAA profile, screenshots, raw OCR/log files;
- full private roster or inventory exports in collaboration branches;
- credentials, cookies, tokens, payment data.

Permitted collaboration export:

- schema;
- fictional synthetic examples;
- aggregate test results;
- design and policy documents.

A future local export should use an allowlist serializer, not “remove sensitive
keys” after copying. The serializer should emit only declared fields and should
set `synthetic: true` for demonstration artifacts.

## 10. Staleness policy proposal

Initial defaults for experimentation:

| Domain | `valid_until` proposal |
|---|---|
| sanity, event currency, shop stock | next game refresh or shorter |
| training occupancy | completion time / recheck before action |
| operator level/skill/module | 24 h, or immediately after mutation |
| base production | 4 h or before acceleration |
| public drop-rate table | explicit version/date, recheck on game update |
| daily/weekly progress | next refresh boundary |

These are proposals, not verified optima. The correct boundary is always the
field's own `valid_until`; a default must not widen an explicit expiry.

## 11. Validation invariants

- Schema version is exact.
- Synthetic test artifacts are marked synthetic.
- Every quantity has provenance, even when value is null.
- Every operator and event has provenance.
- IDs are stable local IDs; no display-name matching is required.
- Training contains at most one active job.
- A finite shop row cannot have null stock and still enter arithmetic; it
  becomes unknown and blocks purchase optimization.
- No planner can set inventory or operator fact values; it can only propose a
  future write with evidence and a new observation checkpoint.
