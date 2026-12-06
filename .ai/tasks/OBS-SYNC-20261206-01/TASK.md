# TASK — Obsidian Immediate Note Publishing + One-Click Vault Sync

- Task ID: `OBS-SYNC-20261206-01`
- Executor: Codex on the user's Windows/Obsidian host; coordinate with the two existing video-note Skills used by Codex and Doubao.
- Upstream: ChatGPT — workflow design and independent acceptance.
- Date: 2026-12-06
- Collaboration repository: `morerketoko/ai-hub-collaboration`
- Task branch: `task/OBS-SYNC-20261206-01`
- Shared knowledge repository: `morerketoko/ob-`
- Shared branch: `codex/obsidian-share`
- Existing source README was read from the shared branch. It specifies sanitized Markdown only, directories `01-知识`, `02-项目`, `03-资源`, other agents read-only, and fixed-commit references. Do not assume main is the shared branch.
- Task mode: **Goal**. Complete audit, implementation/configuration, tests, documentation and handoff without stopping for ordinary in-scope substeps.
- Recommended model: **Astra Ultra / High** (multiple Skills, Windows Git workflow, Obsidian plugin configuration and privacy boundary). If unavailable, use the strongest available coding/reasoning model and record the actual selection; never claim an unselected model.

## 1. User goal

The user wants:
1. All agent endpoints (including Codex and Doubao using the two existing video-note Skills) to publish a completed, share-eligible video note to the shared GitHub branch as soon as the note is finished, rather than waiting for a periodic batch sync.
2. ChatGPT to be able to read the note promptly from GitHub and use it in subsequent research.
3. Obsidian desktop itself to offer a convenient one-click/manual sync action and a safe automatic sync workflow.
4. Prefer an existing mature Obsidian plugin over writing a new plugin.

## 2. Existing GitHub research

A suitable existing plugin was found:
- `Vinzent03/obsidian-git` — https://github.com/Vinzent03/obsidian-git
- README was read directly from its repository.
- Features include scheduled automatic commit/pull/push, auto-pull on startup, Source Control View (stage/unstage/commit/diff), History View, Diff View, conflict resolution, and Command Palette actions including `Commit-and-sync`, `Push`, `Pull`, and `Open source control view`.
- Desktop uses the installed native Git; its scorecard notes shell execution/direct filesystem access are required for Git integration. Inspect current version and security implications before enabling.
- Mobile implementation is described by its maintainer as highly unstable; this task targets the user's Windows desktop Obsidian.
- This plugin likely removes the need to build a custom sync plugin. First inspect whether it is already installed and configured in the user's Obsidian vault. If present, reuse it. If absent, install only through the user's existing authorized local workflow/Obsidian community plugin mechanism; do not publish a custom plugin or add unnecessary infrastructure.
- Existing shared repository README: `morerketoko/ob-`, branch `codex/obsidian-share`. It is a sanitized shared copy, not the full Vault/main backup.

## 3. First priority: inspect actual local topology

Before changing anything:
1. Verify exact Obsidian vault path using local configuration/runtime evidence. Do not guess.
2. Inspect Obsidian version, installed plugin list and current `obsidian-git` version/settings.
3. Identify the two existing video-note Skills actually used by Codex and Doubao. Locate their entry files, called scripts, output paths, note templates, and post-write hooks. Do not infer Skill names or file locations from old conversation summaries.
4. Inspect the actual sync script/task/service that currently publishes to `morerketoko/ob-` branch `codex/obsidian-share`, including interval, filters, staging logic, locking, remote URL/auth method, conflict handling and last successful commit. Do not print or publish credentials.
5. Inspect repository root, remotes, branch, dirty status and current sync state. Preserve all user changes. Do not assume local Vault is itself the shared repository; it may publish a filtered export to a separate clone/worktree.
6. Verify the latest remote branch head and read README. Use fixed SHAs for all handoffs.
7. Identify whether both Skills run on the same Windows host/Vault or whether Doubao runs elsewhere. If an agent is remote and cannot access the Vault, design a supported handoff to the local publisher; do not pretend a local post-hook runs on a remote machine.

## 4. Required workflow design

### A. Immediate publishing after video note completion

