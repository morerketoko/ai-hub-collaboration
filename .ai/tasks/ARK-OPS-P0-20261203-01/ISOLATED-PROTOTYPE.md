# Reproduce the offline evidence

Source/test snapshot: [`3afe3d4da8fc9e1ab297c5f71a445cff00d5d12b`](https://github.com/morerketoko/ai-hub-collaboration/tree/3afe3d4da8fc9e1ab297c5f71a445cff00d5d12b/projects/arknights-p0-stabilization). Windows host, CPython 3.12.0 stdlib, Windows PowerShell or pwsh for one interoperability case; tested with pwsh 7.6.9. Run from `projects/arknights-p0-stabilization`. No emulator, MAA installation or account is required for lease tests. Nothing is installed into either Skill.

```powershell
python -B -m unittest -v test_lease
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
| Windows lease suite | 10/10, exit 0 | Interprocess exclusion, storage and operation recovery as itemized below. |
| Separate pinned Planner regression suite | 39/39, exit 0 | Reproduces **its own** synthetic behavior. Not a P0/Planner integration run. |

The source experiment verifies published member hashes before invoking any package code. A separate interpreter runs the published receiver entrypoint with isolation, no bytecode and an audit hook denying subprocess, network, shell and dynamic-library loading. It does **not** import or execute the changed monolithic runtime. Only dummy target/profile/binding values are created. Source bytes are compared before/after and temporary copies are deleted by the harness. No platform-wide sandbox assurance is inferred from the Python audit hook.

## Per-case lease evidence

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

**Limitations:** no hardware/network actions, real manual-presence sensors, child-job cancellation, cross-user ACL test, restart across OS boots, filesystem failure/power-cut test, real approval authentication or proof that a running queue is idle. The PowerShell test covers exclusion, not a production PowerShell wrapper. Recovery observations and policy decisions are injected fixtures; the prototype does not grant any game permission.
