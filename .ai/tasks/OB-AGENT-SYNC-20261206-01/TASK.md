---
task_id: OB-AGENT-SYNC-20261206-01
executor: codex
base_commit: b02c3d13af41599278a58f646e8be63bd3fe77f8
branch: task/OB-AGENT-SYNC-20261206-01
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
artifact_sha: a9f841387220db75d711b7c82233593d50368fcc
receipt_sha: 2daa77f84786578c979432e31a7e195d6951bb89
remote_head_sha: 2daa77f84786578c979432e31a7e195d6951bb89
claimed_by: codex
claimed_at: 2026-12-06T13:37:21+08:00
updated_at: 2026-12-06T13:50:34+08:00
---
# TASK — Obsidian ↔ GitHub Knowledge Sync and Agent Note Publishing

- Task ID: OB-AGENT-SYNC-20261206-01
- Executor: Codex (same Windows environment containing Obsidian Vault, two note Skills and sync scripts)
- Upstream: ChatGPT — product/architecture colleague and independent reviewer
- Repository: morerketoko/ai-hub-collaboration
- Branch: task/OB-AGENT-SYNC-20261206-01
- Knowledge repository: private morerketoko/ob-, shared branch codex/obsidian-share
- Mode: B investigation and implementation plan; isolated synthetic proof-of-concept only
- Execution: Goal mode; recommend Astra Ultra / High if available; record actual selection honestly

## 1. User objective

The user wants a low-friction workflow in which:
1. All agent endpoints (Codex, Doubao, DSH and future agents) using either existing note Skill publish a completed video note immediately after local save and validation.
2. The note becomes readable by ChatGPT through the existing GitHub connector without manual copying or a separate user upload request.
3. Obsidian desktop has a convenient manual Sync/Publish button/command, clear status, and safe automatic synchronization.
4. Newly published notes are incrementally indexed so ChatGPT can discover recent additions and Knowledge Atlas can later consume a sanitized index.
5. Full Vault backup and curated AI-readable publishing remain separate.

The user approved both improvements: incremental note discovery/index and an Obsidian-side convenient sync command/button. Inspect existing plugins first. Produce a plan and only isolated synthetic proof-of-concept in this task; do not silently modify the live environment.

## 2. Verified upstream research

### Existing private shared branch
Repository: morerketoko/ob-, branch codex/obsidian-share. Remotely read README blob: 86c0d54b8fa4cce6b2ef570dc2aa0fb1c0fc4b1b.
- 01-知识: knowledge notes.
- 02-项目: project handoffs.
- 03-资源: public links and authored summaries.
- Only authored, sanitized Markdown is published.
- Other AI endpoints are read-only; readers pin relative path and git rev-parse HEAD.
- No credentials, personal data, private chats, absolute paths, raw logs or full third-party texts.
- Local deletion does not remove published Git history.
This README is the policy baseline. Do not change it or the private repository in this task.

### Existing Obsidian plugin candidate
Official upstream: https://github.com/Vinzent03/obsidian-git
Fetched README and manifest. Plugin ID obsidian-git, version 2.44.0, minimum Obsidian 1.13.0, isDesktopOnly=false.
Features include scheduled auto commit/pull/push, auto-pull at startup, Source Control View, History View, Diff View, stage/unstage/commit, push/pull and Commit-and-sync commands.
Important caveat: README explicitly calls mobile Git support highly unstable; no SSH authentication, limited repo size, no submodules, and possible crash/hang on large vaults.
Assessment: this plugin manages the Git repository into which it is installed. It does NOT implement curated filtering/redaction/export from the full local Vault into codex/obsidian-share. Do not configure whole-Vault push to the AI-readable branch.

Preliminary recommendation: do not build a replacement Git engine. Investigate whether the existing Windows export/sync script can be the single publishing service. Agent Skills call one shared publish interface; Obsidian Git can provide general Git UI only where safe; a small Obsidian ribbon/command companion may invoke the curated publisher, not raw Git push of the full Vault. Update an incremental index only after successful remote verification.

## 3. Inspect actual local environment

