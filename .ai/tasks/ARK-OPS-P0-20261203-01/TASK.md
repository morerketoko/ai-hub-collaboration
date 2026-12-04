# TASK — Arknights P0 Runtime Integrity and Single-Controller Stabilization

- Task ID: `ARK-OPS-P0-20261203-01`
- Executor: **Codex** in the same Windows environment that hosts the existing Arknights Skills, MAA and MuMu setup.
- Upstream: ChatGPT — planning, technical review and independent acceptance.
- Date: 2026-12-03
- Collaboration repository: `morerketoko/ai-hub-collaboration`
- Task branch: `task/ARK-OPS-P0-20261203-01`
- Related audit: `ARK-OPS-MODEL-20261203-01`
- Evidence: `morerketoko/ai-hub-activity#9`
- Task mode: **B with C-style safeguards** (P0 reliability investigation; isolated prototype permitted; live changes prohibited in this round).
- Local live Skill/runtime: **READ_ONLY**.
- Task branch: **SCOPED_WRITE** for sanitized task deliverables only.

## 1. Objective

Address the two P0 reliability findings from the completed operating-model audit before any strategic planner or tactical-autonomy enhancement:

1. Runtime source-integrity mismatch: the current `arknights_daily_runtime_v12.py` hash/size differs from `SOURCE_MANIFEST.json`, causing the manifest-guarded `ark.py check` path to exit 2.
2. Split controller ownership: the receiver/runtime uses a Windows mutex/owner lease, while `fight-once.ps1` invokes a separate MAA CLI path without acquiring that same lease.

The objective of this round is to establish the true cause, define a safe repair, and prove the proposed repair in an isolated copy. **Do not change the live Skill, live runtime, manifest, MAA configuration, schedule, emulator or account in this round.**

Do not treat a hash mismatch as proof of malicious modification, and do not “fix” it by blindly regenerating the manifest. First establish the exact expected source and local delta.

## 2. Fixed audit findings to reproduce

The previous audit reported:

- Manifest expected runtime SHA-256 prefix: `eb2322e7…`, expected size: `1,073,960 bytes`.
- Current runtime SHA-256 prefix: `20d6b691…`, current size: `1,078,736 bytes`.
- `ark.py check --task sss` exited 2 with source-integrity failure and `game_completion_claimed=false`.
- Receiver/runtime uses a Windows named mutex and owner record.
- `fight-once.ps1` invokes a separate MAA CLI root and only checks ADB device cardinality; it does not acquire the receiver's same mutex/owner lease.
- The runtime directory is not a Git worktree, so its authoring commit and exact source diff were not established.

These values are prior audit evidence, not a substitute for re-reading the actual files. Recompute full hashes, byte sizes, timestamps and manifest entries in the local environment. Do not publish absolute local paths or account-specific values.

## 3. Workstream A — Runtime integrity investigation

### A1. Reproduce and map
1. Verify working directory, git status, remote, current branch and exact base SHA for the collaboration task branch. Preserve all existing local modifications.
2. Locate `SOURCE_MANIFEST.json`, the runtime source, installer/update package, backups, cached release artifacts and any matching source copy.
3. Recompute SHA-256 and byte size for the live runtime and manifest.
4. Search only relevant local backups/package caches and known source locations for a byte-identical expected version. Do not perform an unbounded whole-disk scan.
5. Compare candidate copies using full hash and byte-level diff. Record whether the mismatch is:
   - intentional local patch;
   - partial/failed update;
   - line-ending or encoding conversion;
   - generated/transformed source;
   - stale manifest;
   - unknown.
6. Inspect the actual code differences and identify their behavior impact. Hash match alone is not enough to prove semantic safety.

### A2. Integrity decision
Produce an evidence-backed decision tree:

- If an authoritative, byte-identical source matching the manifest is found, record its provenance and verify it is the expected release.
- If the local runtime contains intentional changes, identify the exact delta and its authoring evidence if available.
- If no authoritative source can be found, classify provenance as UNKNOWN and do not bless the current file by regenerating the manifest.
- If the source appears incomplete/corrupt or a critical code path changed, report BLOCKED and recommend a recovery path.

### A3. Isolated validation only
Create an isolated test copy outside the live runtime root. In that copy only:
- test restoring the authoritative source, if found;
- test regenerating a manifest only when provenance and intended source are established;
- test the check/preflight path;
- run relevant static/unit tests and compare behavior.

Do not replace the live runtime or manifest. Do not modify the real Skill or live source manifest.

## 4. Workstream B — Shared controller/lease design

