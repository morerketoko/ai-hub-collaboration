# Reproduce the offline evidence

Fixed source/test snapshot: [`d6cca99ca13d6925b9fde814226fd8d461c1c8bb`](https://github.com/morerketoko/ai-hub-collaboration/tree/d6cca99ca13d6925b9fde814226fd8d461c1c8bb/projects/arknights-p0-stabilization). Windows host, CPython 3.12.0 stdlib, Windows PowerShell or pwsh for one interoperability case; tested with pwsh 7.6.9. Run from `projects/arknights-p0-stabilization`. No emulator, MAA installation or account is required for lease tests. Nothing is installed into either Skill.

```powershell
python -B -m unittest -v test_lease test_readback
python -B entrypoints.py $PublisherZip --list
python -B source_lab.py --archive $PublisherZip --runtime $ReadOnlySourceDirectory --scratch $SeparateScratchParent
```

The last command is for an investigator with the **exact** pinned local source and published archive. It does not fetch private files. It reads only the installed manifest and three named Python files, checks hashes, and constructs a fresh directory outside the deployment. A reviewer without those inputs can still run the entire synthetic lease suite. Do not download a different version or substitute production paths as placeholders to obtain a green result.

## Actual outcomes

| Experiment | Expected / observed | What it establishes |
|---|---|---|
| Official 597-file source tree, synthetic binding, `ark.py check --task sss` | 0 / 0 | Published distribution is internally consistent in this fixture. |
| Installed manifest and three specific source overlays, same synthetic task | 2 / 2 | Names the mismatching Python file; `game_completion_claimed=false`. No stale real-account binding to mask the source error. |
| Same manifest and binding, **only** replace runtime by the exact reconstructed bytes | 0 / 0 | The guarded path now passes; no manifest regeneration. |
| Actual `preflight(..., probe=False)` on reconstructed tree | 0 / 0 | Config, integrity and expected-path checks pass; `environment_probed=false`, `game_actions=0`. The expected CLI path is a zero-byte placeholder, not an executable test. |
| Windows lease and readback suite | 17/17, exit 0 | Original ten lease cases plus seven authenticated, cross-interval readback cases. Repeated in a clean export from committed Git objects. |
| Separate pinned Planner regression suite | 39/39, exit 0 | Reproduces **its own** synthetic behavior. Not a P0/Planner integration run. |

The source experiment verifies published member hashes before invoking any package code. A separate interpreter runs the published receiver entrypoint with isolation, no bytecode and an audit hook denying subprocess, network, shell and dynamic-library loading. It does **not** import or execute the changed monolithic runtime. Only dummy target/profile/binding values are created. Source bytes are compared before/after and temporary copies are deleted by the harness. No platform-wide sandbox assurance is inferred from the Python audit hook.

## Per-case lease evidence

The original ten cases are retained. Their shared fixture now provisions a random device-specific issuer key before reserving work. This is a fresh synthetic ledger format, not an in-place upgrade or key-enrollment tool for any previous database.

| Test (prefix `test_`) | Observed invariant |
|---|---|
| `other_process_same_and_different_device` | While a child holds a synthetic CLI interval, the receiver cannot acquire that key; a different key succeeds. Child exits cleanly and first key is reusable. |
| `dotnet_file_share_none_interoperability` | A separate pwsh/.NET process receives Windows sharing violation 32 under the Python handle (mapped to test exit 23), then opens the same file after release (0). |
| `exception_cleanup` | Exception after acquire but before intent leaves the device reusable. |
| `expiry_renew_deadline` | A heartbeat renews TTL but cannot extend absolute deadline. Exact TTL/deadline boundary denies action, and another caller cannot steal the live handle. |
| `manual_cancel_and_unknown_occupation` | Busy/unknown blocks acquisition; loss of clearance or explicit cancellation latches refusal for the interval. |
| `partial_or_missing_storage_is_not_recreated` | No automatic ledger initialization; duplicate provisioning and unrecognized target aliases fail. |
| `crash_never_auto_recovers` | Hard exit 17 leaves owner evidence. Wrong token, missing idle/manual proof, inaccessible or matching live identity block. Dead, idle, cleared interval with no unsettled effect can be explicitly recovered. |
| `unknown_effect_quarantined_after_crash` | Hard exit between reservation and readback leaves the device held for reconciliation, even after acquiring the OS guard and proving death. |
| `policy_state_replay_and_readback` | Lease does not override rejected policy or changed digest. One outstanding operation, replay denied in a new interval; identical receipt recorded once. |
| `conflicting_readback_holds_device` | Conflict stops the current interval and persists a hold that prevents another owner admitting new work. |

### Seven additional cases (`test_readback.py`)

| Test (prefix `test_`) | What actually happened |
|---|---|
| `identical_across_intervals_is_idempotent_and_not_a_grant` | A verified repeat appends one event; it cannot turn rejected policy into an admission. |
| `conflict_between_intervals_survives_a_new_process` | With no owner active, conflicting evidence is preserved alongside the original. A fresh interpreter cannot acquire; later matching evidence does not clear the hold. |
| `invalid_or_misbound_input_cannot_amend_or_hold` | Wrong issuer, edited payload, wrong original interval/state/device, unknown operation or uncompleted operation produces no readback or hold. Normal owner settlement cannot overwrite its predecessor. |
| `pin_is_per_device_and_unenrolled_mutations_refused` | Issuer A cannot attest device B; a ledger with no enrolled source cannot reserve a mutation. |
| `evidence_id_equivocation_is_durable_and_auditable` | Two differing authenticated observations under one evidence ID remain inspectable; the original is retained and a hold is recorded. |
| `hold_orders_before_admission` | Two independent SQLite connections contend while a lease is active. The evidence writer takes the write transaction first; the waiting reservation is denied. |
| `admission_orders_before_hold_and_can_only_close_out` | Reverse transaction order: one already-reserved intent remains outstanding and can settle. Further reservation and renewal fail; ordinary recovery cannot clear the hold. |

The race tests synchronize on SQLite statement trace events; they do not replace the database or infer the order from sleeps. Only the fingerprint of the lab source key is stored in the device ledger. There is no automatic enrollment, rotation, real-device sender, or transport in this prototype.

**Limitations:** no hardware/network actions, real manual-presence sensors, child-job cancellation, cross-user ACL test, restart across OS boots, filesystem failure/power-cut test, real approval authentication or proof that a running queue is idle. The PowerShell test covers exclusion, not a production PowerShell wrapper. Recovery observations and policy decisions are injected fixtures; the prototype does not grant any game permission.
