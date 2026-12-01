# AH-P13-A 执行报告 · Codex 常驻协作接入与备用接手验证

- 任务 ID：`AH-P13-A`
- 执行时间：2026-11-28（UTC+8）
- 执行端：Codex CLI `0.171.0-alpha.13.2`
- 分支：`task/AH-P13-A`
- 同步模式：`CHECKPOINT`
- 总体结果：**PARTIAL**

## 1. 结论摘要

Codex 角色领取、检查点推送、远端回读、Skills 只读盘点、错误角色拒绝、URL 不一致拒绝及 31 项 taskctl 回归均已实际通过。

F 盘 Home 迁移在普通文件复制阶段阻塞，故 AGENTS 常驻规则、新 Home 实启和全新会话仅凭任务 ID 触发无法按原验收口径完成；备用接手完整演练也因隔离测试辅助脚本失败而停止。上述项目不冒充 PASS。

## 2. 实际操作与变更

| 操作 | 结果 |
|---|---|
| 核对远端与本地 HEAD | 均为 `aa6dd16e0c2a75d32bbb14e234390f64fd7e798b` |
| `taskctl claim` + 门禁 + 推送 | 成功，领取提交 `55e62c30943654a8046c7a9837d8f67b227ccced` |
| `taskctl start` + 门禁 + 推送 | 成功，远端回读 `feaf33eb22f80d55e685e9cb1f8716fbc73513d5` |
| Skills `-Check` | exit 0；漂移 1 项 |
| Skills Codex dry-run | exit 0；新增 13、跳过 7；未 Apply |
| 错误 executor claim | exit 3，任务文件与 HEAD 未变 |
| 错误授权 URL push | exit 4，远端 SHA 未变 |
| taskctl 31 项回归 | PASS 31 / FAIL 0 |
| 交接完整演练 | BLOCKED；测试辅助脚本失败后停止 |
| 任务包校验 | 3 tasks / 0 issue / VALID |

本报告及证据为新增；未修改共享 `taskctl.ps1`、检查点脚本、Skills Registry、AGENTS 或其他执行端配置。

## 3. 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-1 | 宿主、登录方式、CODEX_HOME、AGENTS 优先级 | PARTIAL | 已确认三态 `CODEX_HOME` 均为空、CLI/桌面/Codex++ 版本与全局 AGENTS；迁移阻塞导致新 Home 层级无法实启验证 |
| AC-2 | 保留原规则并最小追加 AI-Hub 区块 | BLOCKED | 目标 Home 未通过复制门禁；C 盘 AGENTS SHA 保持 `F4CC2E3D...BF3` |
| AC-3 | Skills 盘点、漂移与平台能力 | PARTIAL | Registry 23 项；Codex 用户级 10 目录、通用 Agents 37 目录、插件 `SKILL.md` 243；Check exit 0；`video-note-exporter` 漂移 1 |
| AC-4 | taskctl/checkpoint 当前宿主可用并真实领取回读 | PASS | `claim` exit 0、push exit 0、`ls-remote` 回读领取提交一致 |
| AC-5 | 全新会话仅凭任务 ID 触发 | BLOCKED | 常驻规则未迁移，未发起伪测试或新模型会话 |
| AC-6 | 固定 SHA 备用接手演练 | BLOCKED | 合成 bare remote 已设计但测试辅助脚本失败；不宣称产品机制失败 |
| AC-7 | 角色、基线、并发、非快进、敏感与 URL 负向验证 | PARTIAL | 31 项回归覆盖角色/dry-run/三 SHA/并发/非快进；URL 不一致 exit 4 远端不变；本任务未新增敏感历史测试 |
| AC-8 | 脱敏交付、无覆盖、无 main 变更 | PARTIAL | 报告与证据脱敏，未改 main；最终提交与回执 SHA 在提交后回读 |

统计：PASS 1 / PARTIAL 4 / FAIL 0 / BLOCKED 3。

## 4. 调查发现

1. `taskctl` 的 executor 字段直接支持 `codex`，无需修改共享脚本。
2. `Sync-Skills.ps1 -Target codex` 当前硬编码默认用户目录；迁移后需轻量适配 `CODEX_HOME`，本轮只提出差异，不修改主副本。
3. CLI 二进制中仅发现 `CODEX_HOME`，未发现通用 Agents Skills 目录的原生重定位变量；同名且不同内容的 3 项不能自动覆盖。
4. `video-note-exporter` 的 Codex 源与 Hub 主副本 SHA256 不同，需上游决定唯一真源。
5. 现有回归已证明非快进、并发领取和错误角色会安全停止。

## 5. 偏离、风险与限制

- F 盘迁移是 AH-P13-A 的前置现场条件，但其复制阻塞不属于 taskctl 缺陷。
- 未关闭当前 Codex/Codex++，未强行复制活跃缓存。
- 未执行 Skills `-Apply`，未安装依赖，未修改其他执行端。
- 未验证新 Home、历史会话打开、MCP 实连、原生登录与 Codex++ 兼容。
- `main` 当前观测为 `0c803610e3194ab359fa7877750206950064fba0`，本轮未写入。

## 6. 回滚与产物

- 本任务远端改动仅在 `task/AH-P13-A`；必要时由上游审查后回退本任务提交。
- 本机配置、AGENTS、Skills 和认证状态均未切换。
- 迁移 F 盘只有部分副本，不可作为运行目录；回滚为继续使用 C 盘原 Home。
- 完整本机路径与详细回滚清单仅留本机，远端不附。

## 7. 待上游决策

1. 批准卷影/备份读取、离线关闭客户端迁移，或跳过可重建缓存中的一种解除方式。
2. 裁定 `video-note-exporter` 以 Hub 还是 Codex 版本为真源。
3. 裁定通用 Agents Skills 在无原生变量时采用显式合并还是经批准的目录联接。
4. 审核本任务 PARTIAL 结果；执行端不自行 ACCEPTED。

## 8. 同步状态

- 领取与 RUNNING 状态已推送并回读。
- 最终成果与回执提交须由 `TASK.md` 的 `artifact_sha` / `receipt_sha` 外部记录。
- 未强推、未改 `main`、未启用后台同步。

## 2026-12-01 · R2 独立复核
本次会话的 CODEX_HOME 确实位于迁移后的卷；全局规则含远端领取与非快进门禁，本会话可见 github-checkpoint-sync。未读取认证或会话数据库，未重复迁移。
从实际远端按 ID 定位，豆包已领取项未接管。隔离状态机与拒绝路径测试 31/31 通过。初次测试因沙箱目录命名被保护条件拒绝（退出 2）；改用规定前缀后的退出码为 0。
当前是已有对话，不是仅输入 ID 的全新会话。未把此结果推广为全新会话触发、所有 MCP、普通任务不上传或所有历史引用均通过。保持 PARTIAL，交独立审查。
