---
task_id: AIHUB-COLLAB-STYLE-20261206-01
executor: codex
base_commit: 110586f0407e9c551c16cd90b460f44093063029
branch: task/AIHUB-COLLAB-STYLE-20261206-01
sync_mode: CHECKPOINT
status: SUBMITTED
result: PARTIAL
artifact_sha: 60fbbe6dfb39688d9a075755fdb4aa94b1e3fa19
receipt_sha: 72491bcfdc9982e30501f8e54fb688495dc74f50
remote_head_sha: 72491bcfdc9982e30501f8e54fb688495dc74f50
claimed_by: codex
claimed_at: 2026-12-06T15:20:07+08:00
updated_at: 2026-12-06T15:26:22+08:00
---
# TASK — Persist outcome-first, risk-based collaboration policy

- Task ID: AIHUB-COLLAB-STYLE-20261206-01
- Executor: Codex (local Windows AI-Hub / DSH environment)
- Upstream: ChatGPT; Codex is an independent technical colleague
- Branch: task/AIHUB-COLLAB-STYLE-20261206-01
- Mode: A/B documentation and protocol maintenance
- Recommended Codex model: GPT-5.6 Sol / Medium (bounded documentation work; use stronger reasoning only if source conflicts require it)
- Goal mode: yes, complete the scoped documentation update in one run.

## User decision

The user explicitly wants collaboration to prioritize direct, useful outcomes and convenience, with less excessive defensive review. Persist this in AI-Hub workflow/system prompt and project archive files.

Intended behavior:
- Solve the actual problem and deliver usable results first.
- Prefer reuse and MVP over unnecessary architecture/process.
- Use risk-based review: block only for material privacy exposure, data loss, irreversible actions, major resource consumption, permission expansion, or core functionality failure.
- Treat ordinary low-risk issues as notes/improvements, not repeated blockers.
- Avoid repetitive long reports and approval loops.
- Let Codex act as a technical peer: independently plan, challenge assumptions, adjust implementation within scope, and propose better alternatives.
- ChatGPT remains overall architecture/research and independent acceptance; user retains final decisions.
- Use Goal mode for bounded end-to-end tasks when helpful.
- Stop optimizing once the core goal works and remaining improvements have low marginal value.

This policy does NOT remove required privacy, data integrity, credential, authorization, irreversible-action, or evidence requirements.

## Already recorded on this task branch

The upstream has already added:
- .ai/DECISIONS.md: D-10 outcome-first/risk-based collaboration; D-11 Codex/ChatGPT peer collaboration.
- .ai/PROJECT.md: updated roles and a concise collaboration principles section.

Read and preserve these changes. Do not overwrite or reformat existing historical decisions.

## Work to complete locally

1. Locate the authoritative AI Workflow v1.1 documents and skill source:
   - 01-workflow-skills.md
   - 02-handoff-and-report.md
   - 03-project-state.md only if a concise reference is useful
   - 05-github-checkpoint.md only if a concise reference is useful
   - canonical github-checkpoint-sync/SKILL.md
   - corresponding AI-Hub shared copies/adapters.
2. Add a short operational policy to the authoritative workflow source, not just a standalone essay: outcome-first execution; risk-tiered review; autonomous in-scope implementation; Codex as peer collaborator; concise reports/evidence proportional to risk; stop-optimizing rule.
3. Update handoff/report instructions so tasks request only necessary evidence and avoid redundant deliverables. Keep explicit evidence for high-impact operations.
4. Update review instructions so low-risk non-blocking issues become recommendations; do not repeatedly block on cosmetic, speculative or easily reversible matters.
5. Preserve existing safety and evidence semantics: never claim unrun tests passed; distinguish PASS/PARTIAL/FAIL/BLOCKED/UNKNOWN; do not bypass privacy, credential, data-loss, irreversible-operation or explicit-authorization gates; no force-push, unauthorized publish, destructive changes or hidden permission expansion.
6. Update AI-Hub local copies/adapters only where they are true mirrors of the canonical source. Inspect and record provenance/hash first.
7. Keep wording concise. Integrate into existing sections rather than creating a new elaborate framework.
8. Run relevant consistency checks or compare source/copy hashes. No large test suite needed for documentation-only changes.

## Scope and permissions

- Authorized: documentation-only edits to relevant canonical workflow/skill files and their exact AI-Hub mirrors, plus this task branch .ai/PROJECT.md and .ai/DECISIONS.md.
- Preserve all unrelated local edits.
- Do not change runtime scripts, GitHub credentials, repository visibility, schedules, Obsidian data, or unrelated Skills.
- Do not merge main or force-push.
- If authoritative source is outside writable workspace or cannot be safely distinguished from a mirror, do not guess; update only confirmed AI-Hub copy and report the precise blocker.

## Deliverable

- Update existing canonical docs in place.
- Add concise .ai/tasks/AIHUB-COLLAB-STYLE-20261206-01/POLICY-CHANGE.md listing changed files, source/mirror relationships and operational rule.
- Update RECEIPT.md with actual hashes, diff summary, checks and sync status.
- Commit only explicit authorized paths on this task branch and read back remote files.
- No long review report required.

## Acceptance

- Policy appears in authoritative workflow source and relevant AI-Hub mirror(s), or exact blocker is recorded.
- Codex peer role is explicit; it can challenge upstream assumptions and adjust in-scope plans.
- Review intensity is proportional to impact; low-risk non-blockers do not hold delivery.
- Required safety and evidence gates remain intact.
- Existing unrelated protocol content is preserved.
- Remote readback and exact HEAD SHA are provided.

## Sync authorization

The user authorized this bounded documentation update through this task branch. No main merge, force-push, visibility change or unrelated modifications are authorized.