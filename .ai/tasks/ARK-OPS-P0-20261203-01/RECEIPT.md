# P0 delivery receipt — submitted for independent review, not accepted

| Field | Value |
|---|---|
| task / executor | `ARK-OPS-P0-20261203-01` / Codex, existing active Goal |
| repository / only write ref | `morerketoko/ai-hub-collaboration` / `task/ARK-OPS-P0-20261203-01` |
| branch origin / initial assignment | `0c803610e3194ab359fa7877750206950064fba0` / `0c9fb394d435cdfa48586253ae8eb00f17c20d22` |
| existing claim / start | `6741e68a5cbb4a0cc02ffcd353defd1d5af423cc` / `7822b318e884787780cce0d0285e5dcbf9d47047` |
| base_sha (revised task) | `f1a92dff39f1e36690ebc78f5a7ce7237ec8a1cb`; remote and clean task worktree fast-forward verified; `TASK.md` blob `0344df041986643b54212354dde6688950f82418` |
| prototype_sha | `d6cca99ca13d6925b9fde814226fd8d461c1c8bb` (initial lease prototype: `3afe3d4da8fc9e1ab297c5f71a445cff00d5d12b`) |
| initial artifact / initial submission | `bb87f1ed7625126999de96529f6ce377bc3b266f` / `b5a57bb5d850c7b17e28203f36bd690646373d7f` |
| artifact_sha | `dd5459d28133fda91d8f8fdcf74cb6e10978d1cd` (includes the fixed prototype and four updated reports) |
| remote_head (read back before filing this receipt) | `dd5459d28133fda91d8f8fdcf74cb6e10978d1cd`; GitHub ref and four report blob IDs matched; final submission SHA is reported externally. |
| Planner revision (read-only) | `90f3a15d8fb9e638570ab21b135486a83185acc9` |
| environment | Windows NT 10.0.26200.0; CPython 3.12.0; PowerShell 7.6.9; Git 2.47.1.windows.2 |
| model / reasoning effort | Running Codex coding session. Selected backend model ID and effort were not exposed in available execution metadata. No model-switch control was used; **Astra Ultra / High not verified or claimed**. |
| conclusions | Runtime integrity **PARTIAL**: failing installed source, exact expected bytes reconstructed, editorial provenance UNKNOWN. Shared-controller lab **PASS** on the tested Windows host. Project not approved for live use. |

## Evidence by acceptance criterion

| AC | Evidence / limits |
|---|---|
| 01 | Recomputed installed runtime: 1078736 bytes, `20d6b691ffc351f3085b5e813b800b2d2ad51c256b3b3804aa1eab040beb7dd1`. Expected 1073960, `eb2322e707480d4041393460a3c6645ff1b2e7e33c4544afb601baf99cc1cdba`. Full manifest/ZIP hashes and times in `RUNTIME-INTEGRITY.md`. |
| 02–03 | Published asset corroborated by publisher metadata, but not the installed baseline. Exact local expected bytes reconstructed, not misrepresented as a discovered backup. Twelve residual code-change regions examined. No author or release authority for them established. No manifest regeneration. |
| 04 | Actual receiver check with synthetic binding in three isolated source states: **0 / 2 / 0** (published / observed / reconstructed). Actual non-probing preflight: **0**, zero game actions. Positive control, failure reason and no-completion flag checked. |
| 05 | `CONTROLLER-AUDIT.md` and reproducible `entrypoints.py --list`: all 582 Python sources in the release; installed source differences; Skill wrappers, maintenance path, CLI, GUI/ADB/manual boundary, independently locked companion worker and exit-battle. Static scope, not proof all external software cooperates. |
| 06–07 | **17/17 PASS** in the isolated Windows suite: ten ownership, crash, recovery and release cases; seven authenticated cross-interval readback cases including both admission/hold orderings and restart persistence. Original settlements remain intact. No actuator. |
| 08 | This task made **no changes** to live Skill/runtime/manifest, MAA configuration, account, emulator or schedule. Source-only hashes compared; four inputs compared byte-for-byte after the source experiment; three Skill scripts still match the preceding audit. No live profile/receipt ingested; no claim of observing external actors or proving the entire host unchanged. |
| 09–10 | From the revised assignment: five task documents including this receipt and six synthetic prototype/test or source-audit programs. The remediation changes nine of those eleven files. Four updated report blob IDs verified at the artifact SHA. Full final bytes, blob IDs and branch tip are checked after submission, not self-attested here. |
| 11–12 | Existing Goal used across investigation, implementation, testing and handoff. Selection visibility disclosed above. `UPSTREAM-DISCUSSION.md` separates observations, hypotheses and unknowns; specifies decisions, costs and unsupported guarantees. No claim that upstream has answered. |
| 13–14 | Latest remote Planner permission/product/state/MVP blobs verified and implementation examined; independent offline regression run **39/39**. No writes to Planner or other branches, no main merge, no deployments. |

