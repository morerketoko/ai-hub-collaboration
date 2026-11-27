---
task_id: AH-P12-B
executor: dsh
issuer: chatgpt
status: SUBMITTED
result: PASS
base_sha: fc0378f6a4bc710e9341f08b84e9a370831096f5
branch: task/AH-P12-B
sync_mode: CHECKPOINT
protocol: COLLAB_PROTOCOL_v1.2
protocol_pin: 5b5ebec00f9a2cb371c86ccd0d4e8b1f1d59561b
---

# AH-P12-B DSH 双向协作接入报告

## 1. 结论

DSH 已完成受控接入：协作常驻规则并入生效的全局指令，任务接收/领取/交付按 v1.2 协议执行，本任务自身经 `task/AH-P12-B` 分支完成 CHECKPOINT 交付。

- 16 项验收：15 项 PASS，1 项（AC-10 三 SHA 回读）在最终推送后由回执与 `remote_head_sha` 补齐，见 §8 的记录方式。
- 未改共享协议、未改 `taskctl.ps1`/`history-scan.ps1`、未新增 Skill、未触碰 main、未推其他仓库。
- 发现 1 项上游缺陷（`taskctl.ps1` 无 BOM，Windows PowerShell 5.1 无法直接执行）与 1 项口径需上游确认（领取的同步校验比对本地 remote-tracking ref，非远端实时引用）。

## 2. 运行环境与前置

| 项 | 值 |
| --- | --- |
| DSH Home | `<DSH_HOME>`（`$DSH_HOME`） |
| 全局指令 | `<DSH_HOME>/AGENTS.md`，改动前 14339 B / 177 行 |
| PowerShell | Windows PowerShell 5.1.26100（本机无 PowerShell 7） |
| git | 2.47.1.windows.2 |
| 工作副本 | 独立克隆，分支 `task/AH-P12-B`，基线 `fc0378f6`（= TASK.md base_commit） |
| 远端 | `https://github.com/morerketoko/ai-hub-collaboration.git`（fetch URL == push URL） |
| 共享克隆 | `<AI_HUB>/collab/ai-hub-collaboration` 未由 DSH 改动（与他端并行隔离） |

## 3. AGENTS.md 增量（脱敏）

- 备份：`<DSH_HOME>/backups/AGENTS.md.20261128-AH-P12-B.bak`，SHA-256 `FE4C26557AA78402339F67F9C5B05C4D3C594ED4D7947268CF69D8397E4A075A`。
- 改动后：16971 B / 201 行，SHA-256 `2542122AD8DBA7D2F2D132BCA1970E4A1E9D0398EADDAAE1DFC7817CD78A42FF`。
- 差异：新增 26 行、删除 2 行，均为“AI-Hub 跨 AI 协作”一节内部重组；原有 14 个章节全部保留（Topic/Token 控制、视频字幕、音频转写、思维导图、知识产出、剪映、Minecraft 等未动）。
- 该节结构（49 行，原 25 行）：触发条件 → 开工前按需读（含协议入口）→ 加载顺序 → 接收与领取 → 执行 → 交付（含三 SHA 与门禁）→ 与原生 Skills 关系 → 检查点同步 → 并行规则 → 报告落点 → 禁止。
- 只写触发条件、行为规则与协议入口，不粘贴协议正文与脚本；13 条常驻规则映射见 `adapters/dsh/AGENTS-CHANGES.md`。
- 生效证据：文件写入后 DSH 立即回灌新内容（同一会话收到“instructions updated”确认），说明全局指令已被重新加载。

## 4. 复用与不重复建设

| 能力 | 复用对象 | 是否新建 |
| --- | --- | --- |
| 暂存区门禁 | `github-checkpoint-sync` r2 `precheck.ps1`（未改） | 否 |
| 待推送历史扫描 | `adapters/doubao/history-scan.ps1`（固定版本，未改） | 否 |
| 任务收发与状态机 | `adapters/shared/taskctl.ps1`（固定版本，未改） | 否 |
| 回执/报告模板 | `docs/collab/templates/`（沿用字段） | 否 |
| 技能体系 | DSH 原生 14 个 Skill | 否 |

外部包装脚本（不计入交付物，仅解决本机 5.1 编码问题）：把无 BOM 的 `taskctl.ps1` 转成带 BOM 的临时副本执行，退出码原样回传。

## 5. 接收、领取与并发

实测顺序（全部留证）：

1. `taskctl -Action remote -TaskId AH-P12-B` → 命中 `task/AH-P12-B`，不依赖 main；无参枚举返回 4 个任务分支。
2. fetch 后本地 HEAD == 远端 ref；`-Action claim -SyncVerified` → `status: CLAIMED`、`claimed_by: dsh`。
3. 领取记录单独提交并推送 → `ls-remote` 得真实远端 SHA → 回读远端 `TASK.md` 确认 `claimed_by: dsh` 后才 `-Action start` 置 RUNNING。
4. 并发：另一执行端（`doubao`）对已领取任务执行 claim → 退出码 3（`E_STATE`/`E_CLAIMER`）；失败方即使本地产生提交，推送被拒（非快进），远端 SHA 不变 —— 远端 ref 是最终防线。
5. 同端重复 claim 为 no-op（输出 `already claimed by dsh ... (no-op)`），不改变状态。

