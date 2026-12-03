# TASK — Account Planner Objective, Resource Economics and Autonomy Policy

- Task ID: `ARK-ACCOUNT-PLANNER-20261203-01`
- Executor: Codex
- Upstream: ChatGPT — product/architecture owner and independent reviewer
- Date: 2026-12-03
- Repository: `morerketoko/ai-hub-collaboration`
- Branch: `task/ARK-ACCOUNT-PLANNER-20261203-01`
- Dependency: `ARK-OPS-P0-20261203-01` must be independently accepted before any live integration or modification of the deployed Skill/runtime.
- User preference: **balanced account development**; progressively authorize non-paid gameplay operations; **major resource consumption requires explicit user confirmation**.

## 1. Objective

Design the first Account Planner for the existing Arknights Codex Agent. The system should evolve the current narrative `account-growth.md` and fixed daily checklist into a transparent, state-aware, multi-objective planner that can compare candidate actions, explain trade-offs, and re-plan when account conditions change.

This is initially a **design and isolated-prototype task**, not authorization to change the live Skill, account, MAA runtime, schedule or game. Preserve existing practical experience and do not invent account state or personal priorities.

## 2. User's product preferences

### Development orientation: balanced

Balance these five dimensions:
1. Main story and permanent progression.
2. Time-limited events and finite rewards.
3. Tactical capability and roster coverage.
4. Operator collection and development.
5. Daily/weekly activity and resource efficiency.

Initial weight proposal for experimentation only:
- Main story/permanent progression: 25
- Events/limited rewards: 25
- Tactical capability: 25
- Collection/development: 15
- Routine/resource efficiency: 10

These weights are provisional. The planner must support user-adjustable weights and sensitivity analysis. Do not claim they are empirically optimal. Time-limited loss avoidance should also be represented as a hard deadline/urgency constraint, not only as a weighted score.

### Autonomy orientation: progressive autonomy

The user wants the agent to progressively perform non-paid gameplay operations autonomously, while retaining confirmation for major resource consumption and consequential actions.

Do not interpret this as blanket authorization for all in-game actions. Separate:
- observation and research;
- planning and simulation;
- reversible/free UI operations;
- routine sanity-consuming operations;
- limited/rare inventory consumption;
- premium-currency or paid actions;
- irreversible account choices.

## 3. Required design

### A. State model and provenance

Design a local-first Account Profile schema covering:
- operators: ownership, rarity, level, elite phase, skill levels/masteries, modules;
- inventory: LMD, EXP, skill materials, promotion materials, chips, module materials, currencies and consumables;
- current training/workshop/base occupancy and completion times;
- main story, event, annihilation, daily/weekly progress;
- event shop stock, deadlines and expiring item batches;
- recruitment/collection goals only when explicitly configured by user;
- tactical capability tags derived from actual operators and verified mechanics.

Every state field must include:
- value;
- observed_at;
- source (game screen, MAA OCR, public game data, user supplied, historical inference);
- confidence/verification state;
- optional expiry/staleness policy.

Unknown is a valid value. Never convert unknown to zero or infer an owned operator/inventory count from historical prose. Keep personal profile, inventory and account identifiers local; public collaboration deliverables must use synthetic examples.

### B. Multi-objective objective function

Define a transparent candidate-action model:
`utility = weighted_goal_delta - resource_cost - time_cost - opportunity_cost - uncertainty_risk`

The five goal dimensions and provisional weights above are starting parameters only. Define:
- normalized per-goal progress deltas;
- deadline urgency and irreversible reward loss;
- marginal tactical capability gained by an operator upgrade;
- material/resource vectors and bottlenecks;
- opportunity cost against the best alternative action;
- confidence/uncertainty penalty;
- tie-breakers and Pareto handling when candidates are incomparable.

Do not optimize a single opaque “account power” score. The planner must explain why one action is preferred and show at least one credible alternative.

### C. Operator development planner

Represent each upgrade as a separate incremental action:
- level/elite phase;
- skill rank/mastery step;
- module unlock/level step.

For each action estimate:
- resource vector and required missing materials;
- sanity/farming time and source confidence;
- marginal tactical capabilities unlocked;
- current roster overlap and substitutes;
- modes/stages where the gain matters;
- training occupancy and completion time;
- scarce-material opportunity cost;
- uncertainty and evidence.

Avoid simplistic operator tier lists. A lower-ranked operator may be prioritized if they fill a verified account capability gap. Do not recommend expensive upgrades merely to compensate for a tactical/recognition failure that has not been diagnosed.

### D. Resource economics

Model separately:
- ordinary sanity;
- expiring/free medicine;
- non-expiring medicine;
- event currency and finite shop stock;
- farmable materials;
- rare/limited upgrade materials;
- premium currencies and paid purchases.

Use verified drop-rate/resource sources when calculating farming efficiency; record source/version/date and uncertainty. Never double-count workshop byproducts, event boxes, shop exchanges or inventory reservations.

Provide projections as ranges when drop rates or inventory are uncertain. No unsupported precision.

### E. Dynamic planning and replanning

Define triggers for replanning:
- newly observed operator or inventory change;
- training/workshop completion;
- event/shop deadline changes;
- new stage unlock or stage failure;
- new tactical capability gap;
- material receipt or consumption;
- stale/conflicting state observations;
- user preference or priority changes.

The planner should generate a small candidate set, reject infeasible candidates, score remaining candidates, explain trade-offs, and produce a bounded execution plan. It must not continuously churn priorities without a meaningful state change.

## 4. Permission and autonomy policy

Create an explicit action permission matrix with these default states:

