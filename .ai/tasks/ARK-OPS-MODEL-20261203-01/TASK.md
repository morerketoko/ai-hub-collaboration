# TASK — Audit and Redesign the Existing Arknights Codex Operating Model

- Task ID: `ARK-OPS-MODEL-20261203-01`
- Executor: **Codex** (the same local environment that has already operated Arknights and authored/uploaded the Skills)
- Upstream: ChatGPT — architecture, decision review, independent acceptance
- Date: 2026-12-03
- Repository: `morerketoko/ai-hub-collaboration`
- Branch: `task/ARK-OPS-MODEL-20261203-01`
- Related evidence: `morerketoko/ai-hub-activity#9`
  https://github.com/morerketoko/ai-hub-activity/issues/9
- Related build task: `ARK-AGENT-20261203-01` (separate future-facing agent foundation; do not conflate it with this audit)

## 1. Objective

The user has already used Codex + local Skills to operate Arknights for a period of time and has accumulated practical operating experience. The user considers current performance insufficient in:
1. flexible adaptation when actual game state differs from assumptions or a prepared plan;
2. autonomous long-term operator development and resource planning.

Do **not** start from a blank slate and do **not** replace the existing Skills with a generic design. First inspect the actual deployed Skills, scripts, data, logs and operational flow that produced activity report #9. Then diagnose the current operating model and design a concrete improvement architecture that preserves verified experience.

The immediate task is **source collection + read-only audit + redesign proposal**. It is not authorization to rewrite or deploy the live Skills.

## 2. Known facts from activity #9 (treat as report evidence, verify locally)

Activity report #9 describes this division:
- `arknights-daily/SKILL.md`: strategy entry, permissions/resource boundaries/decision rules.
- `account-growth.md`: six-star development queue, success criteria and failure cases.
- `plan.ps1`, `daily-ops.ps1`, `fight-once.ps1`: planning, daily operations and single-stage entry points.
- JSON copilot jobs encode squad, deployment and skill timings.
- MuMu hosts the game; MAA executes daily tasks and copilot jobs; Codex researches, inspects current screen, selects goals, adapts jobs, and verifies game outcomes.
- Daily workflow checks instance ownership/in-flight tasks/manual occupation; base management; recruitment; annihilation; event deadlines; uncompleted main story; first-clear rewards; operator development; monthly/periodic rewards; inventory and spending boundaries.
- Success verification distinguishes config saved, queue started, practice passed, formal settlement, and reward received.
- PV-S-1 ordinary and challenge clears were reported with first-clear rewards.
- 16-13: practice-mode success did not guarantee formal success; MAA module recognition was contradicted by the actual game screen; local job validation was adjusted without spending materials; practical first clear remained unverified.
- Report explicitly warns that one-stage success cannot prove all-mode unattended stability and recommends a single controller per emulator, separate practice/formal/reward evidence, and checking squad/stage mechanics before reusing jobs.

These are **reported facts**, not independently verified source-code facts. Reproduce evidence from local files and logs where possible.

## 3. First priority: identify and retrieve the exact Skills package

The user says the Skills have already been uploaded. Do not ask the user to manually copy files.

1. Inspect the current Codex workspace, recent task history, Git remotes, branch names, commits and upload receipts to identify the exact repository/branch/commit where the Arknights Skills were uploaded.
2. Search the local machine for the exact Skill entry and named files:
   - `arknights-daily/SKILL.md`
   - `account-growth.md`
   - `plan.ps1`
   - `daily-ops.ps1`
   - `fight-once.ps1`
   - referenced JSON copilot jobs
   - all referenced sub-Skills, scripts, references, templates and configuration schemas.
3. Record canonical paths, file hashes, versions, commit SHAs and remote URLs. Do not infer file paths or invent a repository.
4. If the Skill upload exists remotely, record the exact repository, branch, commit SHA and file URLs. If the upload cannot be located, report the actual local path and concrete blocker; do not claim the remote package was inspected.
5. Read all relevant source files and dependency references, not only SKILL.md. Trace the actual call graph from Skill instruction → planner → script → MAA/job → game verification → memory update.
6. Identify which information is authoritative, which is generated/transient, and which is private/local-only.

