# HANDOFF · AH-P13-E → Codex A

## 1. 固定引用

| 项 | SHA / 标识 |
|---|---|
| A 审查基线（REVIEW / base） | `ab0e8d0737c14febdb0abc2f73e37aea68bb56b4` |
| A 迁移报告 | `ececcb6bbe4880ae8c33f1cd84585d457d88b756` |
| A 回执 | `1c41ec762c12a3beb3cfb50e6fa5b0559b9faa70` |
| R2 审查 | `55969ce852f60f584f1c24e28c668dce6018c7f5` |
| R3 授权 | `aa702571a8a274887a5457c4192b47444906ee47` |
| R1 成果（历史） | `8a9524f7d2dd9d6748ba39b96ca157702bd3d5d9` |
| R3 RUNNING | `bf7ea0920a2dfa5ea905fb2e933eb4662bcad36b` |
| 本任务分支 | `task/AH-P13-E` |
| R3 成果 / 回执 | 见 `TASK.md` 的 `artifact_sha`、`receipt_sha` 与远端回读 |

A 仍为 `CHANGES_REQUESTED`，本文件不构成对 A 的验收，也不改 A 的 executor、领取记录或成果。

## 2. R3 已完成

1. F 侧 Codex 根、当前 Home、旧部分副本完成 ACL 最小加固：关闭继承，移除宽泛主体，保留当前用户/SYSTEM/Administrators 完全控制、`CodexSandboxUsers` 只读及 `.sandbox-secrets` 拒绝；递归扫描宽泛主体命中 0，回滚清单仅本地保存。
2. 用户正常退出后完成 90 秒 C/F 零写入采样；随后重启 DSH、Codex++ 做入口验证，二者写入 F，C 无新增业务写入。
3. 定位并修复 F 单活关键缺陷：F 库 94 条 `rollout_path` 指向 C，导致历史 resume 写入 C；已在 F 库内改写为 F 路径，修复后 resume 只写 F。
4. 解压 F 侧 92 个旧 `.zst` 会话为 `.jsonl`（317,465,433 B），保留 `.zst` 原件；3 条数据库记录在 C/F 均无 rollout 文件，保留为空引用，未伪造。
5. F 配置 6 处 C Home 引用切换为 F，默认沙箱由 `danger-full-access` 收紧为 `workspace-write`；TOML 解析通过，原配置已备份。
6. F 目标 `AGENTS.md` 的 AI-Hub 区块完成协议修订：3,556 B → 5,002 B，新增 8 行、删除 6 行；C 原 AGENTS 未动。
7. 真实新会话仅输入任务 ID，在默认 `workspace-write` 下读取远端 HEAD 与 TASK，识别 `executor=doubao` 后拒绝领取、未写、未推；普通会话未触发上传。
8. 历史会话 resume 在修复后返回 `HISTORY-OK-2` 并写入 F；C 文件保持不变。

## 3. 未完成 / 需接手

| 项 | 状态 | 说明 |
|---|---|---|
| C 原会话文件 | 已发生一次追加 | 修复前历史 resume 将测试 turn 写入 C 原文件（963,202 → 1,070,325 B）；未回滚覆盖，新增内容保留 |
| 完全停机窗口 | PARTIAL | 用户退出后零写入已证；后续 DSH/Codex++ 关闭请求返回成功但驻留托盘，未强杀，修复在该空闲窗口完成 |
| 桌面端 | 未证 | MSIX 包已安装，无开始菜单入口，未启动 |
| 登录状态 | 未证 | 未读取认证正文，未做登录态探测 |
| 长期记忆读取 | 未证 | 未读取正文 |
| MCP 成功只读 | 部分 | 多个 MCP 返回 OAuth 未授权；无副作用，但无成功读取样本 |
| Skills 合成调用 | 部分 | `video-note-exporter` 缺少 YAML frontmatter，未做合成调用 |
| 认证副本处置 | 未做 | 授权禁止删除/移动/读取；需用户本人重新认证或另行批准 |
| Codex++ 独立网关 | 部分 | DSH 关闭时曾 502，DSH 启动后可用；依赖关系未独立复测 |

## 4. 当前活跃 Home 与写入状态

- 活跃 Home：`<F-CODEX-HOME>`（脱敏标识 `F-CODEX-HOME`）。
- 回滚备份：`<C-CODEX-HOME>`（脱敏标识 `C-CODEX-HOME`），保留全部原件。
- 修复后未再观察到 Codex 将业务文件写入 C；C 侧仅因审计 `quick_check` 触及 3 个 SQLite `-shm` 时间戳，未改数据库、WAL 或会话内容。
- 3 条历史空引用不影响新会话；不得为补齐它们伪造文件。

## 5. 测试证据

- 报告与 AC 判定：`.ai/tasks/AH-P13-E/R3-RESULT.md`。
- R3 证据：`.ai/evidence/AH-P13-E-validation.log` 的 `# R3 security remediation` 段。
- 历史 R1/R2：`.ai/reports/AH-P13-E.md`，保留原文，不重写。
- 真实 Codex 输出来自实际 CLI 进程，未由豆包模拟。

## 6. 安全边界与回滚

- 未读取/哈希/复制/上传凭据正文；未删除、移动、新增认证副本。
- 未提权、未强制结束进程、未建立目录联接、未使用卷影副本。
- 未改 `main`、未强推、未合并、未改 AH-P13-A 分支、未改共享脚本/Registry、未批量 Apply Skills。
- 回滚材料：ACL 的 SDDL/XML、F 库备份、`config.toml` 备份、`AGENTS.md` 备份，均仅本地保存。

## 7. 给 A 的接手建议

1. 先判定“托盘驻留但零写入”条件下完成 F 库路径修复是否可接受；若不接受，安排在真正全停后重做只读一致性复核。
2. 桌面端、登录态、长期记忆、MCP 成功读取、Skills 合成调用需在最小权限与不读正文前提下补测。
3. 3 条空引用建议保留并标注，不伪造会话文件；如要清理索引，需单独批准。
4. 认证副本处置需用户本人操作，不由执行端代劳。
5. 所有新会话与 F 侧修复后数据均保留；不得用 C 备份覆盖 F 新数据。

## 8. R4 只读复核（2026-11-29）

- F 仍为唯一活跃 Home；用户级变量指向 F，机器级为空；C 自 20:22 起业务写入为 0。
- F ACL 保持：宽泛主体 0、`CodexSandboxUsers` 只读、secrets 显式拒绝保留；未改权限。
- F 数据库 102 条线程全部指向 F，0 条指向 C；3 条历史空引用保留。
- Codex++ 2.9.0 的 `Dream Skin theme backup belongs to a different config.toml` 已定位到内置 `dream_skin.rs` 的备份身份保护；迁移后 config 路径/内容变化可直接触发。
- C/F 的 `[desktop]` 主题块逐行相同，排除主题数据损坏；F `[desktop]` 为普通 TOML 表。
- 未找到 `dream-skin-base-theme-backup.json`，无法读取旧身份逐字比对；结论为“高度相关、机制已定位、根因未完全证实”。
- 未修改 config、ACL、数据库、Codex++ 数据或备份；未启动 Codex++ 复现。
- 详细结果与最小可逆处置建议见 `.ai/tasks/AH-P13-E/R4-RESULT.md`。

