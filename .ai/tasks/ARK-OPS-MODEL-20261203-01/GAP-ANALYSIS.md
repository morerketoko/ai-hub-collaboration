# GAP ANALYSIS — Existing Arknights Operating Model

## 1. Prioritized findings

### G-01 — Runtime source integrity is currently broken

- **Result:** FAIL
- **Priority:** P0
- **Evidence:** `SOURCE_MANIFEST.json` expects `arknights_daily_runtime_v12.py` SHA-256 `eb2322e7…` and 1,073,960 bytes; the current file is SHA-256 `20d6b691…` and 1,078,736 bytes. `ark.py check --task sss` exits `2`, reports that the runtime source changed and explicitly claims no game completion.
- **Impact:** The manifest-guarded public receiver cannot perform even a configuration check, so the Skill's preferred `daily-ops.ps1 probe` path is blocked before game actions.
- **Reproducibility:** Deterministic with current files; hash and check were repeated in one read-only session.
- **Confidence:** High.
- **Root cause class:** Unversioned local modification or incomplete baseline refresh; exact change provenance is unavailable because the runtime root is not a Git worktree.

### G-02 — There is no verified remote source provenance for the Skill

- **Result:** FAIL
- **Priority:** P0
- **Evidence:** The live Skill directory is not Git-owned. GitHub code search and all branches of eight recent repositories contained no exact source package. Activity issue #9 is a narrative report with no source attachment or commit reference.
- **Impact:** Upstream cannot independently reproduce the audited baseline, compare future changes, or establish whether the running Skill matches an uploaded version.
- **Reproducibility:** Repeat the repository/branch-tree search documented in `SOURCE-MAP.md`.
- **Confidence:** High for searched sources; medium that no other unenumerated remote exists.

### G-03 — Controller exclusivity is split across two execution stacks

- **Result:** FAIL
- **Priority:** P0
- **Evidence:** The receiver/runtime has a named mutex and owner pointer (`arknights_daily_runtime_v12.py:960-1008`, `ark.py:166-180`). `fight-once.ps1:3-15` calls a separate MAA CLI root and only checks ADB device cardinality; it does not acquire the same mutex or owner lease.
- **Impact:** Two individually valid entrypoints can race on the same emulator if prose coordination fails, producing stale clicks, duplicate runs or unverifiable settlement.
- **Reproducibility:** Static call-graph inspection.
- **Confidence:** High.

### G-04 — Strategic planning is prose plus a fixed checklist, not comparison of feasible alternatives

- **Result:** FAIL
- **Priority:** P1
- **Evidence:** `plan.ps1:7` is a fixed `if/elseif` order. It has no fields for deadline, shop value, medicine expiry, first-clear value, operator unlock, wall-clock cost, failure risk or opportunity cost. Those factors exist only in `SKILL.md` prose.
- **Impact:** Adaptation depends on the LLM remembering and reconciling many narrative exceptions; the script cannot explain why one feasible action beats another or re-rank after partial failure.
- **Reproducibility:** Run the same state categories with different economic conditions; output cannot change because those conditions are not inputs.
- **Confidence:** High.

### G-05 — Operator development has an ordered queue but no stateful scoring or resource budget

- **Result:** FAIL
- **Priority:** P1
- **Evidence:** `account-growth.md:3-10` lists five operators and narrative stop points. Lines 12-21 add tie-breakers, but there is no numeric/ordinal score, material vector, expected completion time, opportunity-cost comparison or roster snapshot schema.
- **Impact:** Long-horizon development cannot be recalculated consistently when events, materials, training occupancy or newly observed operators change. Historical prose can override current evidence implicitly.
- **Reproducibility:** Static inspection; no executable scoring path exists.
- **Confidence:** High.

### G-06 — Resource policy differs between the live Skill and public receiver

- **Result:** FAIL
- **Priority:** P1
- **Evidence:** `SKILL.md:49,88,107` authorizes inventory medicine/food under bounded rules. `receiver_setup_v1.py:47-48` rejects any non-zero medicine setting, and runtime assembly patches confirmed potion consumption to false. `fight-once.ps1` also fixes medicine to zero.
- **Impact:** The strategic policy can select a valid expiring-resource action that the deterministic execution layer cannot represent, forcing manual/UI intervention or an untracked alternate path.
- **Reproducibility:** Static inspection of policy and profile validation.
- **Confidence:** High.

### G-07 — Job compatibility and failure knowledge are not machine-readable

