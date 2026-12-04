# P0 delivery receipt — full offline workflow accepted; no live release

| Field | Value |
|---|---|
| task / executor | `ARK-OPS-P0-20261203-01` / Codex, existing active Goal |
| repository / only write ref | `morerketoko/ai-hub-collaboration` / `task/ARK-OPS-P0-20261203-01` |
| branch origin / initial assignment | `0c803610e3194ab359fa7877750206950064fba0` / `0c9fb394d435cdfa48586253ae8eb00f17c20d22` |
| existing claim / start | `6741e68a5cbb4a0cc02ffcd353defd1d5af423cc` / `7822b318e884787780cce0d0285e5dcbf9d47047` |
| base_sha (revised task) | `f1a92dff39f1e36690ebc78f5a7ce7237ec8a1cb`; remote and clean task worktree fast-forward verified; `TASK.md` blob `0344df041986643b54212354dde6688950f82418` |
| prototype_sha | `ec5281c2e6e64a4f846c44b621a852b9ff42bef0` (byte transport, durable simulated world and single-command full run) |
| initial artifact / initial submission | `bb87f1ed7625126999de96529f6ce377bc3b266f` / `b5a57bb5d850c7b17e28203f36bd690646373d7f` |
| artifact_sha | `9e94a55edd4f0ebb8363aa400d62227a1d3e3b73` (tested code and updated controller, reproduction and decision reports) |
| remote_head (verified before filing receipt) | `9e94a55edd4f0ebb8363aa400d62227a1d3e3b73`; GitHub ref and all three updated report blob IDs matched. Final receipt and HEAD IDs are reported externally. |
| Planner revision (read-only) | `90f3a15d8fb9e638570ab21b135486a83185acc9` |
| environment | Windows NT 10.0.26200.0; CPython 3.12.0; PowerShell 7.6.9; Git 2.47.1.windows.2 |
| model / reasoning effort | Running Codex coding session. Selected backend model ID and effort were not exposed in available execution metadata. No model-switch control was used; **Astra Ultra / High not verified or claimed**. |
| conclusions | **PASS** for the end-to-end offline workflow. **PARTIAL** for provenance of installed runtime edits; live promotion **declined**. No independent review required by the user; no external signoff claimed. |

## Evidence by acceptance criterion

| AC | Evidence / limits |
|---|---|
| 01 | Recomputed installed runtime: 1078736 bytes, `20d6b691ffc351f3085b5e813b800b2d2ad51c256b3b3804aa1eab040beb7dd1`. Expected 1073960, `eb2322e707480d4041393460a3c6645ff1b2e7e33c4544afb601baf99cc1cdba`. Full manifest/ZIP hashes and times in `RUNTIME-INTEGRITY.md`. |
| 02–03 | Published asset corroborated by publisher metadata, but not the installed baseline. Exact local expected bytes reconstructed, not misrepresented as a discovered backup. Twelve residual code-change regions examined. No author or release authority for them established. No manifest regeneration. |
| 04 | Actual receiver check with synthetic binding in three isolated source states: **0 / 2 / 0** (published / observed / reconstructed). Actual non-probing preflight: **0**, zero game actions. Positive control, failure reason and no-completion flag checked. |
| 05 | `CONTROLLER-AUDIT.md` and reproducible `entrypoints.py --list`: all 582 Python sources in the release; installed source differences; Skill wrappers, maintenance path, CLI, GUI/ADB/manual boundary, independently locked companion worker and exit-battle. Static scope, not proof all external software cooperates. |
| 06–07 | Windows kernel ownership, cancellation, stale recovery, authenticated readback, cross-controller admission and complete byte-to-effect workflow: **17 + 7 + 17** tests. Pinned Planner separately **39/39** in the same full command. |
| 08 | This task made **no changes** to live Skill/runtime/manifest, MAA configuration, account, emulator or schedule. Source-only hashes compared; four inputs compared byte-for-byte after the source experiment; three Skill scripts still match the preceding audit. No live profile/receipt ingested; no claim of observing external actors or proving the entire host unchanged. |
| 09–10 | Five task documents and ten isolated program/test files versus the assignment. This follow-up changes seven paths. Remote artifact HEAD and three report blob IDs verified; final fixed HEAD and exact delivered bytes are checked externally after filing. |
| 11–12 | Goal-mode investigation and upstream decision documented. No external response or third-party signoff asserted. The user waived independent review, not the read-only boundary or resource policy. |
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