Do not ask the user to manually copy files. Locate and inspect:
- Both existing video-note Skills (Codex and Doubao/DSH variants), entrypoints, scripts and templates.
- Shared note creation/export helpers.
- Vault path (keep private in public deliverables).
- Current sync/export scripts, allowlists, redaction rules, scheduling mechanism, logs and locking.
- Git remote and branch configuration for curated share.
- Installed Obsidian community plugins and relevant plugin IDs/config.
- Existing knowledge-atlas indexing/export workflow if wired to the shared branch.

Trace: video source → note generation → local save → frontmatter/tags → export filter → redaction → shared branch commit/push → remote verification → index update → ChatGPT discoverability.

Record exact local file hashes and source versions privately; public deliverables use sanitized paths and safe hashes only.

## 4. Plugin and ecosystem review

Review at least:
1. Vinzent03/obsidian-git: Git UI, scheduled commit/push, source-control commands.
2. Official Obsidian plugin API docs for ribbon icons, commands, status bar, settings and desktop/mobile capabilities.
3. Already-installed plugins capable of ribbon buttons or safe local workflow invocation.
4. GitSync only if mobile use is relevant; primary request is Windows desktop.

Assess whether existing plugins suffice; whether Obsidian Git can safely operate on the full Vault; whether a tiny companion plugin is needed; how it securely invokes the local publisher without exposing GitHub tokens; local IPC/loopback/custom URI/script bridge trade-offs; plugin security limitations; current plugin configuration.
Do not assume arbitrary shell execution is safe or available. Verify API and installed capabilities.

## 5. Required architecture

### A. One shared publisher for all agents
Define a local publisher contract usable by both Skills and all endpoints. Suggested shape: publish_note(relative_vault_path, note_kind, source_agent, idempotency_key). Adapt to actual environment.
Publisher must:
- accept only paths inside configured Vault; reject symlinks/path traversal/outside paths;
- apply allowlist and privacy/redaction checks;
- validate note completeness/frontmatter/tags;
- stage only the target note and required sanitized metadata, never the whole Vault;
- commit/push through dedicated share worktree/export copy;
- use one writer lock and idempotency key;
- verify remote branch HEAD and exact file blob/content;
- mark published only after remote readback;
- return structured receipt: status, relative path, commit SHA, blob SHA, source agent, timestamp, rejection reason.
Never permit unrestricted git add ., push main, or direct Skill writes to shared branch.

### B. Fast video-note publishing
Both Skills call the shared publisher immediately after successful local save and validation.
- Success returns remote path and commit SHA.
- Failure preserves local note and reports LOCAL_SAVED_REMOTE_PENDING; enqueue retry; never claim upload succeeded.
- Retry is idempotent.
- Explicit note publishing must not wait for the 30-minute periodic backup interval.
- Periodic sync remains a safety net for missed/other eligible notes.
- Distinguish generated, locally saved, eligible, remotely pushed, and remote-readback-verified states.

### C. Obsidian desktop UI
Provide ribbon button and Command Palette command: Publish pending AI notes; optional Publish current note to AI-Hub; status bar with last sync time, pending count and result; preview eligible files before bulk publish; show rejected files and privacy reasons; no destructive delete/reset/force-push in primary UI.
Prefer reusing Obsidian Git source-control features for general Git visibility, but keep curated publishing separate from full-Vault backup.

### D. Incremental discovery index
After remote readback, update a sanitized machine-readable index with relative path, title, note type, tags, created/updated time, short authored summary if present, commit SHA and blob SHA, publication status.
Only verified published files; stable IDs/deduplication; incremental updates; no full Vault scan per note; preserve fixed commit references for ChatGPT citations; optional later handoff to Knowledge Atlas, not a competing system.

### E. ChatGPT retrieval
Provide a stable index and procedure: ChatGPT reads latest index, queries it when asked about recent notes, then fetches selected Markdown and cites path + commit SHA. Never claim a Git push automatically notifies ChatGPT or changes current chat context.
No public webhook exposing private note content. No secrets in public repo.

## 6. MVP rollout

