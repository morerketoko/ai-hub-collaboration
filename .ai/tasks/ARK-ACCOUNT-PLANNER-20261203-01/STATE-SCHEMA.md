# State schema — observation contract 1.1

The normative Draft 2020-12 document is `projects/arknights-account-planner/schema/account-state.schema.json`. The CLI validates the profile inside the demo bundle against this *same* schema before projecting inventory and training. The wrapper contains proposals and weights, not observations. Schema/loader reject a non-synthetic profile. The isolated fixture is not an export format for private data.

## Addressing and typing

A fact is addressed by `(subject, field)` in `profile.facts[subject][field]`. Subject keys, schema version, fixture ID and snapshot timestamp are structural metadata, not inferred game facts. Every decision field is an observation with `value` (typed or null), `provenance` and optional `unit`. Different fields of the same operator, skill or shop row can have different sources and ages. An absent field means not observed, never an empty set or a numerical zero. A verified empty list, false or zero is a legitimate observation. Require coherent series (same region, stage difficulty, module branch, etc.) before joining fields.

| Domain / subject convention | Examples of separately observed fields |
|---|---|
| `operator/<id>`, plus subkeys per skill/module | owned, rarity, level, elite; skill rank/mastery; module unlocked, branch, level. A borrowed operator is not evidence of ownership. |
| `inventory/<resource>`, `medicine/<batch>` | balance and unit for sanity, LMD, EXP, skill/promotion/ordinary materials, chips, module material, currencies; reserved amount; batch count, restore amount, expiry. Permanent medicine is a distinct resource; unknown expiry is not permanence. |
| `base/<room>`, `workshop/<job>`, `training/slot` | occupants, recipe, target, occupied flag and completion timestamp; elapsed timer alone does not free the training slot. |
| `stage/<id>`, `event/<id>`, `annihilation/<id>` | story/event status, first clear, stage reward claimed; high kills separately from weekly income/cap; battle closes separately from shop. |
| `shop/<row>`, `routine/<period>` | finite flag, stock, price, currency and deadline; daily/weekly required and claimed items and reset time. Multiple rows stay distinct. Demo sizes a single row only. |
| `goals/<kind>`, `capability/<operator-or-mode>` | collection or recruitment goal must have user-supplied provenance; missing means unconfigured. Coverage, substitutes, mechanics, applicable mode and evidence references stay separate from raw roster facts. |

Example: `facts["operator/SYN-OP-BETA/module-1"]["module_level"]` contains `{value: 0, provenance: ...}`. Its substitute coverage refers to the named lane in the fixture, not a universal ranking. The synthetic profile uses a `SYN-` ID. Schema constrains numeric bounds, enum/type/date structure; schema validity does not establish the source's authenticity or whether any stage was cleared.

## Provenance and freshness

Required: `source` (game screen / MAA OCR / public versioned data / user supplied / historical inference / planner derived), offset-aware `observed_at`, verification status and confidence in [0,1] or null. `valid_until` is optional and exclusive. Conflict, absent confidence, future evidence or unknown value stops the dependent decision. An unverified or inferred inventory cannot fund an action. For a multi-source disagreement, retain both observations locally and publish no resolved balance until a fresh independent reading clears the conflict. Static public mechanics cannot supply private ownership.

The simulator hashes the entire synthetic source snapshot and the projected balances, reservations and training state. A changed material state invalidates previous approval and bound proposals. Snapshot-derived proposals conservatively expire at the earliest supplied field expiry; this can cause earlier re-observation than a dependency-specific expiry. Deadline-sensitive facts and the execution window must be known before admission. A future adapter must assign explicit TTLs to volatile facts (at most next reset for a periodic objective; re-observe balances and training immediately before spending).

## Privacy and authority

No raw screenshots, identifiers, credentials or account exports belong on this branch. Roster, economic ledger and observation history would remain local in a future approved integration. This round uses only the checked-in synthetic bundle. A synthetic flag is an admission check, **not** automatic anonymization. The source/ownership vocabulary is a design; no live acquisition or controller is included.
