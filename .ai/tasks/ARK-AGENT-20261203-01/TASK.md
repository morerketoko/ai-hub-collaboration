# TASK — Arknights Autonomous Game Agent (Discovery + MVP)

- Task ID: `ARK-AGENT-20261203-01`
- Executor: **Codex** (Windows development environment); ChatGPT is upstream architect and independent reviewer.
- Status: **READY**
- Date: 2026-12-03
- Repository: `morerketoko/ai-hub-collaboration`
- Task branch: `task/ARK-AGENT-20261203-01`
- Baseline: branch created from `main`; observed repository checkpoint candidate `0c803610e3194ab359fa7877750206950064fba0`. Before implementation, verify the task branch's parent and record the exact base SHA in RECEIPT. Do not rebase or change baseline silently.

## 1. Objective

Design and implement the first usable foundation for an **Arknights autonomous game-playing agent**. The long-term goal is an agent that can perceive a live battlefield, reconstruct game state, plan deployments and skill timings, execute actions, observe outcomes, and re-plan until a stage is cleared.

This task is a bounded Phase 0/1: repository reconnaissance, source validation, data model, and a small working vertical slice for static stage understanding and tactical planning. Do not claim autonomous gameplay is achieved in this phase.

## 2. User intent and operating assumptions

- Target experience: **autonomous player**, not merely a text攻略 chatbot.
- Initial focus: general stage understanding, beginning with ordinary main-story stages; design data model so event/challenge/roguelike modes can be added later.
- Runtime environment is not yet confirmed. Prefer a Windows desktop/emulator-compatible architecture, but keep the perception/execution adapter replaceable and report platform assumptions.
- GPT is the reasoning/planning component; deterministic code should handle data parsing, coordinate transforms, validation, and action constraints where possible.
- Human-in-the-loop during early testing. No unattended grinding, paid purchases, account credential collection, anti-cheat bypass, memory injection, or evasion of game protections. Do not automate network/API abuse. Use documented/public data and ordinary visible UI interaction only, subject to game/platform rules.

## 3. Scope

### In scope
1. Inspect existing AI-Hub Skills Registry and available local tooling before building anything. Reuse suitable existing skills and report gaps; do not create a new skill unless a real reusable gap is demonstrated.
2. Evaluate and document candidate sources:
   - PRTS Wiki for human-readable Chinese reference and cross-checks.
   - Gacha.gg stage viewer for map/path visualization.
   - ArknightsGameData (Kengxxiao) for machine-readable game data.
   - MaaAssistantArknights as an implementation reference for stage data, perception, and automation architecture—not as a dependency to copy blindly.
3. Verify source availability, license/terms, update cadence, schema stability, version compatibility, and data completeness. Clearly separate verified facts from assumptions.
4. Define normalized schemas for:
   - operators (profession, rarity, stats, talents, skills, ranges, module/level parameters);
   - enemies (HP, ATK, DEF, RES, movement, weight, abilities, damage types);
   - stages (map grid, tiles, deployability, spawn/goal points, lanes/routes);
   - waves/spawns (enemy IDs, timing/order/count/entry);
   - battle state (DP, life, deployed units, skill readiness, enemy positions/status);
   - action plan (deploy, retreat, skill, timing/trigger, expected effect).
5. Build a minimal ingestion/normalization prototype for **one representative ordinary stage** and its relevant enemies. Include provenance and source version/hash. Do not fabricate missing fields.
6. Build a static stage analyzer that can emit a human-readable tactical brief: map geometry, enemy routes/waves, key threats, candidate role requirements, and a draft deployment plan. Mark uncertainty and missing information.
7. Add fixtures and tests for parsing, coordinate consistency, unknown IDs, incomplete data, and provenance.
8. Produce a phased architecture for future screenshot perception, state tracking, action execution, and closed-loop evaluation.

### Out of scope for this task
- Full game-playing automation or claiming successful autonomous clears.
- Building a general-purpose computer-use framework.
- Training/fine-tuning a foundation model.
- Collecting user account credentials or private account data.
- Broad coverage of every game mode before the vertical slice works.

