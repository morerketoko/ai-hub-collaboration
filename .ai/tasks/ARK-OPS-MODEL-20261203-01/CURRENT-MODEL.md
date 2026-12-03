# CURRENT MODEL — Reconstructed from the Deployed Sources

## 1. Executive reconstruction

The current system is not one agent. It is a layered but loosely coupled operating arrangement:

1. **Codex/LLM policy layer** interprets a long Markdown Skill, current screen evidence, web research and a narrative account-growth queue.
2. **Small deterministic helpers** provide a fixed next-action label, batch arithmetic, a read-only runtime probe/status bridge, and a separate one-stage MAA CLI wrapper.
3. **Local receiver/runtime** compiles selected human goals into internal operations, validates a profile/source manifest, owns a session, invokes MAA/UI adapters and writes receipts/frames.
4. **Static copilot JSON jobs** encode squad requirements and exact actions for individual stages.
5. **Verification** combines screen/OCR, MAA logs, settlement screens, reward pages and human interpretation.
6. **Learning** is a direct narrative write-back into the live Skill and account-growth Markdown.

This preserves substantial practical experience, but the strategic model, execution model and learned evidence are not represented by one versioned state contract.

## 2. Authority hierarchy

### Hard boundaries

Source facts:

- `SKILL.md:16-18` establishes long-horizon goals, MAA as the default tool, privacy limits and the distinction between model inference, public evidence and account evidence.
- `SKILL.md:104-110` limits mail/gacha, protects premium resources and requires post-action re-read for training/module changes.
- `fight-once.ps1:7` fixes medicine and stone use to zero for that wrapper.
- `receiver_setup_v1.py:36-57` rejects non-zero originium or medicine in the public receiver profile.
- `receiver_setup_v1.py:83-106` makes goal change approval explicit, sets unknown transitions to pause/report and caps attempts.

### Priority rules

The Markdown policy is more expressive than the scripts:

- Base then recruitment, followed by activity/growth/sanity work and reward collection (`SKILL.md:92-102`).
- Weekly annihilation, activity deadlines, event-shop finite inventory, first clears, expiring medicine and concrete growth gaps are the major tie-breakers (`SKILL.md:57-60`, `83-88`).
- Operator growth uses an ordered table plus narrative exceptions (`account-growth.md:3-21`).
- `plan.ps1:7` reduces this to one fixed chain: unknown/pending weekly -> event -> story -> material.

There is no general alternative evaluator. The LLM resolves conflicts outside the script.

## 3. Responsibility boundaries

| Decision/action | Actual owner | Evidence |
|---|---|---|
| Interpret user intent and current priorities | LLM | `SKILL.md` is prose; no parser converts most rules into state or constraints. |
| Select operator-growth target | LLM | `account-growth.md` contains a five-row ordered queue and narrative comparisons, not executable scoring. |
| Return simple next category | `plan.ps1` | Single `if/elseif` chain at line 7. |
| Compute multi-run series size | `daily-ops.ps1` | Lines 7-10 use `min(MaxSeries, floor(Sanity/Cost))`. |
| Check/status receiver | `daily-ops.ps1` -> `ark.py` | Lines 13-20; no execution command is exposed by this wrapper. |
| Execute one proxy stage | `fight-once.ps1` -> separate MAA CLI | Lines 3-15; one stage, one time, one series. |
| Compile broad human goals | `receiver_goals_v1.py` | Goals map to internal capabilities; unsupported cases fail closed. |
| Source/profile integrity and environment | `receiver_setup_v1.py` | Profile and 597-file manifest validation before run. |
| Single-owner module session | `receiver_session_v1.py` | Owner, command queue, frames, results and release lifecycle. |
| Low-level game navigation and verification | Legacy runtime + adapters | MAA logs, UI state, OCR, receipts and settlement checks. |
| Stage action timing | MAA/copilot JSON | Fixed deploy/retreat/skill actions. |
| Promote experience to reusable rule | LLM direct edit | `SKILL.md:24` instructs direct updates; no promotion workflow exists. |

## 4. State model actually used

### Inputs

- User instructions and schedule prompt.
- Current game screen/OCR and MAA logs.
- Local profile and runtime target.
- Runtime JSON state: training/module plans, handoff binding, owner pointer and receipts.
- Narrative account state in `account-growth.md`.
- Static copilot job requirements/actions.
- External official/community research selected by the LLM.

### Outputs

- A next-action category from `plan.ps1`.
- Batch count and expected sanity balance from `daily-ops.ps1`.
- MAA task launches or session commands.
- Screenshots/frames, receipts, log lines and transient generated jobs.
- Narrative updates to the live Skill/account-growth record.

