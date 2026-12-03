# SOURCE MAP — Existing Arknights Codex Operating Model

## 1. Result

| Item | Status | Evidence |
|---|---|---|
| Exact local Skill package | PASS | `<CODEX_HOME>/skills/arknights-daily` exists and all nine top-level files were read and hashed. |
| Exact remote source package | UNKNOWN | No matching source tree was found in the owner's current GitHub code index or any branch of the eight recently active repositories checked. |
| Uploaded activity report | PASS | `morerketoko/ai-hub-activity#9`, created `2026-12-03T10:46:02Z`; it contains a narrative report, not the Skill source package. |
| Live Skill modified by this task | PASS | No local Skill, automation runtime, schedule, game, MAA job or account state was modified. |

The canonical source reviewed is therefore the local package. It is not inside a Git worktree, so no repository, branch or source commit can be truthfully assigned to it. The remote-package claim remains unverified; the blocker is provenance, not file availability.

## 2. Sanitized roots

| Alias | Category | Authority |
|---|---|---|
| `<CODEX_HOME>/skills/arknights-daily` | Live Codex Skill package | Strategy, account-growth record, three PowerShell helpers and four copilot jobs. |
| `<ARK_AUTOMATION_ROOT>/skill/runtime` | Local automation runtime | Public receiver, session owner, legacy runtime, MAA/UI adapters and generated evidence. |
| `<ARK_RUNTIME_OUTPUTS>` | Local-only transient evidence | Logs, receipts, frames, cached MAA resources and generated jobs; never publish raw. |
| `<CODEX_HOME>/automations/automation-2/automation.toml` | Active schedule definition | Heartbeat prompt scheduled for 02:00 Asia/Shanghai. |

Absolute drive paths, account keys, emulator addresses, screenshots, roster exports and raw logs are intentionally omitted.

## 3. Skill inventory

SHA-256 was computed from the files read on `2026-12-03`.

| File | Bytes | SHA-256 | Role |
|---|---:|---|---|
| `SKILL.md` | 29,106 | `ca6441e492084100c6d2f0d4c3edaa32ed9f6b4c1494905a0fdba64d8ab02a7d` | Strategy, permissions, priorities, operational lessons and verification rules. |
| `account-growth.md` | 12,399 | `3a68c7f31b2f187f3f368a8cc3dcc0df1407f8bcf29fb465bab011a144cc3e92` | Operator queue, material policy and dated account-specific experience. |
| `plan.ps1` | 725 | `f330a0cad12037a002a6dc9344161d68954dc60811d213e846664939616235fd` | Plan-only fixed priority selector. |
| `daily-ops.ps1` | 1,019 | `d2eccdbce3acd69c88b24d4f210e0a0f6ee94a1989b618e65560c1973773d1d7` | Batch arithmetic and read-only `ark.py check/status` bridge. |
| `fight-once.ps1` | 1,002 | `32147d8e803af8ee6e906615bce282ae3f078bc421b998df542e2eaaf88e1c69` | Separate MAA CLI single-stage preview/execute wrapper. |
| `camp-r32-91254-saria.json` | 1,733 | `0f9ce4311aeff9534cb38569293258d7527293ec73cdaaeb7527616bb6624283` | Static annihilation copilot job, 9 actions. |
| `camp-r33-107767-texas.json` | 2,786 | `346722be6b86a259038e1b43567d2dbb6c5fffeb4a17943d242e9ab0a8ad9c8d` | Static annihilation copilot job, 13 actions. |
| `camp-r34-v1.json` | 2,149 | `229e557229335fb447845b79d95ddb184d28988a44415d0ed63aeb5c33c60e2e` | Local candidate, 13 actions. |
| `camp-r34-v2.json` | 7,860 | `ec871eee4b99c407c5c55ea44127d9e3e615d146f8c38f7809caad232489a8f8` | Account-adapted candidate, 32 actions. |

All four JSON files parsed successfully. They contain squad/group requirements and fixed deploy/retreat/skill triggers; they do not contain a structured validation result, evidence confidence, game-data version or promotion state.

## 4. Referenced runtime inventory