## 4. Required deliverables

Create/update only files on this task branch:

1. `.ai/tasks/ARK-AGENT-20261203-01/RESEARCH.md`
   - source comparison, source access evidence, terms/licensing notes, freshness and limitations.
2. `.ai/tasks/ARK-AGENT-20261203-01/SCHEMA.md`
   - normalized data model with field definitions, units, coordinate convention, provenance, and unknown/null policy.
3. `.ai/tasks/ARK-AGENT-20261203-01/MVP.md`
   - architecture, vertical slice, setup/run instructions, example tactical brief, known limitations, next phases.
4. Working prototype and tests in a clearly scoped folder, preferably `projects/arknights-agent/` (or explain if the repository already has a better location).
5. `.ai/tasks/ARK-AGENT-20261203-01/RECEIPT.md`
   - exact baseline SHA, commits, changed files, commands run, test results, source evidence, deviations, remaining blockers, and sync state.

## 5. Acceptance criteria

- AC-01: Existing Skills Registry/tooling inspected; reuse decisions documented.
- AC-02: At least three candidate data/reference sources checked directly; links and check date recorded.
- AC-03: Source-derived facts, model inference, and unresolved assumptions are explicitly separated.
- AC-04: Schema covers operators, enemies, stages/maps, waves, battle state, and actions.
- AC-05: One ordinary stage has a reproducible normalized dataset with source provenance.
- AC-06: Analyzer produces a tactical brief from that dataset without inventing unavailable facts.
- AC-07: Unit tests cover parsing and key coordinate/data integrity rules; all reported test commands actually run.
- AC-08: Architecture explicitly distinguishes static knowledge, game mechanics, tactical planning, visual state estimation, and execution.
- AC-09: Safety/platform boundary documented; no anti-cheat bypass, credential collection, hidden-memory manipulation, or unapproved external side effects.
- AC-10: Receipt pins exact baseline and implementation commit SHA; all changed files are on this task branch only.

## 6. Dependencies and constraints

- Public reference sources listed above; no paid API is required or authorized.
- Do not upload copyrighted game assets wholesale. Prefer IDs, structured facts, metadata, and links; keep only minimal assets needed for local tests and document provenance.
- No secrets, account identifiers, credentials, personal game account data, or private user files in this public collaboration repository.
- Do not modify `main`, force-push, merge, rewrite history, or touch other task branches.
- If the baseline SHA or source data cannot be verified, stop that dependent part and report the exact blocker; continue independent research where possible.

## 7. Execution plan

1. Read repository protocol and Skills Registry; inspect current task branch and pin baseline SHA.
2. Survey sources and select one stage with reproducible data.
3. Define schema and coordinate convention before coding ingestion.
4. Implement ingestion + normalization + static analyzer + tests.
5. Run tests and a clean example; capture command output in receipt.
6. Write architecture and limitations; commit to this task branch.
7. Re-read remote files and diff after push; provide exact SHA and status.

## 8. Synchronization authorization

The user explicitly requested that this task be delivered through GitHub for Codex to collect. This authorizes creating this task branch and publishing the task instructions/deliverables on this branch only. It does **not** authorize merging into `main`, modifying unrelated branches, publishing private data, or expanding permissions.


## 9. Ecosystem research addendum (read before implementation)

Read `.ai/tasks/ARK-AGENT-20261203-01/ECOSYSTEM-RESEARCH.md` before choosing architecture. It identifies candidate projects/skills including `arknights-llm-agent`, `MaaPilot`, `arknights-mcp`, `arknights-skill`, and MAA. Treat it as an initial research map, not a verified code audit. Independently inspect current source, commit activity, licenses, actual implementations, tests, and real-game evidence. Reuse existing components where technically and legally appropriate; do not duplicate their functionality. Explicitly record keep/adapt/reject decisions in `MVP.md` and `RECEIPT.md`. In particular, distinguish static攻略, replaying a known copilot JSON, daily-task orchestration, mock simulation, and autonomous solving of an unseen stage.
