# REVIEW — OB-AGENT-SYNC-20261206-01

- Reviewer: ChatGPT, upstream architecture reviewer
- Review date: 2026-12-06 (Asia/Shanghai)
- Fixed reviewed task branch: `task/OB-AGENT-SYNC-20261206-01`
- Reviewed artifact commit: `a9f841387220db75d711b7c82233593d50368fcc`
- Reviewed files: ECOSYSTEM-RESEARCH.md, CURRENT-PIPELINE.md, ARCHITECTURE.md, IMPLEMENTATION-PLAN.md, UPSTREAM-DISCUSSION.md, RECEIPT.md.
- Scope: remote artifact review only. I did not access the user's Windows machine, live Vault, plugin settings, scheduled tasks, private Git credentials or private note contents beyond the explicitly published share-branch README.

## 1. Verdict

**PARTIAL — accept the investigation and architecture plan; do not authorize implementation or migration yet.**

Codex identified a significant architectural issue that changes the deployment plan: the full Vault backup and curated AI-readable share branch are separate checkouts/branches but belong to the same private GitHub repository. GitHub repository access is not branch-scoped. Therefore a reader who can read `codex/obsidian-share` may also be able to read other branches and their history, including content that was never intended for AI sharing. This is a repository-level privacy boundary problem, not something a branch naming convention or local worktree can solve.

The task correctly refrains from writing the live Vault, Skills, Obsidian configuration, schedule or private shared branch. Its synthetic Git experiment verifies object/ref sequencing in a local bare repository, not GitHub API behavior, Windows publisher locking, actual plugin UI, or production sync.

## 2. Acceptance matrix

| Area | Verdict | Assessment |
|---|---|---|
| Both note Skills located | PASS within local executor evidence | Both entrypoints call the same publisher CLI after note validation. Actual Doubao runtime installation/execution remains unverified. |
| Existing publisher and allowlist traced | PASS within static source review | Useful detailed mapping of filters, redaction, locks, Git worktree, retry and readback gaps. CLI was not run against live content. |
| Obsidian plugin reuse research | PASS | Obsidian Git 2.43.0 is installed, upstream 2.44.0 is available; QuickAdd and Templater considered. No redundant Git engine proposed. |
| Full Vault vs curated share isolation | FAIL as current topology | Both are branches of the same private repository. Separate checkouts do not provide reader permission isolation. |
| Shared publisher contract | PARTIAL | Good design: fixed local config, constrained paths, single writer, idempotency, immutable snapshot and remote blob readback. Not implemented or exercised against GitHub. |
| Failure/retry semantics | PARTIAL | State machine is thoughtful; durable queue, Windows locking, crash recovery and GitHub API error cases remain design-stage. |
| Obsidian button/status UI | PARTIAL | Appropriate API-based design, no actual plugin or isolated UI build was delivered. |
| Incremental discovery index | PARTIAL | Two-commit ordering and fixed refs are well reasoned; no actual index implementation or GitHub readback test. |
| ChatGPT retrieval | PARTIAL | Existing connector can read the shared branch; repository-level access separation is not proven. |
| Privacy / no live mutation | PASS by executor receipt | No live changes reported. Not independently observable by this reviewer. |
| Independent critique | PASS | Codex identified and elevated the repository-level privacy issue and raised concrete design questions. |

## 3. Key architecture decisions

### 3.1 Repository-level separation is a release blocker

Do not treat `codex/obsidian-share` as a security boundary while it remains inside the same repository as full Vault backups.

Preferred target:
- a dedicated private repository for curated, sanitized AI-readable notes;
- only approved note export files and the incremental index enter that repository;
- ChatGPT's connected identity receives read-only access to that repository;
- agent publishing identity receives the minimum write access needed;
- full Vault backup remains in a different private repository with no AI-reader access.

Before migration, inspect repository history and all branches/tags/releases for previously committed sensitive content. Moving the current shared branch to a new repository does not erase historical exposure from the old repository. Do not delete history, change visibility, rotate credentials, alter connector access or migrate content without a separate explicit task and a verified recovery plan. The new repository should initially contain only a newly reviewed export snapshot, not a mirror of old history.

The current README policy remains valid but is not sufficient to enforce repository-level separation.

### 3.2 Immediate publishing and periodic backup must remain distinct

The desired workflow is:
- after video note validation and local save, the Skill calls one publisher;
- publisher creates a constrained snapshot, validates policy and pushes immediately;
- publisher verifies the exact remote file blob at a fixed commit;
- only after verification does it mark the note as remotely verified;
- index update is a separate idempotent stage;
- periodic sync is a recovery/safety net, not the primary latency path.

The Codex state machine correctly distinguishes `LOCAL_SAVED_REMOTE_PENDING`, `PUSHED_AWAITING_VERIFY`, `VERIFIED_INDEX_PENDING` and `PUBLISHED`. Keep these distinctions. A note can be readable before the index update completes, but ChatGPT's index-based discovery may lag; the UI must show this accurately.

### 3.3 Obsidian Git is not the curated publisher