[Current fixed reports](https://github.com/morerketoko/ai-hub-collaboration/tree/9e94a55edd4f0ebb8363aa400d62227a1d3e3b73/.ai/tasks/ARK-OPS-P0-20261203-01) · [fixed runnable lab](https://github.com/morerketoko/ai-hub-collaboration/tree/ec5281c2e6e64a4f846c44b621a852b9ff42bef0/projects/arknights-p0-stabilization) · [current artifact diff](https://github.com/morerketoko/ai-hub-collaboration/compare/0b53c9acc5107597e097e1d19d45a718ff55930c...9e94a55edd4f0ebb8363aa400d62227a1d3e3b73).

**Disposition:** Upstream accepts the complete authorized offline flow, including Planner admission, dispatch, fresh-state and byte checks, synthetic consumption, reconciliation, signed readback, release and a new recommendation without permission to execute it. No automatic rollout, real account or independent-review step remains in this task.

**Before the fix.** Ran the [historical reproducer](https://github.com/morerketoko/ai-hub-collaboration/blob/4e410fc77b6280b4a1e552b8a71e24c568b51926/.ai/tasks/ARK-OPS-P0-20261203-01/UPSTREAM-DISCUSSION.md#review-note-a-contradictory-readback-after-handover-2026-12-04) against an isolated export of the previous submission (`ec24b541797c78c134ee1d289c0b7ea21260937a`): two rejected late messages, original unchanged, zero holds, next reservation admitted. This was a reproduced defect, not a passing safety test. Scratch removed.

**After the fix.** Only the pre-enrolled, device-bound synthetic observer can submit a cross-interval contradiction. One durable transaction records evidence and a hold; neither a later corroboration nor a new owner clears it. If a reservation committed first it may settle; the hold prevents subsequent reservations. The tested authenticator proves the fixture issuer, not the truth of an observation. No actual credential, telemetry or transport was used.

**Historical remediation inventory.** Before this follow-up the authenticated-readback remediation updated four program/test files, four reports and the receipt, relative to `ec24b541797c78c134ee1d289c0b7ea21260937a`. Its dated claims above refer to that revision. The new evidence follows.

## Historical three-adapter evidence (before end-to-end transport)

| Check run from the isolated lab | Result |
|---|---|
| `python -B conformance_lab.py --runtime <PACKAGE>/runtime --skill <SKILL> --companion <COMPANION>` | **7/7, exit 0** after fixing fixture-only stderr decoding. The real selected statements and their mocked boundaries, plus intentionally excluded live paths, are specified in `ISOLATED-PROTOTYPE.md`. |
| `python -B payload_review.py --runtime <PACKAGE>/runtime` | **Exit 0**. Changed in-memory payload was not selected at retry counts 0 and 2; retry 3 was the positive control. All six reference serialization/rejection fixtures matched. Three helper assertions disappear at optimization level 2. No private job was read. |
| `python -B -m unittest -q test_lease test_readback` | **17/17, exit 0** in this follow-up. The Planner 39/39 result is historical, not a new integration test. |
| `python -B source_lab.py --archive <PUBLISHER_ZIP> --runtime <PACKAGE>/runtime --scratch <SCRATCH_PARENT>` | **Exit 0**; receiver 0/2/0, non-probing preflight 0, 597 entries, input postcheck unchanged, scratch removed. |

Changed since `9bd87b7e4cdbe0a9e7ef3f67efe6f8cb73a3412c`: `lease.py`, `conformance_lab.py`, `payload_review.py`, `RUNTIME-INTEGRITY.md`, `CONTROLLER-AUDIT.md`, `ISOLATED-PROTOTYPE.md`, `UPSTREAM-DISCUSSION.md` and this receipt. Four immutable source pins for controller probes plus the runtime and helper pins guard against drift. No program, script, approval, game data or schedule in the installed environment was modified. No distribution of source inputs; no temporary fixture needed by the user.

## Final single-command evidence

`python -B flow_lab.py --full <PUBLISHER_ZIP> --runtime <PACKAGE>/runtime --skill <SKILL> --companion <COMPANION> --scratch <SCRATCH_PARENT>` returned **0**, **80/80** tests: Planner 39, lease/readback 17, source-bound controllers 7, end-to-end 17. Scanned 582 published Python sources; source checks 0/2/0, non-probing preflight 0; 597 entries verified and temporary source tree removed. The first fixture export attempt was rejected by Git because paths were relative to the lab rather than the repository; using the verified repository root fixed it without changing Planner or any runtime input.

In the six-run synthetic receiver example the observed balance changes were −126 sanity and +180 event currency. The one-run CLI and companion cases each observed −21 and +30. All three returned a signed corroboration, released the lease and recommended a story action with **BLOCKED** admission. The command prints sanitized fixed-digest receipt summaries, not raw account data. A later process reloaded the funded simulated world instead of replaying the old plan. Missing or unsigned readback, changed bytes, stale state, unexplained loss and conflicting evidence did not authorize another action.

Files changed relative to `0b53c9acc5107597e097e1d19d45a718ff55930c`: `flow_lab.py`, `flow_transport.py`, `lease.py`, `CONTROLLER-AUDIT.md`, `ISOLATED-PROTOTYPE.md`, `UPSTREAM-DISCUSSION.md`, and this receipt. The OS process and SQLite transactions are real; the world, effect, issuer and observer are fixtures. No current production interoperability, trusted-device observation, game outcome or resource consent is inferred. No changes to live Skill, Runtime, Manifest, MAA, scheduler, game account, main or other branches.