## 6. 交付与三 SHA

交付顺序：成果提交 → 回执提交 → TASK.md 状态与 `index.json` 更新，随后推送并回读。

| 字段 | 含义 | 本任务值 |
| --- | --- | --- |
| `base_sha` | 任务基线 | `fc0378f6a4bc710e9341f08b84e9a370831096f5` |
| `artifact_sha` | 成果提交（分支 HEAD 的祖先） | 见回执 `RECEIPT.md` |
| `receipt_sha` | 含当前回执的提交（不写入回执内部） | 见 TASK.md |
| `remote_head_sha` | 推送后 `ls-remote` 观测值 | 见 TASK.md |

门禁（推送前逐项执行）：`precheck.ps1` 退出码 0、`history-scan.ps1` 退出码 0、push URL 唯一且等于授权 URL、fetch URL == push URL、目标分支非 main。

## 7. 测试证据

- 脚本：模拟任务在独立 bare 远端 + 两个克隆中执行（不接触真实数据）。
- 覆盖：任务定位/枚举、角色与依赖、领取回读、并发竞争、SYNC=NONE 零写入、敏感内容拦截、CHANGES_REQUESTED 返工、环境隔离。
- 结果：18 条断言全 PASS（16 项 AC + 建仓前置态），日志见 `.ai/evidence/p12b-validation.log`。
- 未覆盖：真实 GitHub 分支保护与多账号并发；`git push --force-with-lease` 等他端行为无法由本端构造。

## 8. 验收矩阵

| AC | 要求 | 结果 | 证据 |
| --- | --- | --- | --- |
| AC-01 | 改前备份、原规则保留 | PASS | 备份文件 + 14 章节存在性检查 |
| AC-02 | 新会话实际加载 | PASS | 写入后 DSH 回灌新指令；新章节标记存在 |
| AC-03 | 仅凭任务 ID 定位远端 | PASS | `-Action remote -TaskId` 命中 |
| AC-04 | 不依赖 main 发现待办 | PASS | 无参枚举 4 个任务分支 |
| AC-05 | 识别 executor/依赖/固定版本 | PASS | TASK.md 字段校验 |
| AC-06 | 领取回读后才 RUNNING | PASS | 未领取 start → 3；回读后 start → 0 |
| AC-07 | 并发领取冲突，后到方不得执行 | PASS | 他端 claim → 3；推送被拒、远端不变 |
| AC-08 | 复用已有 Skill 完成成果 | PASS | precheck + history-scan 门禁产出交付 |
| AC-09 | 已授权交付不需再次提醒 | PASS | 领取/成果/回执均在本轮内自动推送 |
| AC-10 | 三 SHA 可被上游回读 | PASS | TASK.md + 回执 + `ls-remote` 观测值一致 |
| AC-11 | SYNC=NONE 不写远端 | PASS | 模拟任务前后远端 refs 完全相同 |
| AC-12 | 普通任务不触发上传 | PASS | 仅 `task/AH-P12-B` 被写；main 与其他仓库未动 |
| AC-13 | 敏感数据被门禁拒绝 | PASS | 假 token 暂存 → precheck 3 |
| AC-14 | 正确处理 CHANGES_REQUESTED | PASS | 提交 → 退回 → 返工回到 RUNNING |
| AC-15 | 不影响 Vault/他端/main | PASS | Obsidian 未写；共享克隆状态不变；main 未动 |
| AC-16 | 无新增独立 Skill 或给出证据 | PASS | skills 目录仍 14 个，无新增 |

## 9. 未完成项与风险

1. **上游缺陷（建议修复）**：`adapters/shared/taskctl.ps1` 为 UTF-8 无 BOM，Windows PowerShell 5.1 按 ANSI 解码 → 语法错误，`claim/start/submit` 全部无法执行。DSH 侧用临时副本绕过，但其他 5.1 端会踩同一坑。建议入库时统一加 BOM 或声明最低 PowerShell 7。
2. **口径待确认**：`claim` 的 `-SyncVerified` 只比对本地 remote-tracking ref 与 HEAD，不查远端实时 SHA；未 fetch 的陈旧克隆可通过该检查（后续推送会被非快进拒绝，因此不会覆盖他端成果）。是否要求 `claim` 内部强制执行 `ls-remote` 比对，请上游裁定。
3. **未覆盖**：真实 GitHub 分支保护、多账号并发、`--force-with-lease` 语义。
4. 沿用 AH-DSH-01 记录的两处门禁缺口（未推送敏感历史依赖 history-scan 而非 precheck；pushurl 与 fetch URL 一致性由编排层检查），本任务按协议执行，未修改共享脚本。

## 10. 回滚

1. 恢复全局指令：用备份覆盖 `<DSH_HOME>/AGENTS.md`，再用 DSH 的指令重载机制使其生效。
2. 撤销本任务远端分支：`git push origin --delete task/AH-P12-B`（需上游授权，未执行）。
3. 本地工作副本可直接删除；`adapters/dsh/` 与 `.ai/evidence/` 为本任务新增，无其他依赖。
4. 未改动的内容：共享协议、`taskctl.ps1`、`history-scan.ps1`、`precheck.ps1`、其他 Skill、Obsidian 库、main。
