# MVP — offline recommendation and admission rehearsal

## Boundaries

Codex or a rules author proposes typed goals, evidence, alternative upgrades and explanations. It cannot grant permissions, certify unknown state, or commit user preferences. Deterministic code owns the checks, ranking and decision record. A future MAA adapter may execute one already-approved operation, never choose targets. This package has no MAA, OCR, emulator, game, scheduler or payment adapter.

| Module | Implemented here |
|---|---|
| `state`, `models`, schema | Validate the actual synthetic profile with Draft 2020-12, field-level provenance, UTC-offset times, unknowns, inventory, reservations, training and verified stage windows; compute snapshot/action digests. |
| `generation` | Normalize unique proposal IDs; size finite-event batches from one finite shop row and current balance; suppress exhausted goals; derive one module step from ownership, level, mechanic, mode and substitute coverage. Other action classes use explicit templates, not fabricated observations. |
| `economics`, `scoring` | Compute net balances, shortfalls and native costs; separate weighted progress, deadline, time, uncertainty and best displaced feasible alternative. No conversion to real money or unverified game rates. |
| `planner`, `permissions` | Rank domain-feasible proposals even when there is no authority to act. Independently decide admission; check tier, synthetic ownership, verified target, cutoff, run/sanity bounds, action and actual-state fingerprints. `simulate_start` dry-runs admission in one in-memory session; it cannot issue commands. |
| `cli` | Print structured recommendation, native costs and worst case, evidence-derived bounds, alternative, rejection and permission reasons, snapshot fingerprint and sensitivity results. Default T1, no lease. |

Run under Python 3.12 with the pinned dependency in `requirements.txt`, from `projects/arknights-account-planner/`:

```sh
python -B -m unittest discover -s tests -v
python -B -m account_planner.cli --profile data/synthetic_account.json
python -B -m account_planner.cli --profile data/synthetic_account.json --tier 3 --simulate-lease
```

Synthetic fixture → validate → generate → reject physical infeasibility → compare alternatives → report hard permission decision → optionally simulate admission. There is no unattended loop. Re-run on a meaningful observation or authorized preference change; the demo does not edit input. The same command and fixture reproduce the decision in fixture time (not today's account).

## Test and delivery plan

1. Verify fixed task/branch and existing receipt; review only the isolated deliverables. Reproduce baseline tests and check counterexamples, not just the green count.
2. Validate schema and reject bad metadata/unknowns. Test incremental upgrades with substitutes, reservations, stocked/empty event targets, a smaller tail, urgency and weight changes.
3. Test no lease, competing controller, bounded routine, ordinary medicine, rare/major material, premium/irreversible action, stale approval, changed class, replay and an occupied/unknown training slot. Keep recommendation separate from permission.
4. Run `git diff --check`, inspect allowlisted staged content, run the checkpoint precheck, publish artifacts then receipt on the sole task branch. Re-fetch and compare committed trees. Independent acceptance belongs to upstream.

## Integration backlog (not authorization)

Only after independent P0 acceptance **and a separately scoped integration decision**: specify the actual lease owner/expiry/preflight interface and local observation/provenance adapter. Start recommendation-only. A later supervised transaction must reacquire state and lease, atomically consume one approval, post the actual resource delta once and record settlement before the next operation. For unexplained failure stop, downgrade immediately and require supervised requalification. Never start a second controller. No automatic promotions or schedule changes.

This isolated implementation does not validate real mechanics/drop rates, calibrate weights, persist approvals across restarts, collect screenshots, optimize a multi-period portfolio, or implement the future lease. Session-local synthetic approver objects are test inputs, not a trust boundary for real financial or game actions. No live integration test has been run.