### Freshness

- The runtime captures timestamped evidence for some observations, e.g. stamina (`arknights_daily_runtime_v12.py:3139-3172`).
- The Skill often requires a fresh screen read before spending resources.
- The narrative queue has no uniform `observed_at`, source, confidence or expiry fields; some dated sections mix current state with historical failures.

## 5. Execution and recovery model

### Public receiver

`ark.py:138-213` compiles the goal, validates configuration, reuses an existing compatible owner when possible, preflights the environment, then dispatches to a tool, full daily flow or a named session. `ark.py:281-310` exposes status/continue/action/append/finish against the original session rather than starting a second owner.

The runtime enforces a Windows named mutex (`arknights_daily_runtime_v12.py:960-1008`). The receiver session additionally records owner identity and refuses incompatible takeover (`ark.py:166-180`).

### Separate stage wrapper

`fight-once.ps1` uses a different MAA CLI root. It checks that exactly one requested ADB device is online, but it does not acquire the runtime mutex or inspect the receiver owner pointer. Thus the architecture contains two execution stacks whose mutual exclusion depends on the LLM/operator following prose.

### Retry and stop

- Plan compilation caps attempts and rejects unknown/underspecified modes (`arknights_daily_runtime_v12.py:1442-1518`).
- Action-level authorization is checked by `_plan_allows` (`1527-1536`).
- SSS has a bounded consecutive-failure helper (`14727-14729`).
- Battle verification has no fixed battle timeout; it exits on classified MAA/UI states and selected stall conditions (`7503-7569`).
- Static jobs themselves can contain retry values not aligned with the higher-level stop policy; the Skill warns not to treat large job retry values as a daily retry budget.

## 6. Verification model

The deployed policy correctly separates several evidence levels:

1. Configuration/path saved.
2. Queue/task started.
3. Battle entered.
4. Settlement observed with required stars/kills.
5. Proxy/record saved.
6. Reward claimed and state re-read.

Evidence-backed strengths:

- `verify_battle` does not equate an MAA completion callback with victory and checks formation, story, battle and victory states.
- Stamina observation requires two matching OCR samples before marking verified.
- Mainline verification returns to the map and attempts visual confirmation.
- The Skill repeatedly states that launch/import/MAA completion is not settlement.

Limits:

- `verify_daily_completion:20643-20672` does not enter the task page; task reward completion is primarily inferred from MAA log markers.
- The selected local `auto_run.log` lines for 16-13 and PV-S-1 prove job path loading and Copilot start, not settlement. The success/failure details are only corroborated by the narrative account record and activity report.
- A historical receiver receipt ended `deadline_reached_environment_preserved` with controller release true but cleanup verification false, demonstrating that session termination and business completion are distinct.

## 7. Learning and memory model

`SKILL.md:24` instructs the agent to update the live Skill whenever reusable experience appears. The actual record combines:

- stable boundaries;
- current priorities;
- one-off account state;
- stage-specific tactics;
- failed attempts;
- dated success evidence;
- unresolved hypotheses.

There is no machine-readable evidence schema, confidence score, source/game version, supersession edge or regression case. Contradictory observations are preserved as prose and must be interpreted by the next LLM invocation.

## 8. Activity #9 claims versus source evidence

| Claim | Audit status | Independent evidence |
|---|---|---|
| Skill/account-growth/scripts/JSON division | PASS | Exact local files and responsibilities confirmed. |
| MuMu + MAA execute; Codex researches/selects/adapts/verifies | PASS | Skill rules, receiver/runtime boundaries and logs support the division. |
| Daily workflow covers base/recruit/annihilation/event/mainline/growth/rewards | PASS | Present in Skill and receiver goal catalog, though not all are uniformly automated. |
| Verification distinguishes launch from settlement/reward | PASS | Repeated in Skill and implemented in several runtime functions. |
| PV-S-1 normal/challenge first clears | PARTIAL | Narrative record states success; selected automation log only proves job launch. No sanitized settlement receipt was located in the inspected evidence. |
| 16-13 practice success did not guarantee formal success | PARTIAL | Narrative record and multiple job launches support the failure sequence; selected log does not itself include the settlement/failure screen. |
| One-stage success does not prove unattended stability | PASS | Explicit in Skill and consistent with static-job/runtime architecture. |

## 9. Current model summary

The system is strongest at retaining practical rules and refusing to equate process completion with game completion. It is weakest at converting those rules into a consistent, versioned state and decision model. The planner is largely an LLM following a long ordered checklist, while execution is split between a manifest-guarded receiver and an independent MAA CLI wrapper. Learning is direct mutation of the live policy rather than evidence promotion through review and regression.
