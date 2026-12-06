# TASK — Obsidian AI Share MVP: one publisher, two Skills, one desktop button

- Task ID: OB-SHARE-MVP-20261206-01
- Executor: Codex on the user's Windows Obsidian machine
- Upstream: ChatGPT
- Branch: task/OB-SHARE-MVP-20261206-01
- Knowledge source: private morerketoko/ob-, curated branch codex/obsidian-share
- Related design: OB-AGENT-SYNC-20261206-01
- Mode: Goal; recommended Astra Ultra / High if available (record actual model honestly).

## Goal

Deliver the smallest useful end-to-end Obsidian-to-AI-Hub publishing workflow. Prioritize convenience and fast practical use. Reuse the existing publisher and Obsidian Git; do not build a new Git engine or broad sync platform.

Desired user experience:
1. Codex and Doubao/DSH video-note Skills save a validated note, then immediately call one shared publisher.
2. Publisher applies existing allowlist/privacy rules, pushes only that note to the curated AI-readable branch, verifies remote content, and returns a clear receipt.
3. Obsidian desktop offers one ribbon/command action to publish pending eligible notes, shows count/status and rejection reasons.
4. ChatGPT can discover new notes from a small incremental index and fetch the exact Markdown at a pinned commit.

## Key known facts

- Both Skills reportedly call the same local obsidian-share-publisher.py CLI after note validation; verify current source and retain the shared entrypoint.
- Existing publisher has useful path/category/privacy filters, separate export checkout, writer lock and remote ref check; weaknesses include no durable job ledger, incomplete remote blob verification, no incremental index, and uncertain periodic trigger evidence.
- Obsidian Git 2.43.0 is installed and manages the full Vault repository. Upstream 2.44.0 has Source Control/History/Diff and scheduled Git sync. Keep its role distinct from curated publication.
- Full Vault backup and curated share are different branches/checkouts in the SAME private GitHub repository. GitHub permissions are repository-wide, not branch-specific. This is a privacy boundary defect for any connected reader who can access that repository.
- The existing shared branch README allows only authored/sanitized Markdown and read-only consumers. Do not publish private data.

## Execution strategy — keep it simple

### Step 1: Fix the privacy boundary first, with minimum disruption
- Do not modify/delete/force-push the existing ob- repository or its history.
- Prepare a new dedicated private repository proposal for curated AI-readable notes only (suggested name: ob-ai-share; verify name availability, do not create or change permissions without explicit user approval).
- Produce a concise migration checklist: initial reviewed export snapshot only, no old full-Vault history, read-only ChatGPT connector identity, least-privilege publisher writer, and positive/negative access tests.
- Until the new repo is authorized and connected, keep remote publishing in dry-run or existing safe local queue; do not claim the current same-repo branch is isolated.

### Step 2: Build the minimal shared publisher improvement
- Reuse obsidian-share-publisher.py; do not rewrite existing filters unless a concrete bug is found.
- Add a small durable SQLite job ledger and stable note ID/idempotency key.
- Required states: LOCAL_SAVED, REMOTE_PENDING, PUSHED_AWAITING_VERIFY, VERIFIED_INDEX_PENDING, PUBLISHED, REJECTED, NEEDS_REVIEW.
- Accept only a relative Markdown path inside the configured Vault; reject traversal, absolute paths, symlinks/reparse points, hardlinks and unapproved locations.
- Stage only the target note and index metadata in the isolated export worktree. Never use git add .
- Verify the exact target file bytes/blob at the remote commit before marking verified. A local commit or push exit code alone is not success.
- On failure, keep local note and pending job; retry idempotently. Do not duplicate commits or lose the job after process restart.
- Keep GitHub credentials in the existing local credential store; never in Skill files, Obsidian settings, command arguments, notes or logs.

### Step 3: Integrate both Skills
- Confirm the two existing Skill entrypoints and add the same publisher call immediately after note save + validation.
- If publisher unavailable/fails: return LOCAL_SAVED_REMOTE_PENDING with reason; do not report uploaded.
- Support explicit local-only note mode.
- Do not change note generation logic or rewrite existing notes unnecessarily.
- Verify Codex path locally. For Doubao/DSH, verify the actual installed Skill copy or provide a precise deployment step; do not claim it is integrated without evidence.

### Step 4: Obsidian desktop button
- Prefer a tiny desktop-only companion plugin using Obsidian ribbon icon, command palette and status bar APIs.
- Commands: Publish pending AI notes; optionally Publish current note.
- Show eligible/pending/rejected preview and last verified time/count.
- Invoke a fixed local publisher CLI with structured stdin/argument array, shell disabled, bounded timeout/output. No arbitrary command from note text or plugin settings.
- Keep Obsidian Git for its existing Git UI/backup role. Do not configure it to push full Vault contents into the curated share repository.
- Build and test in a disposable test Vault first; do not install/enable in the live Vault in this task.

### Step 5: Incremental index
- Start with one small deterministic JSON index, not a database service or vector store.
- Include only remotely verified notes: stable note ID, relative path, sanitized title, note type, allowed tags, verified time, note commit SHA and blob SHA; optional authored summary only if safe.
- Publish note first and verify it; then update index in a separate idempotent commit. If index push fails, keep VERIFIED_INDEX_PENDING and retry index only.
- ChatGPT reads index on demand, then fetches selected note at its pinned commit. Do not imply Git push automatically notifies the current chat.

## Scope and permissions

- This task may inspect the local Vault/Skills/scripts/plugin settings read-only and create isolated code/tests in a dedicated task worktree.
- Do not edit live Vault notes, live Skills, publisher script, Obsidian plugin config, scheduled tasks, Git remotes, private ob- repo, or credentials.
- Do not create a new GitHub repository, change repository visibility/permissions, connect identities, migrate/delete history, or publish any private note without separate explicit approval.
- Do not install/enable plugins in the live Vault. An isolated test Vault is allowed.
- Public AI-Hub task branch contains engineering docs and synthetic test data only.
- Preserve user modifications; no destructive cleanup, force push, history rewrite or main changes.

## Deliverables

1. A minimal implementation-ready change set or isolated MVP prototype for publisher ledger, idempotent note publish, exact remote verification, index update and desktop companion UI.
2. Tests using synthetic notes and a local bare Git remote; if a GitHub test repository is needed, request approval before creating it.
3. A short migration/permission checklist for the new private curated-share repository.
4. A precise list of live files/configs that would need changing in the later rollout, without changing them now.
5. RECEIPT.md with commands, test results, exact commit SHA, limitations and next single rollout action.

## Acceptance

- One note from each Skill path can be represented in an end-to-end synthetic test and produces one idempotent publication job.
- Failure/retry never claims remote success without exact remote readback.
- Index only references verified note blobs and can recover after interruption.
- Obsidian test plugin exposes a working ribbon/command/status UI in a disposable Vault.
- Full Vault backup is never pushed to curated share.
- Same-repository branch privacy limitation is clearly handled; no live publication to the current shared branch is represented as securely isolated.
- No live Vault/Skill/plugin/remote/credential/schedule change occurs in this task.
- Keep docs concise; avoid redundant audits and excessive report layers.

## Upstream collaboration

Codex should make pragmatic engineering decisions and may disagree with ChatGPT's design when evidence supports a simpler solution. Record only consequential decisions and blockers. Do not generate a long discussion document unless an actual design disagreement requires it.

## Sync authorization

The user authorized this scoped task branch and isolated implementation/prototype work. No authorization is granted for creating repositories, changing GitHub permissions, migrating history, modifying live Vault/Skills/plugins/schedules, or publishing private notes.