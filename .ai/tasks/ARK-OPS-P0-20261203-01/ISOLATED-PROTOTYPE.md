# Reproduce the offline evidence

## Full offline acceptance — one command

On Windows with CPython 3.12, `jsonschema`, `pwsh`, both fixed Git commits available locally, and the pinned read-only program inputs, run from `projects/arknights-p0-stabilization`:

```powershell
python -B flow_lab.py --full $PublisherZip --runtime $ReadOnlyRuntime --skill $ReadOnlySkill --companion $ReadOnlyCompanion --scratch $SeparateScratchParent
```

The command exited **0**. It ran **80 tests** (39 pinned Planner, 17 lease/readback, 7 controller-boundary, 17 end-to-end), the source/transform experiments and the 582-file static inventory. The source control exits remained **0 / 2 / 0**, with non-probing preflight **0**, 597 verified entries, input postcheck unchanged. The runner exports an explicit list of program, schema, test and synthetic fixture blobs from Planner `90f3a15d8fb9e638570ab21b135486a83185acc9`, verifies their Git IDs, and removes its temporary copy and ledgers on exit. It does not read a Planner working copy or account profile. Code: [fixed lab](https://github.com/morerketoko/ai-hub-collaboration/tree/ec5281c2e6e64a4f846c44b621a852b9ff42bef0/projects/arknights-p0-stabilization).

**What crossed the boundary.** A spawned broker acquired the device lease, invoked the real pinned Planner's `EventRehearsal.begin()` on a simulated world, then committed both the operation and the effective job's expected SHA-256 in one transaction. The test driver sent a length-limited JSON frame containing the actual bytes through a Windows process pipe. At the source-bound adapter callback the simulated consumer checked the active interval, fresh state read from the durable world, hold status and the digest of the delivered bytes. In one transaction it used those bytes, recorded the synthetic effect and updated the world's balances. A new database connection read the result. Planner settlement had to match the observed after-state fingerprint. The ledger required signed corroboration before release; the real Planner then supplied a new plan, not permission to run it. Specifically, Planner computes the next recommendation **inside reconciliation**; the broker returns it only after corroboration and release.

| Passed synthetic route | Runs | Sanity / event currency change | Readback, release and next admission |
|---|---:|---:|---|
| Receiver, published six-run Planner fixture | 6 | −126 / +180 | corroborated, released, `story-stage-gamma` **BLOCKED** |
| CLI, one run left to fund the shop | 1 | −21 / +30 | corroborated, released, same next admission **BLOCKED** |
| Companion, same one-run snapshot | 1 | −21 / +30 | corroborated, released, same next admission **BLOCKED** |

For the one-run cases the fixture starts with 270 rather than 120 units of event currency; the Planner chooses the smaller batch. The lab does not silently truncate a six-run decision for a single-run interface. The receiver's batch is one **synthetic** consumer event, not six real battles. The command prints one sanitized receipt summary per successful role, including the admitted digest and after-state fingerprint.

**Negative evidence:** wrong interval, changed job, byte-different equivalent JSON, path instead of bytes, denied permission, unsupported batch, a separately updated world, manual occupancy, cancellation and a prior contradiction admitted no new effect. A lost post-action readback or an interruption between settlement and corroboration blocked the next broker process. An unexpected reward or protected-resource deduction returned `STOP`, not success. Restart after a successful run preserved the funded shop and did not execute the next suggestion. All observers and accruals here are fixtures; no real UI, private data, policies, keys or resources are involved.

## Three source-bound adapters and payload review

Follow-up code: [`4a2996284bcf1bd5a4cf0105524b0b2e4bfee77e`](https://github.com/morerketoko/ai-hub-collaboration/tree/4a2996284bcf1bd5a4cf0105524b0b2e4bfee77e/projects/arknights-p0-stabilization). From that directory on the tested Windows host, run:

```powershell
python -B -m unittest -v test_lease test_readback
python -B conformance_lab.py --runtime $ReadOnlyRuntime --skill $ReadOnlySkill --companion $ReadOnlyCompanion
python -B payload_review.py --runtime $ReadOnlyRuntime
```

| Gate | Observed result |
|---|---|
| Existing kernel lease, recovery and authenticated readback suite | **17/17**, exit 0. |
| Source-bound adapter suite | **7/7**, exit 0. All nine ordered holder/contender pairs denied both a second local admission and a separate Windows process at the kernel guard. Each role subsequently completed its own synthetic action upon handover. A pending operation left by **any** of the three blocked every new role and the companion exit request. |
| Local boundary behavior | The actual receiver queue check, PowerShell preview/device-cardinality check, and companion worker's final cancel check each produced zero simulated effects when appropriate. Denied admission, stale state and replay never reached the fake effect. A separately allowed synthetic exit had its own operation and receipt. |
| Payload binding | Source review exited 0: 2 negative legacy examples, 1 positive control; 3 valid and 3 invalid reference cases. Details in `RUNTIME-INTEGRITY.md`. |
| Receiver source checks | Rerun against all 597 archive entries: publisher **0**, observed overlay **2**, reconstructed **0**, non-probing preflight **0**. Installed source postcheck unchanged and scratch removed. |

The harness checks full source hashes before extracting specific statements, does not import an installed controller, and never runs the installed PowerShell script. Receiver and worker statements run with fake bindings. A new `pwsh` evaluates only the pinned wrapper's selected option/guard statements with synthetic device enumeration and a fixed marker instead of its native command. The marker is a request; only the common gate can append a fake effect. No child runs MAA, ADB or emulator code. These are source-bound adapter tests, **not** whole-controller executions, dynamic proof that every deployed writer cooperates, authenticated Planner approvals or deployment authorization. The first run surfaced a host text-decoding diagnostic on PowerShell's rejection path; the final harness checks raw output and the expected rejection reason, then passed without that diagnostic.

## Original lease/readback experiments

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
