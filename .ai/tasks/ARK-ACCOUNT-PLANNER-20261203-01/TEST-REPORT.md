# Test evidence — 2026-12-04 isolated recheck

**Scope:** synthetic-only Python process; no execution adapter. **Observed:** Python 3.12.0, `jsonschema` 4.26.0. No fixtures or observations drawn from an account or deployed Skill in this recheck. Independent acceptance is pending.

## Reproduce

From `projects/arknights-account-planner/` on the delivered commit (dependency in `requirements.txt`):

```sh
python -B -m unittest discover -s tests -v
python -B -m account_planner.cli --profile data/synthetic_account.json
python -B -m account_planner.cli --profile data/synthetic_account.json --tier 3 --simulate-lease
python -B -m account_planner.cli --profile data/synthetic_account.json --tier 3 --simulate-lease --controller-busy
python -B -m account_planner.rehearsal
```

| Command | Exit | Observed |
|---|---:|---|
| `unittest` | 0 | 39 cases, 0 failures/errors; includes the prior 30 plus 9 settlement/ownership regressions |
| CLI default | 0 | Recommends `event-farm-page1`, bounded at 6 runs / 126 sanity; execution `BLOCKED` |
| CLI T3, synthetic lease | 0 | Same recommendation; simulated gate `ALLOWED`; module alternative `APPROVAL_REQUIRED` |
| CLI T3, busy controller | 0 | Same recommendation; admission `BLOCKED` |
| Offline settlement exercise | 0 | Three independent fixture outcomes: `RECONCILED`, `STOP/T2`, `STOP/T0` |

At prior submission `172b87a4b3cc0e367f8e193a3f2cf7bffe4e8f33`, one simulated session could admit both the event and story targets from the same unchanged snapshot. `test_second_target_or_new_observation_does_not_clear_in_flight` now checks different targets and different observations while an admission remains outstanding. The `test_rehearsal` suite also checks independent observed totals (210→84 sanity and 120→300 event currency), a correctly smaller batch, duplicate and conflicting records, late protected-resource evidence, stale/malformed outputs and failure to acquire simulated authority. The success fixture yields a story recommendation with admission **blocked**; the failure fixtures produce no next action. No account or recorded game observations were used.

CLI exit zero means it produced a decision, **not** game success. The event utility is 22.09 vs story 9.95; 10/10 one-at-a-time perturbations retain the event. A separate story-only setting changes the selection. Snapshot/checkpoint numbers describe this fixture only.

## Baseline vs repaired behavior

At `bf2f3e542e194a46fb8dbf0b5495b18ac8233083` the original 13 tests passed. Five direct synthetic probes additionally found: a module block disguised as routine and a zero-run request returned `ALLOWED`; unknown training occupancy allowed training; T0 observation and eligible T3 free navigation returned `BLOCKED`. The new assertions exercise both sides, including a valid bounded run. The old CLI assumed a lease by default and its schema was syntax-checked only. Neither is used as evidence of live authority.

| Coverage | Evidence (test names or groups) |
|---|---|
| Schema, freshness, unknown != zero, conflicting/inferred spend inputs | `test_schema_and_provenance_on_individual_fields`, `test_reject_bad_rarity_and_timestamp`, null/stale/unverified inventory and inferred/unknown training cases. Conflicting evidence uses the same unknown gate; private OCR was not tested. |
| Ranking and real displacement | `test_reservations_and_true_displacement`, `test_critical_band_explained_even_when_score_lower`, `test_user_weights_can_reverse_the_order`, sensitivity and alternative tests |
| Generated candidate depends on state | `test_smaller_tail_and_finite_shop_already_covered`, `test_unknown_shop_never_generates_farm`, `test_verified_substitute_reduces_marginal_gain` |
| Permission independent of utility | `test_recommendation_without_lease_or_promoted_tier`, `test_routine_does_not_inherit_spending_authority`, `test_medicine_and_irreversible_require_confirmation`, read-only/navigation and premium tests |
| Approval scope and replay | `test_changed_state_approval_replay_and_class_binding`, `test_changed_snapshot_requires_new_proposals`, `test_same_routine_cannot_restart_without_readback` |

During recheck, a regression revealed that optional date-time validation was not active in the local validator: a bad offset-less value reached the loader rather than failing schema validation. A named format checker now enforces timezone-aware timestamps in the schema path; the negative test passes.

**Not tested / not claimed:** live lease, account gains, drop-rate accuracy, externally authenticated approvals, or autonomous gameplay. The future promotion and downgrade policy is specified, not deployed. See `RECEIPT.md` for fixed baseline/artifact IDs and the scope/acceptance matrix; the final receipt SHA is external to the receipt itself.
