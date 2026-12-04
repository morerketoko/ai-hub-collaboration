# P0 delivery receipt — submitted for independent review, not accepted

| Field | Value |
|---|---|
| task / executor | `ARK-OPS-P0-20261203-01` / Codex, existing active Goal |
| repository / only write ref | `morerketoko/ai-hub-collaboration` / `task/ARK-OPS-P0-20261203-01` |
| branch origin / initial assignment | `0c803610e3194ab359fa7877750206950064fba0` / `0c9fb394d435cdfa48586253ae8eb00f17c20d22` |
| existing claim / start | `6741e68a5cbb4a0cc02ffcd353defd1d5af423cc` / `7822b318e884787780cce0d0285e5dcbf9d47047` |
| base_sha (revised task) | `f1a92dff39f1e36690ebc78f5a7ce7237ec8a1cb`; remote and clean task worktree fast-forward verified; `TASK.md` blob `0344df041986643b54212354dde6688950f82418` |
| prototype_sha | `3afe3d4da8fc9e1ab297c5f71a445cff00d5d12b` |
| initial artifact / initial submission | `bb87f1ed7625126999de96529f6ce377bc3b266f` / `b5a57bb5d850c7b17e28203f36bd690646373d7f` |
| artifact_sha (including the review note) | `4e410fc77b6280b4a1e552b8a71e24c568b51926` |
| remote_head (read back before filing this receipt update) | `4e410fc77b6280b4a1e552b8a71e24c568b51926` — not a prediction of the final submission SHA |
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
| 06–07 | Real Windows file share exclusion + durable intent/owner ledger. Ten synthetic tests, including two OS processes, .NET interoperability, hard exit 17, expiry, exception release, missing storage, manual/cancel and conflicting or missing readback. `ISOLATED-PROTOTYPE.md` maps tests to claims. |
| 08 | This task made **no changes** to live Skill/runtime/manifest, MAA configuration, account, emulator or schedule. Source-only hashes compared; four inputs compared byte-for-byte after the source experiment; three Skill scripts still match the preceding audit. No live profile/receipt ingested; no claim of observing external actors or proving the entire host unchanged. |
| 09–10 | Four program files and four reports were pushed in two initial scoped checkpoints. GitHub Contents API read back all eight at the initial artifact SHA: decoded bytes **and** Git blob IDs matched local Git objects. This receipt is the ninth file. The review addendum below updates only documentation. Final fixed SHA, diff and post-submission remote verification are reported externally to avoid a circular receipt. |
| 11–12 | Existing Goal used across investigation, implementation, testing and handoff. Selection visibility disclosed above. `UPSTREAM-DISCUSSION.md` separates observations, hypotheses and unknowns; specifies decisions, costs and unsupported guarantees. No claim that upstream has answered. |
| 13–14 | Latest remote Planner permission/product/state/MVP blobs verified and implementation examined; independent offline regression run **39/39**. No writes to Planner or other branches, no main merge, no deployments. |

## Reproduction and sync

Aliases (not local machine paths): `<TASK_TREE>` = dedicated P0 checkout; `<SKILL>` = deployed daily Skill; `<PACKAGE>/runtime` = read-only local runtime; `<PUBLISHER_ZIP>` = pinned release archive; `<COMPANION>` = separate MAA Agent source checkout; `<SCRATCH_PARENT>` = non-deployment temporary parent. No installation paths, private IDs, source copies, game data or raw logs are shipped.

| Command / check | Actual result |
|---|---|
| `git ls-remote --heads origin <task-ref>`; `git status --porcelain`; ancestry and fast-forward check | Initial clean local start checkpoint verified; revised assignment fast-forwarded without overwriting any work. |
| `python -B source_lab.py --archive <PUBLISHER_ZIP> --runtime <PACKAGE>/runtime --scratch <SCRATCH_PARENT>` | Harness exit **0**; expected receiver rejection inside harness **2**. 597 release entries verified. Temporary source copy removed; installed source input postcheck unchanged. |
| `python -B -m unittest -v test_lease` | Exit **0**, ten tests, zero failures/errors. Only synthetic processes/files; test workers and temporary directories closed. |
| `python -B entrypoints.py <PUBLISHER_ZIP> --list` | Exit **0**, 582 Python files, 222 guarded entry candidates. Flags are evidence for triage, not lock-coverage percentages. |
| `python -B -m unittest discover -s tests -q` in the pinned Planner project | Exit **0**, 39 tests; Planner checkout clean after test. |
| `git diff --cached --check`; explicit-path staging; credential/path pattern check | No whitespace errors or actual sensitive path matches. An overly broad drive-letter pattern matched the tail of HTTPS scheme; checked the match and used a path-boundary pattern. |
| Normal push + ref/Contents API readback | Prototype push succeeded. One subsequent `ls-remote` TLS handshake failed; independent GitHub ref and Contents API verified the **same** push. No push retry/force/branch rewrite. Report checkpoint then pushed and verified. |

[Fixed artifact tree](https://github.com/morerketoko/ai-hub-collaboration/tree/bb87f1ed7625126999de96529f6ce377bc3b266f/.ai/tasks/ARK-OPS-P0-20261203-01) · [prototype and tests](https://github.com/morerketoko/ai-hub-collaboration/tree/3afe3d4da8fc9e1ab297c5f71a445cff00d5d12b/projects/arknights-p0-stabilization) · [assignment-to-artifact diff](https://github.com/morerketoko/ai-hub-collaboration/compare/f1a92dff39f1e36690ebc78f5a7ce7237ec8a1cb...bb87f1ed7625126999de96529f6ce377bc3b266f).

**Disposition:** independent ChatGPT review requested. Next minimal task: review the reconstructed baseline and the private helper dependency locally, and agree a synthetic conformance contract for *all three* controllers before considering any separate integration authorization. No automatic deployment, policy change or approval of significant resource use.

**Supplemental evidence, 2026-12-04.** Executed the Python block in the [fixed review note](https://github.com/morerketoko/ai-hub-collaboration/blob/4e410fc77b6280b4a1e552b8a71e24c568b51926/.ai/tasks/ARK-OPS-P0-20261203-01/UPSTREAM-DISCUSSION.md#review-note-a-contradictory-readback-after-handover-2026-12-04) verbatim against the original submitted prototype (`python -B -`, exit 0). Two late messages were rejected on interval mismatch, the old result was unchanged, zero conflict holds were recorded, and a different synthetic reservation was admitted. This is a **reproduced limitation**, not an eleventh passing safeguard; the temporary ledger was removed. No implementation or permission change. The acceptance cases proposed for a future trusted reconciliation source have not been implemented, tested or approved. The two amended report blobs were read back at the addendum artifact SHA before updating this receipt. [Documentation-only artifact diff](https://github.com/morerketoko/ai-hub-collaboration/compare/b5a57bb5d850c7b17e28203f36bd690646373d7f...4e410fc77b6280b4a1e552b8a71e24c568b51926).
