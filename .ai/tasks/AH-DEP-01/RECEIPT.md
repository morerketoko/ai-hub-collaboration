---
task_id: AH-DEP-01
title: taskctl remote-first dependency verification, inline-array parsing, and read-only remote overview
status: SUBMITTED
result: PASS
issuer: chatgpt
executor: dsh
mode: CHECKPOINT
base_sha: fc0378f6a4bc710e9341f08b84e9a370831096f5
artifact_sha: 493b8f33de977d42027ba0d77275bdcfe27080f1
branch: task/AH-DEP-01
sync_mode: CHECKPOINT
remote_head_sha: (post-push, observed via ls-remote; recorded in TASK.md by taskctl submit)
---

# AH-DEP-01 Receipt (executor: dsh)

## Result

PASS — all acceptance criteria verified via isolated fixtures, the original
regression suite, and a real-origin read-only demonstration.

## Changed (artifact commit 493b8f3)

| File | Change | Summary |
|---|---|---|
| `adapters/shared/taskctl.ps1` | modified (854 -> 977 lines, +149/-26) | (1) `Read-FrontMatter` refactored into `Read-FrontMatterCore`; inline YAML arrays `key: [A, B]` now parse into independent IDs; malformed inline arrays (unterminated bracket, empty element, element containing a comma) fail closed with `E_FM_BAD_LIST` (exit 2); new `Read-TaskText` parses git blob text without disk writes. (2) `start` dependency verification is now remote-first for `sync_mode: CHECKPOINT` tasks: `ls-remote` locates `task/<dep>`, one `fetch --no-tags --force` into a temporary ref `refs/taskctl-dep/<dep>` (origin/\* tracking refs untouched), remote TASK.md read via `cat-file` and validated for task_id / ACCEPTED status / artifact_sha existence / ancestry; every failure mode exits 3 fail-closed (E_DEP_REMOTE / E_DEP_TASKFILE / E_DEP_PARSE / E_DEP_ID / E_DEP_STATE / E_DEP_FIELD / E_DEP_ARTIFACT / E_DEP_ANCESTRY); stale or missing local dep copies never block. NONE (and any other sync_mode) keeps the original local-only block verbatim. (3) `remote` action gains `-Overview`: single fetch of all `task/*` heads into temporary `refs/taskctl-overview/*` refs, per-branch TASK.md parsed into a read-only ASCII JSON summary (read=OK / read=NO_TASK legacy / read=PARSE_ERROR), stdout only, never writes index.json, temporary refs deleted best-effort after the run. |
| `adapters/shared/tests/validate-remote-deps.ps1` | new (374 lines) | T1-T9 scenario matrix against a disposable bare remote + clones: T1/T1b NONE semantics unchanged; T2/T2b CHECKPOINT remote-first passes with stale or missing local dep; T3 remote missing -> 3; T4 non-terminal status -> 3; T5 task_id mismatch -> 3; T6 artifact not ancestor -> 3; T7 inline array parsed as independent IDs and normalized to block list on write-back; T8 malformed inline array -> exit 2; T9 Overview read/legacy flags with index.json byte-equality and clean worktree. Final run: 27/27 assertions, exit 0. |
| `.ai/evidence/ah-dep-01-validation.log` | new (55 lines) | Timestamped command/exit-code evidence, sections A-G (functional matrix, original regression, real-origin overview demo, stale-local demonstration, NONE semantics, fixture isolation, scope check). |
| `.ai/reports/AH-DEP-01.md` | new (87 lines) | Full execution report: scope, change table, test evidence, known limitations, acceptance matrix. |

## Acceptance matrix

| AC | Conclusion | Evidence |
|---|---|---|
| AC-1 remote-first dependency verification | PASS | T2/T2b positive cases + T3-T6 all fail-closed; real-origin corroboration |
| AC-2 NONE semantics unchanged | PASS | T1/T1b byte-for-byte original behavior; full p12a regression passes on patched taskctl |
| AC-3 read-only global overview | PASS | T9 + real-origin demo (45 task/* branches, readOK=38, noTask=3, parseErr=4); index.json hash identical before/after |
| AC-4 isolated fixtures | PASS | Dedicated bare remote + clones under a disposable sandbox; recreated per run |
| AC-5 gates & 3-SHA | PASS | precheck PASS (narrowest prefix), history-scan PASS, push URL == fetch URL (authorized origin), branch-only push, no main push, no force push |
| R1 inline arrays + head_sha alias | PASS | T7/T8; submit already assigns head_sha = artifact_sha (distinct from remote_head_sha), covered by tests |

## Original regression

`adapters/shared/tests/validate-p12a.ps1` executed unmodified on the patched
taskctl via UTF-8 BOM temporary copies (PS 5.1 host has no pwsh; BOM copies are
content-identical to the worktree originals): 31/31 (T1-T31), exit 0, including
checkpoint-sync integration scenarios T24-T31.

## Not done / out of scope

- No task data was migrated, moved, or deleted; `remote -Overview` is strictly read-only.
- `refs/taskctl-dep/*` audit refs are intentionally retained (idempotency + audit trail); `refs/taskctl-overview/*` are cleaned after each run.
- Overview output is stdout-only by design; no persisted global index is produced.

## Limitations

- Inline-array elements cannot contain commas (ambiguous with the separator); such values must use block lists. The parser fails closed rather than silently truncating.
- `Save-Task` has always normalized LIST_KEYS to block lists on write; inline arrays are rewritten to block form when a task is modified (IDs preserved, verified by T7). Pre-existing serialization behavior, not introduced by this change.

## Open questions for upstream

1. Should `remote -Overview` eventually persist a snapshot (e.g. optional `-Out <file>`), or remain stdout-only? Kept stdout-only per AC-3 "must not overwrite index".
2. The 4 `parseErr` branches in the real-origin demo hold non-conforming TASK.md files (legacy or malformed). No action taken within this task's scope.
