---
task_id: AH-P14-01
status: SUBMITTED
result: PARTIAL
base_sha: 0c803610e3194ab359fa7877750206950064fba0
artifact_sha: ecf4c4dc480b7913801626327ed403cc2bbe0452
branch: task/AH-P14-01
---

# RECEIPT — AH-P14-01

## Result

- **status**: SUBMITTED
- **result**: PARTIAL
- Read-only inventory of Codex/Codex++/Doubao desktop/DSH C-drive footprint completed; staged F-drive migration plan drafted. No data was moved, copied, renamed or deleted this round (per TASK.md forbidden_scope).

## Changed (3 files)

- `.ai/tasks/AH-P14-01/INVENTORY-SUMMARY.md` — evidence-based inventory summary (anonymized)
- `.ai/reports/AH-P14-01.md` — migration plan: master table, A/B/C grouping, space triage, next-phase order, rollback drafts
- `.ai/evidence/AH-P14-01-validation.log` — timestamped command/exit-code log, before/after state comparison

## Evidence

- Acceptance matrix AC-1..AC-8 all PASS (AC-5 partially via vendor docs; gaps logged as UNKNOWN in report §risk).
- Product identity: Codex CLI (active Home pinned to F since AH-P13-E R3, `CODEX_HOME` env + live sqlite write), Codex++ 2.9.0 (F:\ install, small Roaming state on C), Doubao desktop 2.37.18 (E:\ install, ~6.8 GB user data on C — largest single item), DSH 0.2.2-rc.3 (F:\, Home junctioned from C profile).
- MSIX/Appx: OpenAI.Codex Store package (~1.7 GB) + PrimaryRuntime (~1.1 GB) + package data (~0.7 GB) live on C; only C is an Appx volume, so native Move-AppxPackage relocation is not possible today — flagged as decision point.
- Anomalies recorded: future-dated file mtimes in Doubao data dir; C-side legacy Codex home still touched by Codex++ plugin market (2 files today); duplicate plugin-market index on both F and C.
- All gates: precheck PASS round 1 & 2; history-scan PASS (round 1 pre-commit; round 2 pre-push to be re-run); push URL = authorized origin only; main not touched.

## Artifacts

- Inventory summary: `.ai/tasks/AH-P14-01/INVENTORY-SUMMARY.md`
- Migration plan: `.ai/reports/AH-P14-01.md`
- Validation log: `.ai/evidence/AH-P14-01-validation.log`

## Sync

- sync_mode: CHECKPOINT
- sync scope: branch `task/AH-P14-01` only; no main push; no force push
- remote_head_sha: (post-push, to be observed via ls-remote and recorded in TASK.md by taskctl submit)

## Workspace state

- All measured C-drive candidate directories unchanged except normal activity growth in active F-side homes (proof snapshots before/after recorded in validation log).
- No environment variables, registry values, junctions, ACLs, or file contents of any product were modified.

## Not done (out of scope this round)

- No actual migration, relocation, cleanup, or deletion of any data.
- No junction/symlink/registry/env changes of any kind.
- No verdict given on MSIX moving to non-C volumes beyond citing the Appx-volume constraint (needs host-system decision in a future round).

## Open questions

- 1) Confirm whether OpenAI.Codex Store package may be reinstalled under a non-C Appx volume via official Store settings (vendor docs pending).
- 2) Doubao desktop: vendor offers no official data-dir relocation option — needs product-team confirmation or OS-level approved approach before planning.
- 3) Legacy C-side Codex home retains rollback role (per AH-P13-E R3) yet Codex++ still writes plugin-market caches there — needs separate approval to resolve before any cleanup.