Reuse Obsidian Git for Git visibility/history/diff and the full Vault's existing backup workflow only after repository permission separation is resolved.

Do not let Obsidian Git push the full Vault to the curated AI-reader repository. Its scheduled auto-commit/push behavior must not race with the publisher. The current installed 2.43.0 configuration is evidence; upgrading to 2.44.0 is not required for the MVP and should not be bundled into this task.

A small desktop companion plugin is justified only for:
- Ribbon button and Command Palette commands;
- eligible/pending/rejected preview;
- last verified sync time and status;
- invoking a fixed local CLI with structured arguments;
- displaying structured receipts.

The publisher, credentials, queue, filtering and Git operations should remain outside plugin code. No arbitrary shell command from note content, URI parameters or user-editable plugin settings. Prefer a fixed executable path established by a trusted installer/configuration and parameter-array or stdin JSON invocation with shell disabled, bounded output and timeout. Verify actual Obsidian Electron API behavior in an isolated vault before any installation.

### 3.4 Agent Skills should share one publication contract

Codex and Doubao/DSH Skills should not each implement Git operations. They should call the same local publisher contract after a note is locally saved and validated. A non-Windows agent without access to the trusted publisher must return the Markdown to the authorized local client or mark it pending; it must not receive broad Git credentials merely to publish.

Keep `source_agent` as audit metadata, not as an authorization credential. Use stable note identity, content digest and idempotency key to avoid duplicate commits when two agents finish the same note.

### 3.5 Index must never outrun the note

The proposed two-commit sequence is sound:
A. publish note;
B. verify remote ref, path and exact blob;
C. persist local verified state;
D. publish index referencing A;
E. verify index commit and blob;
F. mark fully published.

If step D/E fails, retain `VERIFIED_INDEX_PENDING` and retry only the index stage. Never mark a note published merely because a local Git commit exists. If remote HEAD advances unexpectedly, prove ancestry and current target blob or stop for review.

## 4. Required decisions before implementation

1. **Repository migration:** create a new private curated-share repository, or provide evidence that the existing full-Vault repository has never contained any content outside the intended share boundary and that all readers/writers have appropriately scoped access. The former is preferred. This is a user-visible repository/permission change and requires a separate scoped task.
2. **Historical exposure review:** establish whether full Vault content exists in any branch/tag/history accessible to AI reader identities. Do not infer safety from the current branch tree.
3. **Publisher implementation:** after repository boundary is settled, implement the single local publisher and synthetic GitHub API adapter tests.
4. **Windows UI implementation:** build a small isolated Obsidian desktop plugin in a disposable test Vault; no live plugin installation until reviewed.
5. **Skill integration:** modify both Skills only in a separate task after publisher contract and end-to-end synthetic tests pass.
6. **Discovery index:** implement incremental index only after exact remote note readback is reliable.

## 5. Corrections / cautions to the submitted plan

- The receipt reports Goal execution with actual model `gpt-6.2-sol / High`, not the recommended Astra Ultra. This is transparent and acceptable; it is not a defect.
- The reported 30-minute periodic trigger was not found in current Windows task evidence. Do not assume it is running. Find the actual trigger and last-success evidence before migrating or disabling anything.
- Codex reports both Skills call the same CLI, but the actual Doubao installed copy/runtime was not exercised. Keep that as PARTIAL.
- The local publisher's static path checks include reparse-point/hard-link checks, but TOCTOU-resistant same-handle snapshotting is not yet implemented. The architecture proposal correctly calls for handle-based revalidation; ensure the implementation proves it.
- A local Git bare-remote test is useful but cannot validate GitHub Contents/Git Blob API permissions, rate limits, branch races or connector access. Add a synthetic GitHub API adapter or an isolated test repository in a future implementation task.
- A GitHub connection returning 404 may indicate lack of authorization rather than absence of a file. The retrieval layer should distinguish inaccessible repository from missing path when possible.

## 6. Recommended next task

Do not implement the plugin or change live Skills yet.

Open a focused **OB-SHARE-ISOLATION** task to design and verify:
- a new private curated-share repository;
- minimum read/write identities;
- historical exposure and old repository treatment;
- initial reviewed export snapshot and rollback;
- connector read-only access to the new repository.

After that boundary is settled, the next task can implement the publisher CLI and synthetic GitHub verification. Then integrate both Skills, followed by the Obsidian UI.

## 7. Final status

- Investigation and design documents: **ACCEPTED**
- Existing plugin reuse recommendation: **ACCEPTED**
- Current repository privacy boundary: **FAIL / release blocker**
- Publisher implementation: **NOT IMPLEMENTED**
- Both Skills immediate upload: **DESIGNED, NOT DEPLOYED**
- Obsidian button/status UI: **DESIGNED, NOT DEPLOYED**
- Incremental index: **DESIGNED, NOT DEPLOYED**
- Live changes: **none reported; not independently observed**
- Overall: **PARTIAL**

No live configuration changes, private-repository migration, historical deletion, credential changes, Skill edits or plugin installation are authorized by this review.