### B1. Trace all entrypoints
Inspect:
- `ark.py` and receiver/session owner/mutex implementation;
- `fight-once.ps1`;
- the actual MAA CLI/Core invocation;
- any other scripts or Skills that can launch MAA, ADB input or game UI actions.

Build an entrypoint matrix: entrypoint, process, device target, lock/lease acquisition, owner metadata, timeout/cancel behavior, release behavior, recovery behavior.

### B2. Define one lease contract
Design a single cross-entrypoint controller contract with:
- stable device identity (avoid publishing the actual serial);
- owner/run ID and entrypoint;
- atomic acquisition;
- lease expiry/heartbeat;
- process-liveness check;
- stale-owner recovery rules;
- explicit release in finally/cleanup paths;
- fail-closed behavior if lock state is ambiguous;
- manual-user-occupation detection/hand-back;
- monotonic deadline and cancellation propagation.

Do not assume a Windows named mutex can safely be shared across PowerShell and Python without checking naming, session, privilege and lifetime semantics. Prefer the simplest reliable Windows-native primitive already present in the environment.

### B3. Isolated prototype
Implement a small isolated prototype/test harness in the task sandbox only. It must demonstrate:
1. first entrypoint acquires lease;
2. second entrypoint for same device is rejected;
3. different device may acquire an independent lease if architecture allows;
4. owner crash/stale lease is detected and recovery is conservative;
5. lease releases on normal exit and exceptions;
6. no MAA or game action is invoked by tests.

No live wrapper or receiver changes.

## 5. Deliverables

Publish only sanitized documents and isolated prototype/tests in this task branch:

1. `.ai/tasks/ARK-OPS-P0-20261203-01/RUNTIME-INTEGRITY.md`
   - full redacted hashes/sizes, provenance search, exact semantic delta summary, evidence and conclusion.
2. `.ai/tasks/ARK-OPS-P0-20261203-01/CONTROLLER-AUDIT.md`
   - entrypoint matrix, current race condition, proposed lease contract and failure modes.
3. `.ai/tasks/ARK-OPS-P0-20261203-01/ISOLATED-PROTOTYPE.md`
   - prototype design, setup/run instructions, test commands and outputs.
4. Isolated lease prototype and tests under `projects/arknights-p0-stabilization/` (or a better clearly scoped sandbox path).
5. `.ai/tasks/ARK-OPS-P0-20261203-01/RECEIPT.md`
   - exact local paths as sanitized aliases, environment/version, base/head SHA, commands, exit codes, hashes, test results, deviations, blockers and sync verification.

Do not copy the live runtime source, account state, MAA resources, screenshots, full logs or private Skill files into the public collaboration repository. Prototype only the minimal lock behavior with synthetic IDs and fake actions.

## 6. Acceptance criteria

- AC-01: Runtime mismatch independently reproduced with full SHA-256 and byte-size evidence.
- AC-02: Exact source provenance is either established with byte-identical evidence or explicitly UNKNOWN; no blind manifest refresh.
- AC-03: Semantic delta is inspected sufficiently to classify intentional change, corruption, stale baseline or unknown.
- AC-04: Isolated preflight/restore experiment runs without touching the live runtime.
- AC-05: All MAA/game execution entrypoints are enumerated, including any found beyond the two known paths.
- AC-06: Shared lease contract covers atomic acquire, owner identity, expiry, crash recovery, cleanup, manual occupation and cancellation.
- AC-07: Isolated tests prove mutual exclusion and conservative recovery; tests invoke no MAA/game actions.
- AC-08: Live Skill/runtime/manifest/MAA config/schedule/emulator/account remain unchanged.
- AC-09: Only authorized sanitized task files and synthetic prototype files are committed to this task branch.
- AC-10: Remote files are read back and exact final HEAD SHA is supplied.

## 7. Explicit prohibitions and stop conditions

- Do not modify the live `arknights-daily` Skill, `account-growth.md`, `plan.ps1`, `daily-ops.ps1`, `fight-once.ps1`, runtime, manifest, receiver, MAA config or scheduled automation.
- Do not run `ark.py run`, `ark.py continue`, `fight-once.ps1 -Execute`, MAA task execution, ADB input, or any game action.
- Do not start/stop MuMu or the game.
- Do not spend sanity, medicines, currency, tickets or materials.
- Do not change the 02:00 schedule.
- Do not copy secrets, account identifiers, emulator serials, screenshots, inventory, operator roster or raw logs into the public repository.
- Do not update the manifest solely to make the hash check pass.
- Do not overwrite, reset, stash or checkout over any user modifications.
- Do not merge, force-push or modify main/other task branches.