## 4. Required audit questions

### A. Decision architecture
- What is the actual hierarchy of goals, constraints, priorities and tie-breakers?
- Which decisions are made by the LLM, fixed rules, PowerShell scripts, MAA, or JSON jobs?
- Does the planner compare alternative actions or mostly follow a fixed ordered checklist?
- What state is refreshed before each decision, and what state can become stale?
- How does it handle conflicting objectives, deadlines, limited resources and unexpected events?
- Can it abandon/reorder a plan when new evidence arrives? Under what conditions?

### B. Tactical adaptation
- How does it choose between an existing copilot job, modifying a local copy, and designing a new strategy?
- What compatibility checks exist for squad, operator level, skill rank, module, stage variant, difficulty, map mechanics and deployment order?
- What happens when a run diverges from the job's expected state?
- Does it distinguish recognition error, stale data, job mismatch, tactical failure, execution failure and game UI interference?
- What is the retry policy? Does it avoid repeating the same failed action sequence and wasting sanity?
- Are practice and formal runs handled as separate evidence states?
- Does it have a safe stop/hand-back path when confidence is low or emulator control is contested?

### C. Autonomous operator development
- How are six-star operators enumerated and the queue ranked?
- What are the current objective functions and weights, whether explicit or implicit?
- Are role gaps, account roster synergies, upcoming stages/events, operator overlap, module value, skill mastery and marginal improvement represented?
- Are material/EXP/LMD/skill books/module materials/green certs/limited event currency and sanity costs calculated?
- Does it model crafting, workshop byproducts, boxes, shop exchanges and time-limited rewards without double counting?
- Does it compare "raise operator A now" against "raise B", "save resources", or "farm event currency"?
- How are queued/in-progress/completed/verified states distinguished?
- What prevents a stale or hallucinated roster/inventory snapshot from changing the plan?

### D. Learning and memory
- What exactly is written back after a run?
- How are evidence, confidence, source, game version, stage variant, squad and preconditions recorded?
- How does it decide whether an experience becomes a reusable Skill rule?
- Can it distinguish a generalizable rule from a one-off workaround?
- Are contradictory or superseded memories handled?
- Does it have regression cases so a new Skill change does not erase known-good behavior?

### E. Safety and reliability
- Confirm hard boundaries for Originium, Orundum, paid purchases, gacha, permits/tickets and other irreversible or user-valued resources.
- Check whether any script can spend resources or make irreversible account changes without a fresh approval gate.
- Check single-controller enforcement for MuMu/MAA/Codex and recovery after interrupted runs.
- Identify whether secrets, cookies, tokens, account snapshots or private profile data could be uploaded.
- Inspect the exact semantics of scheduled execution, if present, but do not create, edit, enable or disable schedules in this task.

## 5. Required deliverables

Create these sanitized documents on this task branch:

1. `.ai/tasks/ARK-OPS-MODEL-20261203-01/SOURCE-MAP.md`
   - actual Skill repository/path/branch/commit;
   - file inventory and hashes;
   - call graph and dependencies;
   - local-only/private paths listed by category only (do not publish sensitive values);
   - exact sources successfully read vs unavailable.

2. `.ai/tasks/ARK-OPS-MODEL-20261203-01/CURRENT-MODEL.md`
   - reconstruct the real current action model from code;
   - separate LLM decisions, deterministic rules, scripts, MAA actions and verification;
   - actual state inputs/outputs and decision points;
   - distinguish source-code facts from activity #9 report claims.

3. `.ai/tasks/ARK-OPS-MODEL-20261203-01/GAP-ANALYSIS.md`
   - prioritized weaknesses in flexibility, growth planning, resource optimization, error recovery and learning;
   - each finding includes file/function/line or log evidence, impact, reproducibility and confidence;
   - avoid speculative criticism where the code does not support a conclusion.

