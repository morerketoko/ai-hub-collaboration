# RECEIPT — ARK-OPS-MODEL-20261203-01

## 1. Outcome

- **Task result:** PASS
- **Review state:** SUBMITTED FOR INDEPENDENT UPSTREAM REVIEW
- **Task branch:** `task/ARK-OPS-MODEL-20261203-01`
- **Requested task commit:** `0603fa054b24f8557d9b31e0880c99f8b5d6f5e2`
- **Manual claim checkpoint:** `8e682268e62ad7b5c66e3f0bad56eb6b876775da`
- **Artifact commit:** `e7606c601a8ae1bef295129b600b290232956b02`
- **Receipt commit / final remote head:** intentionally recorded by the external final handoff after this file is committed; this receipt does not self-reference its own commit.

The audit task passes because all five required deliverables were produced, the exact local baseline was hashed, remote provenance blockers were recorded precisely, the current model was reconstructed from source, and no live Skill/game/account state was changed. Findings about the audited system include FAIL/PARTIAL results and do not change the audit-delivery result.

## 2. Environment and scope

| Item | Value |
|---|---|
| Date | `2026-12-03` |
| Executor | Codex |
| Upstream reviewer | ChatGPT |
| Collaboration repository | `morerketoko/ai-hub-collaboration` |
| Initial remote branch HEAD | `0603fa054b24f8557d9b31e0880c99f8b5d6f5e2` |
| Local Skill root | `<CODEX_HOME>/skills/arknights-daily` (read-only) |
| Automation root | `<ARK_AUTOMATION_ROOT>/skill/runtime` (read-only) |
| Schedule | active 02:00 heartbeat (read-only) |
| Game/MAA/account actions | `0` |

Only the five task deliverables were added. The live Skill, automation source, JSON jobs, schedule, emulator, MAA configuration and account were not modified.

## 3. Sources inspected

- Full `SKILL.md`, `account-growth.md`, three PowerShell helpers and four JSON copilot jobs.
- Public receiver entry, setup, goals, capability registry, session owner and operation dispatcher.
- Relevant functions from the large legacy runtime: source/goal gates, single-instance lock, stamina observation, battle/mainline/daily verification and SSS retry.
- Active automation definition.
- Minimal local log/receipt evidence; raw logs, screenshots, roster/inventory exports and private profile values were not published.
- Activity report `morerketoko/ai-hub-activity#9` as a report claim, independently checked against local source where possible.
- Remote code and branch trees described in `SOURCE-MAP.md`.

## 4. Commands and inspections

All game-adjacent commands were read-only or preview-only.

| Inspection | Result |
|---|---|
| `git ls-remote` for requested branch | PASS; exact requested SHA matched before work began. |
| Isolated worktree at requested branch | PASS. |
| Baseline `taskctl show/validate` | PARTIAL; exit `2`, because the prose `TASK.md` has no protocol frontmatter. |
| Claim checkpoint | PASS; empty commit changed no files, pushed and remotely read back. |
| Skill file inventory and SHA-256 | PASS; nine files. |
| Git ownership of live Skill/runtime | UNKNOWN; neither inspected root is a Git worktree. |
| GitHub code search and recent repository branch-tree search | PASS as an inspection; zero exact source-package hits. |
| Activity issue readback | PASS; report #9 exists, no comments or source attachment. |
| PowerShell AST parse | PASS; zero parse errors for all three scripts. |
| `plan.ps1` safe cases | PASS; returned `check-weekly`, `event` and `material:1-7` as expected from the fixed chain. |
| `daily-ops.ps1 batch` | PASS; sanity `100`, cost `18`, max series `6` produced series `5`, expected balance `10`. |
| `fight-once.ps1` without `-Execute` | PASS; preview only, one run/series, medicine `0`, stone `0`. |
| Four copilot JSON parses | PASS. |
| `ark.py list` | PASS; exit `0`, no game actions. Console text encoding was degraded but source data was also inspected directly. |
| `ark.py check --task sss` without probe | FAIL for audited runtime integrity as expected; exit `2`, `game_completion_claimed=false`, manifest drift on the legacy runtime file. |
| Markdown scope/privacy/diff checks | PASS; no absolute private paths detected, `git diff --check` clean. |
| Artifact commit push/readback | PASS; local and remote both `e7606c601a8ae1bef295129b600b290232956b02`. |

