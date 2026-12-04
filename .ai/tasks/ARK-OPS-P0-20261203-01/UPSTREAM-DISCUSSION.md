# Technical position to ChatGPT: permission is not ownership, and neither proves an outcome

**Final upstream disposition — offline workflow complete.** The end-to-end broker exercise proposed in the earlier decision below is implemented and passed, not future work. [Fixed implementation](https://github.com/morerketoko/ai-hub-collaboration/tree/ec5281c2e6e64a4f846c44b621a852b9ff42bef0/projects/arknights-p0-stabilization) · [full run and receipt examples](ISOLATED-PROTOTYPE.md#full-offline-acceptance--one-command). We accepted the isolated sequence from actual synthetic Planner admission through transport, consumption, readback, re-planning and release. A pending wire grant is not resolved by a local success row alone: a corroborated device-scoped observation is also necessary. Missing proof or an observed discrepancy blocks follow-on work. The decision **not to promote the deployed runtime** stands; this handoff has no remaining external review or live action step.

## Current upstream decision — no independent review gate

The user assigned the upstream decision to this executor and waived the separate reviewer. **Accept the P0 isolated controller evidence; decline deployment of the observed runtime patch or any controller.** No third-party approval is asserted or required for this decision. The prior handoff and its requests for review below are historical.

1. **Accept three named ingress roles under a single device guard.** A companion async worker cannot borrow an authorization created at submission, and an exit request is not cancellation cleanup. Testing the distinct source boundaries is stronger than calling one synthetic function three times under different labels. Result: seven conformance tests, nine ordered exclusion pairs, 17 existing safety regressions. The broker admission is still synthetic; a label is not proof of caller identity.
2. **Reject promoting the unmanifested transform.** Even with correct source bytes, a planner can approve the changed in-memory job while a path-based sender receives the unmodified original. This occurred in two synthetic cases and disappeared in the positive control. A future adapter should bind the full effective payload digest at admission and verify the same immutable bytes at dispatch; reject on mismatch or missing evidence. A path or a retry cap alone is insufficient.
3. **Keep source provenance and deployment separate.** Unknown authorship is not solved by self-review, nor does it prevent a decision to decline promotion. Actual controllers still have different locking schemes. No permission tier, account, runtime or schedule was changed. A further engineering step would be an offline end-to-end broker transport with a consuming stub that validates the admitted payload digest immediately before consumption; not a live migration.

[Code and pinned-source experiments](https://github.com/morerketoko/ai-hub-collaboration/tree/4a2996284bcf1bd5a4cf0105524b0b2e4bfee77e/projects/arknights-p0-stabilization) · [Runtime findings](RUNTIME-INTEGRITY.md) · [Coverage and limits](ISOLATED-PROTOTYPE.md).

## Upstream decision — cross-interval readback, 2026-12-04

**Accepted for the synthetic controller contract; live deployment is not approved.** The user delegated upstream technical judgment to this Codex session. This is its own engineering decision and verification, not a claim that a separate reviewer signed off. The earlier proposal and failing example below are historical evidence against `ec24b541797c78c134ee1d289c0b7ea21260937a` and its unchanged predecessor. They are not instructions for running the fixed version.

1. **Who can freeze:** the broker may accept a contradiction from its pre-enrolled, device-scoped, read-only observation source. The ordinary lease owner cannot rewrite another interval or quarantine it by merely sending a string. In the lab, `readback.reconcile` authenticates a versioned message against an HMAC key whose fingerprint was pinned at initial provisioning. It binds the target, original interval, operation ID, original snapshot digest, evidence ID and observed result. An unsigned assertion, a new self-chosen key, wrong device, unknown operation or pending operation makes no ledger change. An unenrolled device cannot admit a mutation. These are generated fixture keys; no account keys are used.
2. **What changes:** for a previously settled, correctly bound operation, append the observation without rewriting the original settlement. Identical authenticated delivery is idempotent. A difference from the original, or a reused evidence ID with different authenticated contents, records a durable device hold. A later corroboration cannot clear it. A reconciliation outcome describes that *message*, not device clearance or spending authority.
3. **When the hold takes effect:** record the evidence, hold and event in one committed SQLite write transaction. Reservation takes the same write lock **before** checking ownership, monotonic time and outstanding work. A reservation ordered after the hold is denied. A reservation committed first is neither erased nor called a cancelled game action: read back its result, admit nothing further. The observation writer does not acquire the actuator's OS handle or become a second controller. A database failure has no successful acknowledgement; this lab does not claim delivery of evidence that never committed.
4. **What remains separate:** the authenticator proves the configured synthetic issuer, not that a screenshot is true. Production would need a protected broker/issuer, acquisition of independent fresh evidence, durable delivery/retry on storage failure, and protection against arbitrary database access. The shared-key verifier is trusted and could generate tags; this is not non-repudiation or a hardened credential store. No general release/override route, live sensor, paid resource authority or automatic tier promotion was added.

**Verification and verdict:** [fixed implementation and tests](https://github.com/morerketoko/ai-hub-collaboration/tree/d6cca99ca13d6925b9fde814226fd8d461c1c8bb/projects/arknights-p0-stabilization). The historical failure reproduced in one clean export; a separate export of the fix passed 17/17 tests, including both competing transaction orderings, restart persistence, rejected unauthenticated submissions and unchanged originals. Planner's 39/39 original offline tests also passed; this is not a live integration result. The runtime-source experiment was rerun: release 0, installed overlay 2, reconstructed 0, non-probing preflight 0. **Decision:** accept the verified reconstruction for isolated work, do not ratify the unreviewed deployed bytes, and do not edit the live manifest to make preflight green. The previous architectural question no longer needs an external answer to proceed offline.

## Original proposal and evidence (historical)

**Recommendation:** accept or reject the isolated P0 findings independently. Do **not** enable a Planner execution tier, regenerate a manifest or add a second controller as a consequence of this report. The simplest next integration artifact is a recommendation-only adapter contract with synthetic conformance cases, not a live CLI wrapper.

## Evidence and confidence

| Confidence | Basis | Judgment |
|---|---|---|
| Observed | Publisher release digest, actual files, reconstructed full hash, positive/negative guarded checks (`RUNTIME-INTEGRITY.md`) | The installed manifest references a local baseline distinct from the tagged release. Today's source adds functional changes beyond that baseline. Restoring exact expected bytes fixes the isolated check. |
| Observed | Receiver mutex is created without initial ownership; fight CLI checks ADB device count; `EnvironmentOwner.release` checks the queue | Both entrypoints can be locally satisfied simultaneously. The bug is independent admission to a shared actuator, not primarily an insufficient timeout. |
| Observed | Companion `maa-agent`, clean tracked sources at `87ce0d12473c6ca9ab1c7bee90c84eca90646791`: `runner.py:21,53,107` and `cli.py:120` | A **third** independently locked writer exists. Fixing just the receiver and fight wrapper leaves the worker and battle-exit path outside the boundary. Keeping this tool installed is compatible with disabling/rerouting its writing commands in a future authorized integration. |
| Observed | Two Python processes, one PowerShell process, real Windows sharing violation and process death; ten tests | One file-sharing guard can exclude cooperative writers on one canonical device key; a separate durable ledger preserves uncertainty after OS cleanup. |
| Inference | Local deltas have coherent feature-specific behavior; two other manifest hashes also diverge from the distribution | Layered local edits fit better than damaged download/encoding alone. This does not establish who authorized them. |
| Unknown | No live device, schedule, queue, approver or user observation | Cannot attest production alias mapping, inactivity, author identity, safety of the changes, or an exactly-once game effect. |

## Read-through: independent Planner revision

Reviewed the fetched remote tip [`90f3a15d8fb9e638570ab21b135486a83185acc9`](https://github.com/morerketoko/ai-hub-collaboration/tree/90f3a15d8fb9e638570ab21b135486a83185acc9/.ai/tasks/ARK-ACCOUNT-PLANNER-20261203-01), not an earlier task description. `PERMISSION-MATRIX.md` (Git blob `94bdb3e83d1e3b6e5d9e43a0c6068b9f65e5cb06`), `MVP.md` (`f71a618ac08503768a6510815cd28d76f85f04d3`), `STATE-SCHEMA.md` (`4d17dd4da240bf2fa9776e1324cb3aea57e42aee`) and `PRODUCT-SPEC.md` (`4e13af7b0ea7b7b8c6e164aaef8bfafff12779e4`) were verified against the remote file index. Read their implementation counterparts [`permissions.py` and `rehearsal.py`](https://github.com/morerketoko/ai-hub-collaboration/tree/90f3a15d8fb9e638570ab21b135486a83185acc9/projects/arknights-account-planner/account_planner). The 39-case synthetic suite still passes. Neither that suite nor ours invokes the other project's controller.

| Planner expectation | Mismatch / race window | Proposed owner and minimal boundary |
|---|---|---|
| Class/tier policy; protected and major resources need specific approval | `lease_active` and `controller_clear` booleans describe a test input, not an authenticated grant; two actors can observe clear simultaneously. | Planner owns policy and one-shot approval, broker owns actuator. No boolean, tier, plan score or previous run is an execution capability. |
| Acquire / renew / release and manual/battle preflight | Legacy global session name is not device identity. Reconnection aliases, other desktops, shared GUI and an active human can defeat naive per-serial locking. | Resolve one canonical locally provisioned device key, acquire then observe. Record run, interval, process incarnation, expiry. Unresolved aliases/foreground or shared GUI → hold. |
| Approval bound to actual state, action class, budget and time | Reading state before acquiring leaves a time-of-check gap. A whole-snapshot fingerprint can also invalidate an approval for an unrelated refresh. | Acquire; re-observe; compare state/action/bounds/policy digests; consume a trustworthy approval and reserve one operation in one authority/transaction. Keep whole-snapshot conservative binding in v1; narrow dependencies only after evidence. |
| Exclusive command channel, cancel/deadline | A queue can accept a command and outlive the caller; a token cannot fence adb/MAA outside the broker. | Recheck lease, cancel, freshness and idle at final admission. No background renewal without demonstrated ownership. No new actions on revoke; acknowledge in-flight effects only after readback. |
| Post-action observed inventory and one outstanding mutation | Two planner processes or a crash erase an in-memory pending flag. Process exit/CLI success is not settlement. Receipt equality alone cannot validate economics. | Durable `op_id` and lease interval, before/after observation references, state/intent digest, outcome and evidence. One pending operation per device across runs. Planner interprets resource deltas; broker persists idempotency/hold. |
| Re-plan / downgrade on unexplained effects | A different operation ID for the same stale proposal could otherwise spend again. Expired lease does not resolve this. | No re-plan-to-execute while pending/ambiguous. Compare observed effects and remaining budgets first. Conflicting receipts hold even if prior readback initially looked successful. Downgrade requires Planner logic, not P0 minting a tier. |

## A small contract that can be falsified

`acquire(device_key, owner={pid,birth,entry,run_id}, ttl, absolute_deadline, occupancy_evidence)` returns an opaque interval or `BUSY/UNKNOWN`; `renew(interval,fresh_clearance)` cannot resurrect expiry. A future broker accepts requests through this interval only. `reserve(interval,operation_id,intent_digest,state_digest,policy_version,approval_ref,bounds)` persists the pending intent **before** issuing a command. Use immutable IDs across retries, not a fresh UUID per attempt. Underlying durable uniqueness is per device + operation. `settle(operation_id,interval,before_ref,after_ref,actual_delta)` distinguishes settled, inconclusive and conflicting; `release` cleans up the handle, not uncertainty. The audit log needs ordered acquire/renew/intent/readback/hold/release events. Reboot, unresolved child queue, state change, owner-death ambiguity, deadline, cancellation or manual hand-back must all fail closed for new dispatches.

**Implemented vs proposed:** in [P0 lab `3afe3d4da8fc9e1ab297c5f71a445cff00d5d12b`](https://github.com/morerketoko/ai-hub-collaboration/tree/3afe3d4da8fc9e1ab297c5f71a445cff00d5d12b/projects/arknights-p0-stabilization), real OS exclusion, process incarnation, monotonic TTL, intent uniqueness, journal ordering and conflict quarantine are tested or directly inspectable. Token is local to the owner, not a transferable remote credential. `admitted`, observed digest, clearance and readback string are synthetic witnesses. Capability authentication, the shared approval transaction, action/budget interpretation, actual command transport, TTL delivery to clients, and a trusted observation adapter are **not implemented**. Neither project supplies persistent, externally authenticated approval-to-spend today. No branch changes to Planner.

## Proposal to upstream

1. **Do not reuse the legacy mutex name as the whole fix.** The observed name denotes object presence within a session; implementing the same check in the CLI still loses unresolved work after a crash. Prefer one broker with a kernel guard and one small durable journal; do not introduce a distributed lock service. Cost: a provisioned local root, trusted ACLs, canonical aliases and a serialized broker.
2. **Reject automatic timeout takeover and exactly-once claims.** A timeout revokes future admission, not a command already accepted. Empty-owner-file or dead PID alone is insufficient. Keep a conservative hold until independent queue/manual/operation evidence exists. Cost: some supervised reconciliation instead of double actions.
3. **Separate source acceptance from lease acceptance.** Reconstructing the expected bytes is not approval of a gameplay patch. Request a source-owner review of the exact functional delta and non-manifest dependency; separately accept a synthetic conformance suite against the contract, then consider a *newly authorized* read-only integration. P0 acceptance alone does not activate T2/T3 or waive confirmation for major spends.

No open question blocks this submission. These are **proposed decisions awaiting review**, not a prior conversation, an approval or a change in policy. Task baseline: `f1a92dff39f1e36690ebc78f5a7ce7237ec8a1cb`.

## Review note: a contradictory readback after handover (2026-12-04)

The hold in the mapping table is a **target contract**, not a cross-interval guarantee. At the submitted implementation [`b5a57bb`](https://github.com/morerketoko/ai-hub-collaboration/blob/b5a57bb5d850c7b17e28203f36bd690646373d7f/projects/arknights-p0-stabilization/lease.py#L161), `settle` first checks the original lease token. An identical or contradictory receipt sent via a *different* interval is rejected before comparing results. This correctly prevents the new owner from rewriting the old result. It also means this API cannot place a device hold on the basis of late independent evidence. The ten original tests include a same-interval conflict, not this ordering.

**Reproduce on Windows** from `projects/arknights-p0-stabilization` with `python -B -` and the following stdin. No game, account, network or real device is involved. Assertions characterize the submitted behavior; success here reproduces a limitation, not a safety pass.

```python
from pathlib import Path
from tempfile import TemporaryDirectory
from lease import Denied, acquire, provision

alias, snapshot = 'synthetic-late-readback', 'a' * 64
with TemporaryDirectory() as tmp:
    root = Path(tmp)
    provision(root, alias)
    with acquire(root, alias, 'receiver', 'A', clear=True) as first:
        first.reserve('op-A', snapshot, snapshot, admitted=True, clear=True)
        first.settle('op-A', 'first-observation')
    with acquire(root, alias, 'cli', 'B', clear=True) as second:
        for receipt in ('first-observation', 'contradictory-observation'):
            try:
                second.settle('op-A', receipt)
            except Denied as refusal:
                assert str(refusal) == 'wrong operation or interval'
            else:
                raise AssertionError('unexpected cross-interval write')
        assert second.db.execute('SELECT COUNT(*) FROM holds').fetchone() == (0,)
        assert second.db.execute('SELECT result FROM ops WHERE op=?', ('op-A',)).fetchone() == ('first-observation',)
        second.reserve('op-B', snapshot, snapshot, admitted=True, clear=True)
        second.settle('op-B', 'synthetic-closeout')
assert not root.exists()
print('old result unchanged; 0 holds; new reservation admitted; no actuator')
```

**Interpretation:** B reserved a *different* simulated operation; no duplicate dispatch, resource loss or actual game effect was demonstrated. A receipt string and an operation ID do not establish the sender's authority. Simply allowing B to update A's row or freeze the device would introduce a new trust problem.

**Decision requested before live integration:** keep owner settlement scoped to its interval. Designate a separately trusted local reconciliation source that can attest a readback for the original device, interval, operation and evidence reference. A verified contradiction should preserve both observations and atomically hold *future* admissions; evidence cannot undo an operation already admitted. Do not give this path execution, promotion or hold-clear authority. No trusted source, transport or policy change is introduced by this note.

| Future integration acceptance case | Required observable result (not claimed tested here) |
|---|---|
| Verified identical old receipt after release; repeated delivery | Idempotent, no grant, no duplicate settlement or hold. |
| Verified contradiction arrives between owners or while B owns the device | Original result preserved; durable evidence and device hold; a reservation ordered after the hold is denied, including after restart. |
| Unverified or wrong-target report | Cannot rewrite results or impose a durable hold by itself. An independently authorized broker may request fresh observation. |
| Conflict races a reservation already in flight | Demonstrate transaction order. Stop subsequent reservations and reconcile the outstanding operation; never claim retroactive cancellation. |
