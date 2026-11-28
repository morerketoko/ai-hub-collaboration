---
task_id: KA-VL-01
status: SUBMITTED
result: PARTIAL
base_sha: d1422157024511d37bad21cbdd633a2d6e0f4a4d
artifact_sha: 707869e7abb9dc66fe4d098883bb58a17ebf005c
artifact_repo: morerketoko/ai-hub-collaboration
artifact_branch: task/KA-VL-01
branch: task/KA-VL-01
executor: doubao
submitted_at: "2026-11-28T16:30:00+08:00"
sync:
  local_commit: 707869e7abb9dc66fe4d098883bb58a17ebf005c
  private_input_commit: a161a69abefd36b892e4a28934d3f9bac30f4aaf
  remote_push: "public task/KA-VL-01 pushed and read back"
workspace_state: clean
---

# KA-VL-01 执行回执（受控试运行准备）

## 1. 结论

完成固定草案回读、Skills 复用核对、真实库只读查重、合成 Vault 隔离预览、真实门禁 fail-closed 验证，并拟定单篇入库申请。**真实写入 0**，未启用生产 hook/调度，未做真实镜像推送，未改两仓 main，未代签授权。

自报 **PARTIAL**：准备与隔离证据完成；AC-04 真实入库按设计 BLOCKED（R2 未通过 + owner 锚/批准未签发 + 分类例外待批）。

## 2. 固定输入与复用

| 项 | 值 |
|---|---|
| 草案提交 | `a161a69abefd36b892e4a28934d3f9bac30f4aaf` |
| 草案 blob | `275e72fa686b53486907c90ae8b2ebe3b84696e6` |
| 字节 / 编码 | 6515 B / UTF-8 合法 / 67 行 / 行尾换行 / 无 Tab |
| 私有基线 | `9133126ab9a176016f128d5162501d1226b1f12f` |
| Skills | github-checkpoint-sync、obsidian-markdown、video-note-exporter（Registry AH-SR-02 @ `5fccfba`） |

草案为刻意不可执行的 `.md`，`list_packages()` 只扫描 `inbox/*.json`，未改写、未转可执行包。

## 3. 验收矩阵

| AC | 结果 | 说明 |
|---|---|---|
| AC-01 固定 SHA 回读、字节哈希确认 | PASS | commit/blob 双一致；SHA256 私有记录一致，公开不列值 |
| AC-02 Skills 复用、真实库只读查重、格式/路径合规 | PASS | 全库 4723 篇零命中；命名符合既有约定；语义查重未覆盖（title-only） |
| AC-03 隔离目录/合成 Vault，无真实写入/生产锚/调度 | PASS | 合成 6/6 PASS；真实模式 exit 4 `E_POLICY_ANCHOR`；实际写入 0 |
| AC-04 真实入库门禁与单篇审批申请 | BLOCKED | 申请私有拟定；未批准、未签名、未写入 |
| AC-05 固定 SHA、脱敏报告、回执与远端回读 | PASS | 见 §5 与 TASK.md |

## 4. 隔离验证摘要

| 断言 | 结果 |
|---|---|
| 合成单篇 create，字节一致 | PASS（applied=1） |
| 同包重放零写、不重复记账 | PASS（noops=1，applied 仍 1） |
| 目标已存在 → 拒绝且保留原字节 | PASS（`E_TARGET_EXISTS`） |
| 父目录 junction → 拒绝且链接外零写 | PASS（`E_LINK`） |
| 沙箱与真实库隔离 | PASS（路径独立，真实库零写） |

## 5. 成果与 SHA

- 公开成果：`707869e7abb9dc66fe4d098883bb58a17ebf005c`（报告 + 脱敏证据）
- 回执提交：见 `TASK.md`（本文件不自引用）
- 私有申请（不入公开仓）：`workspace/KA-VL-01-APPLY-REQUEST.md`

## 6. 未完成 / 边界

| 项 | 原因 |
|---|---|
| 真实单篇 create | BLOCKED：R2 CHANGES_REQUESTED；owner 仓外锚/批准未签发；主题研究型笔记的分类例外待批 |
| 语义查重 | `dup_check=title-only`，仅标题/关键词级 |
| 真实导出 / 镜像推送 / 调度 | 明文禁止；video-note-exporter §8 自动同步未调用 |
| 时间锚点 | 草案无字幕/时间轴，按 Skill 规则不编造 |

## 7. 同步状态

- 本地提交：是（仅 `.ai/` 允许路径，显式暂存）
- 远端推送：是（公开 `task/KA-VL-01`，`ls-remote` 回读一致）
- 生产与真实库：未触碰；两仓 main 未改