- **Result:** FAIL
- **Priority:** P1
- **Evidence:** Copilot JSON encodes requirements and actions, while successful adaptations, missing-operator cases, module exceptions, leak points and promotion status live in Markdown. The PowerShell wrappers do not validate the four jobs. Jobs lack evidence confidence, account snapshot hash, game-data version, settlement result and supersession metadata.
- **Impact:** A JSON file can parse and load while being known-bad, stale or incompatible. The LLM must reconstruct eligibility from prose each time.
- **Reproducibility:** All four JSON files parse; source records still label some variants failed/unverified.
- **Confidence:** High.

### G-08 — Verification is strong for battles but uneven for daily/reward closure

- **Result:** PARTIAL
- **Priority:** P1
- **Evidence:** Battle verification distinguishes callbacks from settlement. Conversely, `verify_daily_completion:20643-20672` explicitly avoids opening the task page and depends on MAA log markers for task claims. The inspected activity log proves launches, not PV-S-1/16-13 settlement.
- **Impact:** “daily returned” and “reward actually received” can diverge, especially after UI changes or partial MAA success.
- **Reproducibility:** Static inspection plus selected log evidence.
- **Confidence:** High.

### G-09 — A blocking operation can outlive the session's planning deadline

- **Result:** PARTIAL
- **Priority:** P1
- **Evidence:** `verify_battle` deliberately has no fixed timeout and can remain in a `while True` loop while battle/UI conditions appear active (`7503-7535`). The receiver owner checks its deadline between module operations, but cannot preempt a blocking module call.
- **Impact:** Slow or stalled stages can consume the entire scheduled window and delay cleanup or re-planning, matching the user's observed “too slow” behavior.
- **Reproducibility:** Static control-flow inspection; no live hang was induced in this audit.
- **Confidence:** Medium-high.

### G-10 — Learning writes directly into the live policy without promotion controls

- **Result:** FAIL
- **Priority:** P1
- **Evidence:** `SKILL.md:24` instructs direct live updates after reusable experience. The files mix stable boundaries, account state, old failures and new hypotheses. There is no proposal file, schema validation, evidence threshold, contradiction/supersession index or regression suite.
- **Impact:** One-off workarounds can become global rules, stale facts can remain active, and a new edit can silently remove a known-good behavior.
- **Reproducibility:** Static inspection of the two Markdown stores and absence of a promotion pipeline.
- **Confidence:** High.

### G-11 — The active 02:00 automation is a free-form heartbeat, not a typed run plan

- **Result:** PARTIAL
- **Priority:** P2
- **Evidence:** The schedule is `ACTIVE`, `kind="heartbeat"`, RRULE `FREQ=DAILY;BYHOUR=2;BYMINUTE=0;BYSECOND=0`, with a long prose prompt. No schedule-local state snapshot, plan ID, controller lease or acceptance record is defined.
- **Impact:** Each run must reinterpret the whole prompt and live Skill. Safety depends on downstream gates; schedule-level idempotency and completion are not independently observable.
- **Reproducibility:** Read-only schedule inspection.
- **Confidence:** High for configuration, unknown for historical scheduler execution because run history was not required/read.

## 2. Demonstrated strengths to preserve

| Finding | Result | Evidence |
|---|---|---|
| Premium-resource and unsupported-action boundaries fail closed in several entrypoints | PASS | Profile validation, goal compiler and `fight-once.ps1` zero-resource flags. |
| Receiver session reuses a compatible owner rather than silently starting another | PASS | `ark.py:166-180`; `receiver_session_v1.py` owner/command queue. |
| Screen/settlement evidence is explicitly distinguished from launch/configuration | PASS | Skill rules, stamina double-sampling and battle-state verification. |
| SSS retries and mainline attempts have bounded helpers/contracts | PASS | `_sss_retry_allowed`, compile-plan caps and receiver profile `max_attempts`. |
| JSON jobs are syntactically valid and preserve exact tactical actions | PASS | All four parse successfully; action counts were inspected. |

## 3. Required correction order

1. Re-establish a versioned, hash-consistent baseline without modifying the live runtime during this audit.
2. Unify controller ownership across every execution entrypoint.
3. Introduce a typed observation/candidate/plan/evidence model before changing prioritization.
4. Convert growth planning and job compatibility into structured, recalculable records.
5. Make reward closure and bounded cancellation first-class verification states.
6. Stage learned rules and promote them only after evidence and regression review.