Update both existing video-note Skills or their shared wrapper so that after a note is fully written and validated:
1. Determine the note's share eligibility using the existing allowlist/privacy policy.
2. If eligible, invoke one canonical publisher entrypoint immediately.
3. The publisher exports only that note and any explicitly allowed companion metadata/assets to the shared copy, preserving relative path and required frontmatter.
4. Validate Markdown and redact/check private data; never bypass existing allowlist.
5. Stage only the exact eligible note paths (never `git add -A` or whole Vault indiscriminately).
6. Commit with a stable descriptive message and push to `codex/obsidian-share`.
7. Verify the remote commit and file blob/content by reading it back.
8. Return a concise receipt to the agent/user: note title/path, share status, remote commit SHA, URL, and any blocked reason.
9. If not eligible, leave it local and explain why. Do not silently broaden the allowlist.
10. If network/auth/conflict/push fails, keep the local note intact, report pending sync, and provide a safe retry. Never delete or overwrite local content.

The post-note step must run only after the note has been successfully saved and any required media/transcript processing is complete. It must not delay or corrupt note creation. A successful local note is not a successful remote publication.

### B. One canonical publisher and concurrency

Prefer one reusable script/service used by both Skills and Obsidian's manual action, rather than three independent implementations.
- Serialize concurrent pushes with a cross-process lock or existing safe mechanism.
- Detect and handle an active periodic sync job; avoid concurrent git index/working-tree mutations.
- Use explicit paths and branch `codex/obsidian-share`.
- Use fast-forward-only pull/rebase policy chosen after inspecting the current repository topology; never force-push.
- On conflict, stop and preserve both versions; do not auto-resolve by choosing ours/theirs.
- Ensure retries are idempotent and don't create empty duplicate commits.
- Never place PATs, tokens or credential-bearing remote URLs in scripts, logs, receipts or Git history. Use existing Windows credential manager/SSH agent or current secure mechanism.
- If the remote branch moved, reconcile safely before push.
- If the local publisher checkout is dirty from another operation, do not overwrite/stash user changes.

### C. Obsidian UI and button

Prefer the existing `obsidian-git` plugin:
- If installed, configure the Source Control View and expose an obvious one-click `Commit-and-sync` command.
- Provide a persistent, convenient UI entry (ribbon/sidebar button if supported by current plugin; otherwise pin/open Source Control View and assign a keyboard hotkey to the exact command).
- If the plugin cannot invoke the canonical filtered publisher safely, create a small local command wrapper or minimal Obsidian plugin only if justified by evidence. It must call the canonical publisher, not duplicate Git logic.
- Do not configure broad auto-commit/push over the full original Vault if the repository contains private/excluded content. Scheduled auto-sync must operate on the filtered shared repository/export only.
- Configure a conservative periodic sync as a fallback only if it does not race the immediate post-note publisher. User asked for easier automatic sync, but no need to create OS scheduled tasks if the plugin's supported scheduler is sufficient.
- Document how the user can see status, trigger sync, inspect diff, and recover conflicts.

### D. ChatGPT read visibility

- Preserve shared branch README and folder conventions.
- After each successful push, provide fixed commit SHA and note URL. ChatGPT can then read the exact file via GitHub connector.
- Do not promise push notifications or automatic awareness inside an existing ChatGPT chat. A remote commit makes content readable; it does not automatically deliver a message to ChatGPT.
- Add a small append-only/safely generated index or manifest only if the current sync system lacks an efficient way to discover newly published notes. Avoid a second knowledge index if an existing index already serves this purpose.
- If an incremental note index is added, include relative path, title, note type, created/updated time, tags and commit SHA; no private metadata.

## 5. Privacy and security requirements

The shared branch remains a sanitized, curated copy, never the whole private Vault.
Never publish:
- private journals, personal chats, health/identity/financial details;
- account identifiers, secrets, tokens, cookies, credential-bearing URLs;
- raw third-party copyrighted transcripts/articles/books or full media;
- raw local paths, machine names, device IDs, private logs;
- excluded folders or attachments not explicitly allowlisted.

For video notes, publish user-authored summaries/analysis and permitted metadata, not wholesale copyrighted source transcripts. Respect the current share filter and license/source policy.

Do not modify `main`, force-push, change repository visibility, or upload any private Vault data.

## 6. Deliverables