| File | SHA-256 | Purpose | Integrity state |
|---|---|---|---|
| `ark.py` | `50b799ae549c43377e8773d1b65887afa319a9bc946955d8701a60036f5976be` | Public goal/check/status/continue entrypoint. | Matches `SOURCE_MANIFEST.json`. |
| `receiver_setup_v1.py` | `bb92237121aac8f6c86536762435ac139f5efc9f52fd269dc5d541e747e3ad98` | Profile, source integrity, preflight and runtime assembly. | Matches manifest. |
| `receiver_catalog_v1.py` | `4816b1d116e85ee91d8b9b704a28b63f5dedc66030988a7d2f493922caa8a656` | Internal capability registry. | Matches manifest. |
| `receiver_goals_v1.py` | `62ed829b70995853e83f915471603beb759a3f9fdea09dac80d424657ecdd545` | Human goal compiler and custom daily module order. | Matches manifest. |
| `receiver_session_v1.py` | `0d22c747da2a57bbae98d0ee0900061c4f6e122fb0bc4083a73b70f28e9e0986` | Single-owner session, frames, command queue and receipt. | Matches manifest. |
| `receiver_operations_v1.py` | `d458b98aec45e74ae74528473fd47643878cd9f305069eb8d8d4f844cfaab053` | Maps tasks to domain operations and verification. | Matches manifest. |
| `run_daily_v167.py` | `34a3e17839e9e5325073dba816a5e86f0204738fdfa3ade0fcfa889374e29100` | Legacy full-daily composition entry. | Matches manifest. |
| `daily_dispatch_v1.py` | `13c4da98821738a968b80e8b6a6e1c6589ac00c22217753f50030549268e973e` | Selected-scope dispatch and binding preflight. | Matches manifest. |
| `arknights_daily_runtime_v12.py` | `20d6b691ffc351f3085b5e813b800b2d2ad51c256b3b3804aa1eab040beb7dd1` | Large legacy runtime with navigation, planning, MAA and verification. | **Does not match** manifest hash `eb2322e7…`; public `ark.py check` refuses to proceed. |
| `sss_park_mudrock_trial.py` | `a573dea6e8cc9fd23fac7baa46417529a7fcb4c0116a9ce9ba6289ef2769367c` | Local opt-in transformation of one SSS job/profile. | Not listed in the source manifest. |
| Generated bounded SSS job | `9b58b756053bdd2f01552d9beddb745481a74d220cef59c55e2b616e9915a7d6` | Local generated six-stage execution job. | Transient/local-only evidence. |

`SOURCE_MANIFEST.json` reports version `1.2.5`, kind `source-integrity-only`, 597 files and SHA-256 `5230a51dd53f4834975169ec117ddc5f96851861866625caafde73a1a2c3b53e`.

## 5. Actual dependency and call graph

```text
02:00 heartbeat prompt
  -> Codex/LLM reads SKILL.md + account-growth.md + current screen/research
  -> chooses one of three local helper paths
     A. plan.ps1 -> JSON next-action label only
     B. daily-ops.ps1 -> batch arithmetic OR ark.py check/status
     C. fight-once.ps1 -> separate MAA CLI, one stage/one series

Broader runtime path used by the Skill narrative:
  ark.py
    -> receiver_goals_v1.compile_goal()
    -> receiver_setup_v1.configured()
       -> profile validation
       -> SOURCE_MANIFEST integrity check
       -> optional environment preflight
    -> receiver_catalog_v1 capability route
    -> receiver_session_v1.serve() OR legacy run_daily_v167.full()
       -> receiver_operations_v1 / domain adapters
       -> arknights_daily_runtime_v12 navigation + MAA/UI actions
       -> screen/OCR + MAA log + receipt/frame evidence
       -> settlement/reward verification

Copilot JSON path:
  LLM selects/adapts JSON
    -> MAA GUI/Core imports or loads job
    -> static actions execute
    -> Codex/runtime must independently verify settlement and rewards

Learning path:
  outcome + human interpretation
    -> direct edits to SKILL.md/account-growth.md
    -> no structured proposal, review gate, supersession index or regression suite
```

The four copilot JSON files are referenced narratively by `SKILL.md`/`account-growth.md`; none of the three PowerShell helpers imports or validates those files directly.

## 6. Source evidence read

### Fully read

- All nine files in `<CODEX_HOME>/skills/arknights-daily`.
- `ark.py`, `receiver_setup_v1.py`, `receiver_catalog_v1.py`, `receiver_goals_v1.py` and the relevant session/operation entrypoints.
- Relevant functions in the large runtime: execution-plan compilation, action authorization, single-instance mutex, stamina observation, battle verification, SSS retry, mainline verification and daily verification.
- Active schedule definition.
- Minimal local evidence: one receipt summary and selected log lines around referenced stage/job launches.
- Activity report #9 metadata and body claims.

### Read by targeted structure/hash, not full body

- The 1 MB legacy runtime was inspected only at relevant functions and call sites.
- The generated SSS job was parsed/hashed through its referenced adapter and output location; raw account-specific contents were not published.
- Raw screenshots, full logs, roster exports, inventory and private runtime profile were deliberately not read into the deliverables.

## 7. Remote provenance search

The following sources were checked without finding the Skill source tree:

1. All refs currently available from `morerketoko/ai-hub-collaboration`.
2. GitHub code search for `account-growth.md`, `fight-once.ps1`, `camp-r34-v2.json` and `arknights-daily` under owner `morerketoko`.
3. Every branch tree of the eight recently active repositories: collaboration, activity, knowledge-lab, Obsidian repository, knowledge-atlas, knowledge-handoff, kaogong-atlas and academic-problem-journal.
4. Local activity repository history.

Result: the only verified remote upload is the narrative activity issue. Remote repository/branch/commit for the exact Skill package remains `UNKNOWN`.