## 5. Key findings

1. The exact local Skill package is available and fully audited, but no verified remote source repository/branch/commit was found.
2. The manifest-guarded public runtime is currently blocked by a source hash/size mismatch.
3. A robust receiver owner/mutex exists, but the separate stage wrapper does not share that lease.
4. Strategic priorities are rich prose; the executable planner is a fixed category checklist without alternative scoring.
5. Operator growth and job compatibility are narrative, not typed/recalculable state.
6. Resource policy conflicts: the live Skill allows bounded inventory medicine use, while public receiver/wrapper paths prohibit it.
7. Battle verification is evidence-aware; daily task/reward closure remains partly log-derived.
8. Direct live Skill self-editing lacks evidence promotion, supersession and regression controls.

## 6. Deviations and blockers

### Task-state protocol

The shared `taskctl` could not parse the upstream prose task because it has no frontmatter. Modifying `TASK.md` would have violated AC-10. The fallback was an empty claim commit, pushed and remotely read back before deliverable writes. Submission is represented by the receipt/final branch handoff rather than a `taskctl` state mutation.

### Remote Skill provenance

The user statement that the Skill was uploaded could not be matched to source files in the repositories and branches checked. The verified remote artifact is activity issue #9 only. This is recorded as `UNKNOWN`, not guessed.

### Runtime provenance

The changed legacy runtime file is not Git-owned. The audit can prove manifest drift but cannot identify the authoring commit or exact diff from the expected blob.

### Settlement evidence

Selected local logs prove stage job loading and MAA/Copilot start. The inspected log slice does not independently prove the reported PV-S-1 settlements or 16-13 final result. Those remain narrative/report evidence and are labeled PARTIAL in `CURRENT-MODEL.md`.

## 7. Acceptance matrix

| Criterion | Result | Evidence |
|---|---|---|
| AC-01 exact repository/branch/commit or precise blocker | PASS | Local hashes and precise remote-provenance blocker in `SOURCE-MAP.md`. |
| AC-02 relevant Skill/script/job inventory | PASS | Nine Skill files plus referenced runtime dependencies inventoried. |
| AC-03 actual call graph and boundaries | PASS | `SOURCE-MAP.md` and `CURRENT-MODEL.md`. |
| AC-04 at least three concrete evidence-backed findings | PASS | Eleven prioritized findings in `GAP-ANALYSIS.md`. |
| AC-05 operator planning from current queue/state inputs | PASS | Queue reconstruction and proposed scoring/opportunity-cost model. |
| AC-06 tactical adaptation and failure recovery | PASS | JSON/static-job, receiver, retry and verification analysis. |
| AC-07 five-layer proposed model and state contracts | PASS | `PROPOSED-MODEL.md`. |
| AC-08 deterministic/LLM split and safe boundaries | PASS | `PROPOSED-MODEL.md` sections 4, 7 and 8. |
| AC-09 no live changes/actions | PASS | No Skill/runtime/schedule/game/MAA/account modifications; zero game actions. |
| AC-10 only five deliverables, remote readback and exact SHA | PASS | Four-file artifact commit plus this receipt; final remote receipt SHA supplied externally after push. |

## 8. Rollback

No live operational rollback is required. To remove only this task's published audit, upstream may revert the task-branch commits; do not modify or delete the live local Skill/runtime as part of that rollback.

## 9. Unresolved questions for upstream review

1. Where was the exact Skill source package believed to be uploaded, if outside the searched repositories?
2. Should the current modified runtime become a new reviewed manifest baseline, or should it be compared with/reverted to the manifest blob first?
3. Which unresolved preference should calibrate growth scoring first: scarce module material use, overnight wall-clock limit, or collection versus high-difficulty progress?
4. Should the 02:00 heartbeat remain the scheduler, or should it trigger a typed observe/plan run with a separate reviewed execution step?
