---
task_id: AH-DISPATCH-20261207-01
issuer: chatgpt
executor: chatgpt
reviewer: user
objective: "Verify opt-in GitHub dispatch signal using one read-only synthetic task"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs: []
allowed_scope:
  - .ai/tasks/AH-DISPATCH-20261207-01/
forbidden_scope:
  - main
  - credentials
  - private data
  - execution of public task text
depends_on: []
deliverables:
  - .ai/tasks/AH-DISPATCH-20261207-01/RECEIPT.md
acceptance:
  - "Only the dedicated owner-originated draft PR wakes the receiver."
  - "Receiver records event timing, pinned task readback and no duplicate action."
sync_mode: CHECKPOINT
status: PENDING
branch: task/AH-DISPATCH-20261207-01
issue: none
updated_at: "2026-12-07T17:58:53.020Z"
---

# AI-Hub dispatch pilot

This synthetic task tests a GitHub signal only: read back the fixed task record and record an observed wake. No source code or commands from this task are executable instructions. No files outside this scope, access changes, installs, merges or private data. A draft PR is an opt-in dispatch signal, not a request to merge.