1. Read-only audit and plan: map Skills, scripts, plugins and sync chain.
2. Publisher contract: define one safe, idempotent local interface; synthetic tests.
3. Agent integration: wire both note Skills to call publisher after video-note completion.
4. Obsidian UI: reuse existing plugin where possible; add tiny ribbon/command/status companion only if required.
5. Incremental index: update after verified push.
6. End-to-end test: synthetic note through each Skill path, publish, verify remote readback/index, prove ChatGPT retrieval by path/commit.
7. Rollout: eligible authored video notes first; expand only after validation.
Prefer MVP; do not build a general synchronization platform.

## 7. Permissions and privacy

- Full local Vault remains private and authoritative.
- Public collaboration repository receives sanitized engineering docs only, never private note content.
- Private ob- shared branch receives only notes allowed by README and local allowlist.
- Never upload credentials, account IDs, personal records, private chats, raw logs, absolute paths or full third-party content.
- Do not rewrite main, delete history, force-push or bulk alter existing notes.
- No token in Skill text, plugin settings exposed to vault files, CLI arguments, logs or public commits.
- Preserve local modifications; use separate worktree/export copy.
- If current scripts cannot guarantee safety, propose a small isolated adapter and stop before deployment.

## 8. Deliverables

Create on this task branch:
1. .ai/tasks/OB-AGENT-SYNC-20261206-01/ECOSYSTEM-RESEARCH.md — plugin comparison, official API references, reuse/reject decision, mobile caveats.
2. .ai/tasks/OB-AGENT-SYNC-20261206-01/CURRENT-PIPELINE.md — actual Skills, sync mechanism, allowlist, redaction, cadence, locks, gaps; evidence and hashes.
3. .ai/tasks/OB-AGENT-SYNC-20261206-01/ARCHITECTURE.md — publisher contract, agent integration, Obsidian button/status UI, incremental index, ChatGPT retrieval, security boundary.
4. .ai/tasks/OB-AGENT-SYNC-20261206-01/IMPLEMENTATION-PLAN.md — minimal milestones, file changes, tests, rollout and rollback.
5. Optional synthetic proof-of-concept in a separate sandbox only.
6. .ai/tasks/OB-AGENT-SYNC-20261206-01/RECEIPT.md — environment/version, source inventory, commands, tests, fixed SHA, privacy review, blockers.

If safe implementation can be completed without touching live Vault/plugin config, propose a separate implementation task. Do not broaden this planning task silently.

## 9. Acceptance criteria

- AC-01: Both note Skills and actual post-save entrypoints identified.
- AC-02: Existing sync scripts, allowlist, redaction, cadence and locking traced from source.
- AC-03: Existing plugin and Obsidian API assessed; no redundant Git engine.
- AC-04: Full Vault backup separated from curated AI-readable share.
- AC-05: Shared publisher is idempotent, path-constrained, single-writer, privacy-filtered, remote-readback verified.
- AC-06: Failure distinguishes local save from remote publish and retries without duplicate commits.
- AC-07: UI includes ribbon/button, command palette, pending preview and status.
- AC-08: Incremental index contains fixed commit/blob references and only verified notes.
- AC-09: ChatGPT retrieval is on-demand, not misrepresented as automatic notification.
- AC-10: No live Vault, Skills, scripts, plugin config, private share branch or schedule changed in this task.
- AC-11: Deliverables read back from task branch with exact final SHA.
- AC-12: Codex records independent critique and recommendation.

## 10. Goal mode and upstream discussion

Use Goal mode to complete the full audit and plan. Do not wait for confirmation between ordinary in-scope steps.
Treat ChatGPT as an upstream technical colleague. Read the exact latest shared-branch README and relevant sync protocols. Challenge proposals where evidence supports a better design. Record disagreements and evidence in ARCHITECTURE.md or UPSTREAM-DISCUSSION.md.
Recommended model: Astra Ultra / High if available, because this crosses Windows sync scripts, Obsidian APIs, two Skills, Git privacy boundaries and idempotent publishing. If unavailable, record actual selection honestly.

## 11. Synchronization authorization

The user authorizes publication of this task on the AI-Hub task branch and read-only inspection of local environment for sanitized deliverables. This does NOT authorize changes to live Vault, Skills, sync scripts, Obsidian plugin settings, scheduled jobs, private share branch or GitHub credentials. Any implementation requiring those changes must be a separate scoped follow-up after upstream review.