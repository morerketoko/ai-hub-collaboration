# REVIEW — ARK-OPS-P0-20261203-01

- Reviewer: ChatGPT (upstream architecture reviewer)
- Review date: 2026-12-04 (Asia/Shanghai)
- Review basis: fixed task revision `f1a92dff39f1e36690ebc78f5a7ce7237ec8a1cb`; remotely read `RUNTIME-INTEGRITY.md`, `CONTROLLER-AUDIT.md`, `ISOLATED-PROTOTYPE.md`, `UPSTREAM-DISCUSSION.md`, and `RECEIPT.md`.
- Scope: independent review of the submitted offline investigation/prototype only. No access to the user's Windows host, live Skill/runtime, MAA process, emulator, account, scheduled task or device.

## 1. Verdict

**PARTIAL — accept the offline engineering investigation and isolated prototype as a completed research deliverable; do not accept or authorize live deployment.**

The work is materially stronger than the initial task. It reproduced the source-integrity mismatch, reconstructed exact expected bytes in scratch without rewriting the manifest, identified more than the two initially known writer paths, tested Windows cross-process exclusion, persisted unresolved operations, and exercised a synthetic Planner-to-consumer workflow with payload digest binding and post-action reconciliation.

The prototype's green result is meaningful within its stated test boundary. It is not proof that all live game-control paths cooperate with the broker, that the local production identity mapping is correct, or that a real game action is exactly-once.

## 2. Acceptance matrix

| Area | Verdict | Reason |
|---|---|---|
| Runtime mismatch reproduction | PASS | Full SHA-256/size evidence is recorded; observed runtime differs from manifest. |
| Source provenance and semantic classification | PARTIAL | Exact expected bytes reconstructed from pinned publisher archive + local manifest delta selection, but local functional edits have no authoring/approval provenance. |
| Scratch preflight | PASS | Published/observed/reconstructed states reproduce 0/2/0; reconstructed non-probing preflight exits 0 without game action. |
| Writer/entrypoint inventory | PASS within static scope | 582 published Python sources plus local wrappers, companion worker, update/maintenance and GUI/manual paths examined. Not a universal host census. |
| Lease primitive and recovery | PASS for isolated cooperative participants | Windows file-handle sharing, process incarnation, TTL/deadline, stale-owner quarantine and SQLite ordering tested. |
| Source-bound controller conformance | PASS within mocked adapter boundary | 7 tests and 9 ordered exclusion pairs; wrappers/worker selected statements run with fake effects, not actual deployed controllers. |
| End-to-end Planner-to-broker lab | PASS for synthetic fixture | Actual pinned Planner admission, byte transport, digest check, simulated effect, readback, reconciliation and next recommendation tested. |
| Live runtime/controller deployment | BLOCKED / NOT AUTHORIZED | No production identity mapping, real MAA transport, live occupancy sensor, ACL review, or source-owner approval. |
| Independent technical discussion | PASS | Codex provided substantive critique and revised its own earlier design. Its self-disposition is not this review. |

## 3. Important findings and independent assessment

### 3.1 Runtime integrity

The report correctly distinguishes three baselines:
- publisher v1.2.5 distribution;
- installed manifest's expected local baseline;
- currently installed runtime with additional functional changes.

The 4776-byte size delta is not merely line-ending noise. The semantic changes include sign-in overlay re-observation, annihilation queue verification, SSS job/formation selection, settlement text matching, job-dependent formation transformation, retry capping and derived job output. The helper and two other manifest entries also matter to provenance.

Reconstructing the exact manifest-expected bytes in RAM/scratch and obtaining a passing isolated preflight is a good diagnostic. It does **not** establish that the local changes are unsafe or malicious; neither does it establish that they were approved. The correct disposition is preserve, do not bless, and do not overwrite the live file or manifest.

**Decision:** accept the integrity diagnosis as PARTIAL. A source-owner review of the local functional delta and non-manifest helper remains necessary before any promotion. This is a deployment prerequisite, not a reason to discard useful local work.

### 3.2 Single-controller architecture

Codex correctly challenged the original mutex proposal. The observed `CreateMutexW(NULL,FALSE,...)` call does not by itself establish ownership, is not per-device, and does not cover separate processes/entrypoints. The additional companion worker and manual/GUI paths make a two-wrapper-only patch inadequate.

The revised contract is materially better:
- one broker and trusted local root;
- non-inheritable Windows handle with share mode zero;
- per-device durable ledger;
- owner PID plus process creation time and unique interval;
- monotonic TTL and absolute deadline;
- one outstanding mutation per device;
- durable pending intent before dispatch;
- fail-closed recovery;
- readback and conflict quarantine separate from OS handle release.