| Action class | Default authority |
|---|---|
| Read game state, public research, inspect logs | Allowed read-only |
| Build plans, simulate costs, compare candidates | Allowed |
| Reversible/free navigation and UI inspection | Allowed after P0 controller/ownership safeguards pass |
| Routine sanity-consuming farming/known daily tasks | Progressive autonomy; initially require verified target, sanity budget, deadline and bounded run count; no unattended expansion |
| Use ordinary consumables/medicine | Confirmation required until the existing Skill/receiver policy conflict is reconciled |
| Consume scarce/limited materials, module blocks, limited event items | Explicit confirmation required |
| Spend Originium / premium currency / paid purchases / gacha | Prohibited by default; requires fresh explicit authorization for the specific action |
| Irreversible account choices or actions with uncertain consequences | Confirmation required |
| Change Skill policy, automation schedule, or execution permissions | Separate scoped authorization |

Further requirements:
- Confirmation must identify exact action, target, amount, expected result, worst-case cost and rollback/irreversibility.
- Approval is action-specific and expires after the action or material state change; no blanket future approval.
- Unknown resource state, stale observation, ambiguous controller ownership or failed preflight means stop.
- A model score can never override a permission gate.
- P0 single-controller lease must be accepted before any autonomous execution is enabled.
- Introduce progressive autonomy tiers (observe-only → recommend → supervised execution → bounded routine autonomy), with evidence-based promotion and immediate downgrade after unexplained failure.
- Never create/modify schedules in this task.

## 5. Architecture and responsibility boundaries

Keep the existing Codex as the strategic reasoning orchestrator. Deterministic code handles:
- inventory arithmetic and reservations;
- deadline calculations;
- candidate feasibility and hard permission gates;
- resource vectors and cost calculations;
- score computation and audit log;
- state freshness and confidence checks.

LLM handles:
- generating candidate goals;
- interpreting unusual events and user intent;
- researching uncertain mechanics;
- explaining alternatives and trade-offs;
- proposing but not directly committing preference changes.

MAA remains the execution adapter, not the planner. No autonomous fine-tuning/RL is required for Account Planner MVP.

## 6. Deliverables

Create only sanitized documents and synthetic-data prototype on this task branch:

1. `.ai/tasks/ARK-ACCOUNT-PLANNER-20261203-01/PRODUCT-SPEC.md`
   - goals, non-goals, user preference interpretation, UX/output examples.
2. `.ai/tasks/ARK-ACCOUNT-PLANNER-20261203-01/STATE-SCHEMA.md`
   - typed schema, provenance, freshness, unknown/null semantics, privacy boundaries.
3. `.ai/tasks/ARK-ACCOUNT-PLANNER-20261203-01/OBJECTIVE-MODEL.md`
   - formula, provisional weights, normalization, deadline treatment, opportunity cost, examples and sensitivity analysis.
4. `.ai/tasks/ARK-ACCOUNT-PLANNER-20261203-01/PERMISSION-MATRIX.md`
   - autonomy tiers, action classes, approval lifecycle, stop/downgrade conditions.
5. `.ai/tasks/ARK-ACCOUNT-PLANNER-20261203-01/MVP.md`
   - smallest implementation plan, module boundaries, test plan, integration dependency on P0.
6. Optional isolated prototype under `projects/arknights-account-planner/` using synthetic account data only. Demonstrate candidate generation, feasibility filtering, scoring, alternative explanation and approval gate.
7. `.ai/tasks/ARK-ACCOUNT-PLANNER-20261203-01/RECEIPT.md`
   - exact base SHA, commands, tests, changed files, privacy review, sync state, blockers.

## 7. Explicit scope boundaries

- Do not inspect or publish real private account inventory/roster exports unless locally necessary; this round can use synthetic examples.
- Do not modify the live `arknights-daily` Skill, `account-growth.md`, scripts, receiver/runtime, MAA jobs/config, emulator, game or active automation.
- Do not execute game operations or spend sanity/items/materials/currencies.
- Do not change user preferences; use the stated balanced preference and progressive autonomy.
- Do not upload private profile, credentials, screenshots, raw logs, local paths or account identifiers.
- Do not implement a new RL training pipeline in this task.
- Do not merge to main, force-push, or modify other task branches.
- P0 task remains the prerequisite for live integration. This task may design against its expected lease contract but must not implement or bypass it.

## 8. Acceptance criteria

- AC-01: Balanced five-dimension objective model represented with provisional, tunable weights.
- AC-02: Deadline/finite-reward urgency represented explicitly, not hidden solely in weights.
- AC-03: Account state schema records provenance, freshness, confidence and unknown values.
- AC-04: Operator development is modeled as incremental capability gains versus resource/opportunity cost.
- AC-05: Resource economics distinguishes sanity, medicines, rare materials, event items and premium currencies.
- AC-06: Candidate planning compares at least two alternatives and explains the chosen action.
- AC-07: Permission matrix implements progressive autonomy and hard confirmation gates for major/irreversible resources.
- AC-08: LLM/deterministic/MAA responsibilities are separated.
- AC-09: Synthetic prototype tests unknown/stale state, resource constraints, deadline urgency, alternative ranking and approval blocking.
- AC-10: No live Skill/runtime/game/account/schedule changes; public files contain synthetic examples only.
- AC-11: All deliverables read back from the remote task branch with exact final SHA.

## 9. Evidence and reporting

Use PASS / PARTIAL / FAIL / BLOCKED / UNKNOWN. Distinguish source facts, user preferences, design proposals and unvalidated weights. Include reproducible test commands and outputs. Do not claim actual account optimization without real account data and independent outcome evidence.

## 10. Synchronization authorization

The user explicitly requested refinement of the Account Planner objective and permission design within the ongoing AI-Hub collaboration. This authorizes this task branch and its sanitized design deliverables/prototype only. It does not authorize live Skill, account, game, schedule, or execution-permission changes.