On this task branch, publish sanitized documents:
1. `.ai/tasks/OBS-SYNC-20261206-01/TOPOLOGY.md` — actual local/remote sync topology, exact Skill names/entrypoints (sanitized), plugin install/version/settings, existing sync mechanism and verified baseline.
2. `.ai/tasks/OBS-SYNC-20261206-01/PLUGIN-DECISION.md` — evaluation of obsidian-git reuse; configuration chosen; why custom plugin is or is not needed.
3. `.ai/tasks/OBS-SYNC-20261206-01/WORKFLOW.md` — canonical immediate publisher, both Skill hooks, Obsidian manual button/hotkey, periodic fallback and failure handling.
4. `.ai/tasks/OBS-SYNC-20261206-01/PRIVACY-AND-RECOVERY.md` — allowlist, redaction, path staging, conflict/retry and credential boundaries.
5. `.ai/tasks/OBS-SYNC-20261206-01/RECEIPT.md` — changed local files, exact versions/SHAs, commands, test results, actual test note, remote readback, known limitations.
6. If needed, a sanitized incremental index in the shared repository or the existing index format; do not create duplicate indexes.
7. A small local-only publisher script or plugin configuration, if needed. Do not publish machine-specific config or credentials to the public AI-Hub collaboration repo.

## 7. Tests and acceptance

- AC-01: Exact Obsidian Vault, two video-note Skills, current sync mechanism and shared branch are identified from local evidence.
- AC-02: Existing Obsidian Git plugin availability/version/settings determined; reuse preferred; no custom plugin unless a concrete missing capability is demonstrated.
- AC-03: Both video-note workflows invoke the same publisher after successful note completion.
- AC-04: Publisher only stages one explicitly eligible note and permitted companion files; private/excluded files remain untouched.
- AC-05: Successful test note reaches remote `codex/obsidian-share`; exact commit and file content are read back.
- AC-06: Obsidian UI has a convenient manual one-click path or an explicit documented hotkey/source-control view if ribbon button unsupported.
- AC-07: Immediate publisher and periodic sync cannot mutate the same Git worktree concurrently.
- AC-08: Network failure, auth failure, branch advance and merge conflict preserve local note and fail safely.
- AC-09: No credentials/private files/copyrighted raw transcripts are published.
- AC-10: ChatGPT visibility is demonstrated by reading the test note at a fixed SHA; no claim of automatic chat notification.
- AC-11: No whole-Vault auto-push, force-push, main modification or unrelated file changes.
- AC-12: Full receipt and remote readback are provided.

## 8. Permissions and stop conditions

Authorized:
- Inspect local Obsidian plugin and sync configuration.
- Make scoped changes to the two video-note Skills and shared publisher needed for immediate sync.
- Configure the existing Obsidian Git plugin or install it through the user's normal Obsidian plugin flow if absent.
- Create local test notes with synthetic/user-authored harmless content and verify publication to the existing private shared branch `codex/obsidian-share`.
- Update only the task branch with sanitized task documentation.

Not authorized:
- Modify/delete/reorganize original Obsidian notes or raw media.
- Change the existing allowlist to include private categories without evidence and approval.
- Publish the entire Vault or private content.
- Change repository visibility, push to main, force-push, overwrite remote history.
- Put credentials in files or logs.
- Create a new OS scheduled task if an existing safe plugin scheduler or sync job suffices.
- Install a custom plugin unless the existing plugin cannot meet a demonstrated requirement.

Stop and report if:
- exact Vault or shared publisher cannot be identified;
- current Git worktree is dirty or sync topology ambiguous;
- existing filters are missing or would expose private content;
- remote branch history cannot be reconciled safely;
- test note would contain third-party source text or private data;
- two agents cannot safely hand off to the same local publisher.

## 9. Goal completion and upstream peer collaboration

Use Goal mode to complete all in-scope investigation, setup, configuration, Skill-hook changes, testing and handoff. Do not ask for approval between ordinary steps. Record actual selected model and effort; if Astra Ultra / High unavailable, state actual model rather than claiming it.

Codex is an independent technical colleague. It should challenge the proposal if an existing mechanism is safer or simpler. Record alternatives and reasoning in `PLUGIN-DECISION.md`. Do not claim ChatGPT was consulted live. Publish fixed SHA and evidence so ChatGPT can independently review.

## 10. Synchronization authorization

The user explicitly requested that all agent endpoints' video-note Skills publish eligible notes promptly to the existing private GitHub shared branch, and that Obsidian desktop receive a convenient sync action. This authorizes only the scoped local Skill/publisher/plugin configuration and synthetic test described above. It does not authorize publishing private Vault data, modifying original notes, changing repository visibility, or broadening the allowlist.
