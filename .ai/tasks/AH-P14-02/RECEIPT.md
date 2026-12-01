---
task_id: AH-P14-02
status: SUBMITTED
result: PASS
base_sha: 319ca1c204d9a0e2fcac6b6de8b6e13077fad02b
artifact_sha: 73afbcb1faf7f024622d4261586e6008d5814b52
branch: task/AH-P14-02
---

# RECEIPT — AH-P14-02

## Result

- **status**: SUBMITTED
- **result**: PASS
- Read-only reinventory of the AH-P14-01 baseline plus feasibility evidence pack: no data moved, deleted, renamed, no junction/symlink created, no app started/stopped, no registry/env/ACL writes, no file content read (per TASK.md forbidden scope).

## Changed (4 files)

- `.ai/tasks/AH-P14-02/INVENTORY-DELTA.md` — anonymized delta vs AH-P14-01 baseline (volumes, Doubao User Data per-area resampling, Codex MSIX identity, activity evidence, PROVEN/INFERRED/UNKNOWN)
- `.ai/reports/AH-P14-02.md` — feasibility report: official Move-AppxPackage/Add-AppxVolume semantics, option ranking (theory vs net release), UNKNOWN/risks, minimal user decision points
- `.ai/evidence/AH-P14-02-validation.log` — timestamped read-only command/exit-code chain, before/after metadata comparison
- `.ai/tasks/AH-P14-02/RECEIPT.md` — this receipt

## Evidence

- Acceptance matrix AC-1..AC-8 all PASS; conclusions passed as UNKNOWN where rules require (raw AC-2 store outcome, MSIX byte re-measure).
- Key proven facts: only the system volume is a registered Appx volume (the F volume is not); F = NTFS on a fixed internal SATA SSD — satisfiable preconditions for a legal non-system Appx volume; Doubao data lives at the default Chromium path invoked by Doubao itself (one process carries `--user-data-dir`, 21 carry none) and no official relocation capability was found → AC-2 recorded UNKNOWN per task rules.
- Growth evidence: rolling log area +415.7 MiB in ~30h window (2,664.9 MiB total), update package replaced (+5.8 MiB), both cache areas written during the scan window; 22 Doubao processes persist since 2026-11-28.
- Constraint respected: package directories under `%ProgramFiles%` denied non-admin byte probing; task STOP conditions forbid elevation → bytes kept from baseline, marked UNKNOWN.
- Zero-change proof: reparse points 0 (depth ≤ 3); metadata before/after identical except confirmed active writes; C free-space drift 9.71 → 10.39 GB attributed to normal activity.
- All gates: precheck PASS; history-scan PASS with explicit -AllowPath before push; push restricted to branch `task/AH-P14-02`; fetch URL == push URL == unique authorized origin; main untouched.

## Artifacts

- Delta inventory: `.ai/tasks/AH-P14-02/INVENTORY-DELTA.md`
- Feasibility report: `.ai/reports/AH-P14-02.md`
- Validation log: `.ai/evidence/AH-P14-02-validation.log`
- Local raw collector output (not committed): `F:\AI-Hub\reports\AH-P14-02-local-collect-A.txt`

## Sync

- sync_mode: CHECKPOINT
- sync scope: branch `task/AH-P14-02` only; no main push; no force push
- remote_head_sha: (post-push observed value recorded into TASK.md by taskctl submit)

## Not done (out of scope this round)

- No migration, cleanup, junction, symlink, registry, environment, ACL or content change of any kind.
- No verdict changing AH-P14-01 baselines; deltas only.
- No admin/elevated verification of package volumes (forbidden by task STOP conditions).

## Limitations

- MSIX byte-level re-measure unavailable without elevation (baseline values reused, marked UNKNOWN).
- Official vendor doc for Doubao data-dir relocation not found; conclusion is UNKNOWN-by-rule, not "impossible".
- Clock-offset anomaly (-06:00 vs +08:00 on the same instant across probes) recorded; root cause not investigated (outside read-only scope); mtime relative-freshness conclusions unaffected.

## Open questions

1) Whether to approve the cleanup-only option (Doubao log/update/cache areas, est. net ≥3.5 GiB, requires full Doubao stop window).
2) Whether to additionally approve an admin-created non-system Appx volume plus Move-AppxPackage for Codex MSIX (~3.46 GiB, accepts non-system-volume encryption/PackageOffline semantics).
3) Doubao data-dir redirection remains UNSUPPORTED-by-evidence; revisit only if vendor ships an official option.