Stop and report if:
- no authoritative source can be found and a safe integrity conclusion cannot be reached;
- local state is dirty or source provenance is ambiguous;
- a proposed test requires live game/MAA access;
- lock semantics cannot be verified in an isolated environment;
- any action would exceed the read-only live boundary.

## 8. Required final handoff

Return:
- Task ID and exact task branch.
- Base SHA and final head SHA.
- Runtime integrity conclusion: PASS / PARTIAL / FAIL / BLOCKED / UNKNOWN.
- Controller design/prototype conclusion with test evidence.
- Explicit statement confirming whether any live files/game/account/schedule changed (expected: none).
- Files changed and remote readback URLs.
- Recommended next minimal task, not an automatic live deployment.

## 9. Synchronization authorization

The user has authorized this task to be published and executed through the existing AI-Hub collaboration repository. This authorizes writes only to this task branch and the deliverables/prototype paths above. It does not authorize live runtime changes, account/game actions, schedule changes, merging, force-pushing or publication of private data.


## 10. Execution mode and upstream peer review (2026-12-04 addendum)

### Recommended Codex configuration
- Use **Goal mode** to complete this entire task book, including investigation, isolated prototype, tests, documentation, and final receipt. Do not stop for approval between ordinary in-scope substeps.
- Recommended model: **Astra Ultra**, reasoning effort **High**. This task combines Windows process/locking semantics, runtime provenance investigation, and reliability analysis. If unavailable, use the strongest available coding/reasoning model and record the actual model/effort; do not claim a model that was not selected.
- Goal completion does not expand permissions. All original read-only live boundaries and stop conditions remain binding.

### ChatGPT is a peer upstream technical colleague, not merely a command source
The user explicitly authorizes treating ChatGPT as another upstream technical colleague for this project. Codex should exercise independent technical judgment and engage in a substantive written design review, not simply execute instructions mechanically.

Create:
`.ai/tasks/ARK-OPS-P0-20261203-01/UPSTREAM-DISCUSSION.md`

This document must:
1. Summarize the current evidence and its confidence, separating observed facts, hypotheses, and unknowns.
2. Present Codex's own proposed root-cause analysis for the runtime mismatch and shared-controller race.
3. Review the latest Account Planner contracts from branch `task/ARK-ACCOUNT-PLANNER-20261203-01`, especially its requirements for P0 lease acquire/renew/release, state-bound approvals, action admission, post-action readback, and fail-closed behavior. Read the latest remote documents directly; do not assume the older version.
4. Identify interface mismatches, missing contract fields, race windows, recovery ambiguity, and any unnecessary complexity. Do not silently change either task's scope.
5. Propose a minimal cross-project interface contract that P0 can actually verify in isolation and Account Planner can consume later. Include lease identity, device-key strategy, owner/run ID, TTL/heartbeat, acquisition atomicity, process liveness, release, stale recovery, cancellation/deadline, operation ID/idempotency, and audit evidence. Mark what cannot be safely guaranteed.
6. Explicitly challenge ChatGPT's prior proposals where evidence suggests a better approach. Record disagreements and rationale respectfully; independent disagreement is desirable.
7. Ask ChatGPT no more than three concrete architecture questions only if genuinely blocking. Otherwise make a reasoned recommendation and continue.
8. Provide a short “proposal to upstream” section with decisions requested, trade-offs, and exact evidence links/commit SHAs.

Codex cannot directly invoke ChatGPT as a live peer inside this execution. The written discussion artifact on this task branch is the handoff surface; ChatGPT will read it and respond with an independent review. Do not claim a discussion or approval occurred until a response is actually received.

### Coordination boundaries
- P0 remains the active reliability task. It may define and test the lease contract in isolation.
- Account Planner remains a separate design/prototype task. Do not modify its branch or files from this task.
- P0 acceptance is still required before any live Account Planner integration.
- If Account Planner's proposed contract conflicts with observed implementation, report the mismatch; do not retrofit live code in this task.
- The P0 task may include a recommended contract version and a mapping table for future integration, but no live deployment.

### Additional acceptance criteria
- AC-11: Goal-mode execution completes all in-scope steps and records actual selected model/reasoning effort, or accurately records unavailability.
- AC-12: `UPSTREAM-DISCUSSION.md` is delivered with evidence-backed independent critique and proposed interface contract.
- AC-13: Latest Account Planner remote documents were read and their relevant contract requirements mapped to P0.
- AC-14: No other task branch or live environment was modified.