The later cross-interval reconciliation change addresses a real gap: a new lease owner must not rewrite the old settlement, but independently authenticated late evidence must be able to preserve a contradiction and hold future admission. The fixed lab uses an enrolled synthetic issuer and transactional ordering, which is the right direction.

However, the current lab's trust model is not production-ready. HMAC with a shared key proves possession of the fixture key, not truth of the observation; key protection, enrollment, rotation, ACLs and independent sensor acquisition are not established. The file guard protects only cooperative participants using the same canonical root/device key. It cannot prevent a bypass caller, another user with sufficient permissions, manual GUI activity, or a child process already accepted by an external actuator.

**Decision:** accept the isolated lease/readback contract as a prototype, not as a production controller.

### 3.3 End-to-end experiment

The full offline command is a valuable improvement because it connects real Planner code to the synthetic broker path instead of merely calling a lock function repeatedly. The reported 80 tests (39 Planner, 17 lease/readback, 7 adapter boundary, 17 end-to-end) and negative cases provide useful regression evidence.

The experiment still uses:
- synthetic account/world state and resource balances;
- fake receiver/CLI/companion effects;
- a synthetic issuer/observer;
- a pipe and consuming stub, not a real MAA or ADB dispatch path;
- no actual game result or trusted live inventory readback.

Therefore it proves internal contract coherence for the tested fixture, not production interoperability or game completion.

**Decision:** accept the lab's bounded claim. Do not generalize the result to real MAA execution.

## 4. Correction to the executor's review wording

The `UPSTREAM-DISCUSSION.md` and receipt say that the user “waived the separate reviewer” and that the executor made the final upstream disposition. The user's actual instruction was to treat Codex as another upstream technical colleague and discuss the design. That authorizes independent technical judgment and disagreement; it does **not** transfer the user's final decision to Codex or waive ChatGPT's independent review.

This review now supplies that independent upstream assessment. Codex's internal “accepted” wording should be understood as its engineering recommendation for the isolated evidence, not the final user/product authorization.

## 5. Required boundary before any live integration

Do not deploy the reconstructed runtime, local overlay, lease broker, or Planner adapter under this task. A future integration task must separately provide:

1. **Source provenance decision:** source-owner review of the exact local functional changes and helper, with a pinned approved source revision. Do not silently replace local improvements with publisher release bytes or regenerate a manifest.
2. **Canonical device identity:** documented mapping from emulator instance, MAA/ADB aliases and shared GUI/configuration resources to one device key; ambiguous aliases must fail closed.
3. **Broker trust boundary:** ACL-protected broker root, provisioned issuer credentials, enrollment/rotation and recovery procedure. Do not use an unprotected shared secret or writable ledger as an authorization boundary.
4. **Real writer coverage:** prove every enabled MAA/ADB/GUI/companion/maintenance writer routes through the broker or is disabled. Static inventory alone is insufficient.
5. **Actual operation lifecycle:** define what happens when an external command is accepted but the caller crashes, how the queue is observed, how cancellation is acknowledged, and what evidence settles the operation. Never claim exactly-once side effects from a local operation ID.
6. **Readback source:** independently acquired fresh game/account observation bound to device, operation, before/after state and payload digest. Synthetic HMAC tests do not qualify as live observation.
7. **Permission integration:** Planner's approval must be authentic, one-action, state-bound, amount-bound and consumed atomically with broker admission. A tier or `lease_active=true` boolean is not authority.
8. **Staged rollout:** read-only observation first, then supervised single operation with no scarce/premium spend, then separately reviewed bounded routine class. No automatic T3 promotion.

## 6. Next recommendation

P0's authorized offline scope is complete enough to stop further expansion. Do not continue adding more simulated trust layers without a concrete production integration requirement.

Next, open a **separate, narrowly scoped read-only integration design task** only after the source owner has reviewed the local runtime delta. That task should map the accepted broker contract to the actual local execution topology and determine whether a single broker can truly cover all writers. It must not modify live code or enable game actions.

Account Planner remains an accepted offline prototype; its 39-test evidence is useful. It must remain recommendation-only until the above integration gates are independently satisfied.

## 7. Final status

- Offline P0 research/prototype: **PASS**
- Runtime provenance: **PARTIAL / unresolved authorship**
- Production controller coverage: **UNKNOWN**
- Live deployment: **NOT APPROVED**
- Account Planner live integration: **BLOCKED pending separate integration review**
- Changes to live Skill/runtime/MAA/account/schedule: **none reported by executor; not independently observable by reviewer**

No merge, live modification or permission promotion is authorized by this review.