4. `.ai/tasks/ARK-OPS-MODEL-20261203-01/PROPOSED-MODEL.md`
   - recommend a practical layered model:
     - strategic account planning (long-horizon goals and resource allocation);
     - tactical task/stage planning (goal selection and alternatives);
     - execution control (MAA/jobs/scripts);
     - observation and verification (actual screen, settlement, rewards, inventory);
     - learning/memory (evidence-backed reusable rules and regression cases).
   - define state schema, objective/constraint model, priority recalculation triggers, replanning conditions, retry/stop policy and confidence thresholds;
   - include operator development scoring and opportunity-cost comparison, but derive weights from the existing system/user preferences where possible; mark unresolved preferences rather than inventing them;
   - explain what should remain deterministic vs what should be delegated to the LLM;
   - propose the smallest useful MVP changes, not a wholesale rewrite.

5. `.ai/tasks/ARK-OPS-MODEL-20261203-01/RECEIPT.md`
   - environment, paths, exact versions/commits, commands run, tests/inspection performed, findings, deviations, unresolved questions, sync state.

## 6. Permission and privacy boundaries

- Local Skill files, scripts, logs and configuration: **READ_ONLY** for this task. Do not modify, rename, move, delete, reformat, upgrade or reinstall them.
- The AI-Hub task branch: **SCOPED_WRITE** for the five sanitized deliverables listed above only.
- Do not upload full local logs, account snapshots, operator roster exports, inventory, credentials, cookies, tokens, emulator identifiers, personal paths, private memory or unrelated files.
- Use minimal redacted evidence excerpts and hashes. If a finding requires private data, describe the evidence type and keep the raw evidence local.
- Do not launch the game, run daily tasks, spend sanity, change operator training, consume items, use permits, spend premium currency, alter shop purchases, or execute MAA jobs.
- Do not change any scheduled tasks or automatic operation settings.
- Do not merge to main, force-push, modify other task branches or change repository visibility.
- If inspection would require modifying the live Skill or operating the game, stop and report the missing evidence instead.

## 7. Execution plan

1. Verify repository/workspace, git status, remotes, active branch, base SHA and preserve all user changes.
2. Locate the exact Skill upload commit and package; map all referenced local/remote files.
3. Read source and trace the real decision/execution/verification flow.
4. Reconstruct current model and evidence-backed gap analysis.
5. Design the smallest viable upgraded operating model, preserving known-good constraints and workflows.
6. Write the five deliverables, inspect staged diff for private data, commit and push only to this task branch.
7. Re-read the remote files and verify remote head SHA.

## 8. Acceptance criteria

- AC-01: Exact Skills repository, branch and commit identified, or a precise blocker recorded.
- AC-02: All relevant Skill/script/job files referenced by the entry Skill are inventoried; missing references explicitly listed.
- AC-03: Actual call graph and responsibility boundaries are reconstructed from source, not guessed from report #9.
- AC-04: At least three concrete weaknesses or explicit "no demonstrated gap" findings are supported by source evidence.
- AC-05: Operator development planning is analyzed using actual current scoring/queue rules and state inputs.
- AC-06: Tactical adaptation and failure recovery are analyzed using actual job compatibility and retry behavior.
- AC-07: Proposed model defines strategic/tactical/execution/verification/learning loops and their state contracts.
- AC-08: Proposal distinguishes deterministic constraints from LLM judgment and defines safe stop/approval boundaries.
- AC-09: No live Skill, game state, MAA job, account data, or schedule was modified.
- AC-10: Only the five authorized sanitized documents are changed on this task branch; remote readback and exact head SHA are provided.

## 9. Required reporting style

Use the AI Workflow v1.1 evidence vocabulary: PASS / PARTIAL / FAIL / BLOCKED / UNKNOWN. Separate facts, inference, hypotheses and unknowns. Cite exact file paths, functions, line numbers, hashes, commit SHAs and command output where available. Never report a planned action as executed or a configured queue as completed development.

## 10. Synchronization authorization

The user explicitly asked for these requirements to be written to GitHub and for Codex to execute them. This authorizes creating this task branch and publishing the task instructions and the five sanitized audit/design deliverables on this branch only. It does not authorize publishing private local data or modifying the live Skills/game/account.