## Reproduction and sync

Aliases (not local machine paths): `<TASK_TREE>` = dedicated P0 checkout; `<SKILL>` = deployed daily Skill; `<PACKAGE>/runtime` = read-only local runtime; `<PUBLISHER_ZIP>` = pinned release archive; `<COMPANION>` = separate MAA Agent source checkout; `<SCRATCH_PARENT>` = non-deployment temporary parent. No installation paths, private IDs, source copies, game data or raw logs are shipped.

| Command / check | Actual result |
|---|---|
| `git ls-remote --heads origin <task-ref>`; `git status --porcelain`; ancestry and fast-forward check | Initial clean local start checkpoint verified; revised assignment fast-forwarded without overwriting any work. |
| `python -B source_lab.py --archive <PUBLISHER_ZIP> --runtime <PACKAGE>/runtime --scratch <SCRATCH_PARENT>` | Harness exit **0**; expected receiver rejection inside harness **2**. 597 release entries verified. Temporary source copy removed; installed source input postcheck unchanged. |
| `python -B -m unittest -v test_readback test_lease` | Exit **0**, 17/17; repeated in a separate clean export of the fixed Git objects. A fresh final worktree run with `-q` also passed 17/17. Synthetic fixture processes and temporary directories closed. |
| `python -B entrypoints.py <PUBLISHER_ZIP> --list` | Exit **0**, 582 Python files, 222 guarded entry candidates. Flags are evidence for triage, not lock-coverage percentages. |
| `python -B -m unittest discover -s tests -q` in the pinned Planner project | Exit **0**, 39 tests; Planner checkout clean after test. |
| `git diff --cached --check`; explicit-path staging; credential/path pattern check | No whitespace errors or actual sensitive path matches. An overly broad drive-letter pattern matched the tail of HTTPS scheme; checked the match and used a path-boundary pattern. |
| Normal push + ref/Contents API readback | Prototype push succeeded. One subsequent `ls-remote` TLS handshake failed; independent GitHub ref and Contents API verified the **same** push. No push retry/force/branch rewrite. Report checkpoint then pushed and verified. |

[Fixed reports](https://github.com/morerketoko/ai-hub-collaboration/tree/dd5459d28133fda91d8f8fdcf74cb6e10978d1cd/.ai/tasks/ARK-OPS-P0-20261203-01) · [fixed prototype and tests](https://github.com/morerketoko/ai-hub-collaboration/tree/d6cca99ca13d6925b9fde814226fd8d461c1c8bb/projects/arknights-p0-stabilization) · [assignment-to-artifact diff](https://github.com/morerketoko/ai-hub-collaboration/compare/f1a92dff39f1e36690ebc78f5a7ce7237ec8a1cb...dd5459d28133fda91d8f8fdcf74cb6e10978d1cd).

**Disposition:** Codex resolved the architecture question for the isolated contract; submitted for independent ChatGPT review, not independently accepted. No change in permission tier, authorization for a significant spend or approval for live integration. Next minimal task: review the source/helper delta and run a synthetic conformance test with all three controller adapters before seeking separate deployment authorization.

**Before the fix.** Ran the [historical reproducer](https://github.com/morerketoko/ai-hub-collaboration/blob/4e410fc77b6280b4a1e552b8a71e24c568b51926/.ai/tasks/ARK-OPS-P0-20261203-01/UPSTREAM-DISCUSSION.md#review-note-a-contradictory-readback-after-handover-2026-12-04) against an isolated export of the previous submission (`ec24b541797c78c134ee1d289c0b7ea21260937a`): two rejected late messages, original unchanged, zero holds, next reservation admitted. This was a reproduced defect, not a passing safety test. Scratch removed.

**After the fix.** Only the pre-enrolled, device-bound synthetic observer can submit a cross-interval contradiction. One durable transaction records evidence and a hold; neither a later corroboration nor a new owner clears it. If a reservation committed first it may settle; the hold prevents subsequent reservations. The tested authenticator proves the fixture issuer, not the truth of an observation. No actual credential, telemetry or transport was used.

**Remediation file inventory.** Compared with `ec24b541797c78c134ee1d289c0b7ea21260937a`: `lease.py`, `readback.py`, `test_lease.py`, `test_readback.py`; `CONTROLLER-AUDIT.md`, `ISOLATED-PROTOTYPE.md`, `RUNTIME-INTEGRITY.md`, `UPSTREAM-DISCUSSION.md` and this receipt. The original `entrypoints.py` and `source_lab.py` remain unchanged. The repeated source experiment returned 0/2/0 and non-probing preflight 0; provenance is still PARTIAL. Planner remained read-only at the revision above.
