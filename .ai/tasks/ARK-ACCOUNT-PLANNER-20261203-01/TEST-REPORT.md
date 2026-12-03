# TEST REPORT — isolated Account Planner prototype

- Date: `2026-12-03`
- Scope: synthetic data only
- Live game/MAA/emulator/Skill/runtime actions: `0`
- Overall prototype result: `PASS`
- Design acceptance: pending independent upstream review

## 1. Environment

| Item | Value |
|---|---|
| OS | Windows |
| Python | 3.12 |
| Test framework | standard-library `unittest` |
| Network use | none during tests |
| Account data | synthetic fixture only |
| Execution adapter | absent by design |

## 2. Commands and results

All commands were run from
`projects/arknights-account-planner/`:

| Command | Exit | Result |
|---|---:|---|
| `python -m unittest discover -s tests -v` | 0 | 13 tests, 0 failures, 0 errors |
| `python -m account_planner.cli --profile data/synthetic_account.json` | 0 | Ranked plan, alternative, rejection reasons and sensitivity output |
| `python -m compileall -q account_planner tests` | 0 | Syntax/bytecode compilation passed; caches removed afterward |
| `python -m json.tool data/synthetic_account.json` | 0 | Fixture JSON syntax valid |
| `python -m json.tool schema/account-state.schema.json` | 0 | Schema JSON syntax valid |
| `git diff --check` | 0 | No whitespace errors |
| restricted privacy/path scan | no hits | No absolute-drive paths, file URLs, credential assignments, or authorization-header values |

The privacy scan is a known-pattern check, not proof that no sensitive data can
ever be present. Manual review also confirmed synthetic IDs only.

## 3. Test matrix

| ID | Scenario | Expected | Result |
|---|---|---|---|
| T01 | Synthetic event deadline versus story | Event ranks first and alternative is shown | PASS |
| T02 | `quantity.value = null` | Required action blocked as `UNKNOWN` | PASS |
| T03 | Required inventory observed but unverified | Consumption blocked as `UNVERIFIED` | PASS |
| T04 | `valid_until` in the past | Required action blocked as `STALE` | PASS |
| T05 | Required sanity exceeds observed amount | `SHORTFALL` block | PASS |
| T06 | Equal goals, 12 h vs 71 h deadlines | 12 h action wins and enters critical band | PASS |
| T07 | Deadline-sensitive action without deadline | `deadline:UNKNOWN` block | PASS |
| T08 | Scarce module step | Approval required; matching state-bound token allows; wrong state fingerprint stays gated | PASS |
| T09 | Premium action without authorization | Approval required with “prohibited by default” reason | PASS |
| T10 | Tier 3 without P0 lease | Blocked | PASS |
| T11 | Tier 1 free-UI game mutation | Blocked | PASS |
| T12 | Active training slot | New training action blocked | PASS |
| T13 | Weight sensitivity | Ten deterministic one-at-a-time scenarios | PASS |

## 4. Demo observations

Synthetic fixture time: `2026-12-03T20:00:00+08:00`.

| Observation | Value |
|---|---|
| Selected action | `event-farm-page1` |
| Final utility | `21.15` |
| Best alternative | `story-stage-gamma`, utility `7.88` |
| Selected execution | `ALLOWED` under a simulated active lease and tier 3 |
| Pending approval in ranked set | `module-upgrade-beta` |
| Mastery rejection | `material:rare:UNVERIFIED` and occupied training slot |
| Premium fixture rejection | `originium:UNKNOWN:not observed` |
| Sensitivity | all ten ±0.10 one-at-a-time perturbations retained the same top action |

The result demonstrates deterministic ranking and explanation. It does not prove
that the provisional weights are optimal or that the synthetic expected result
matches a live account.

## 5. Acceptance-oriented evidence

| Criterion | Result | Evidence |
|---|---|---|
| AC-01 tunable five dimensions | PASS | `OBJECTIVE-MODEL.md` §§3, 12; `GoalWeights` |
| AC-02 deadline urgency explicit | PASS | Hard gate, critical band, loss term; T06/T07 |
| AC-03 provenance/freshness/unknown | PASS | `STATE-SCHEMA.md`; machine schema; T02-T04 |
| AC-04 incremental operator growth | PASS | `OBJECTIVE-MODEL.md` §9; synthetic mastery/module actions |
| AC-05 resource-class separation | PASS | `OBJECTIVE-MODEL.md` §§5-8; permission matrix §8 |
| AC-06 alternatives and explanation | PASS | T01 and CLI output |
| AC-07 permission gates and tiers | PASS | `PERMISSION-MATRIX.md`; T08-T12 |
| AC-08 role separation | PASS | `MVP.md` §§2-3 |
| AC-09 synthetic prototype tests | PASS | 13/13 tests |
| AC-10 no live changes | PASS | No execution adapter; zero game actions; privacy scan |
| AC-11 remote readback | PENDING at report-writing time | Final branch SHA is recorded after push/readback in the handoff |

## 6. Limitations and untested items

- Machine JSON Schema was syntax-checked but not validated with a full
  `jsonschema` implementation in this environment.
- Protected-floor reservation ledger and multi-period portfolio optimization
  are designed but not implemented in the MVP prototype.
- Full Pareto-frontier presentation is designed but not implemented.
- No live OCR, MAA, emulator, account, purchase, gacha, medicine, material,
  battle, or schedule path was exercised.
- P0 lease is represented by a boolean gate for demonstration only.
- Provisional score weights and shadow prices are not empirically calibrated.

These are implementation limitations, not claims of live verification.
