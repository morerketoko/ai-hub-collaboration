# AI-Hub Activity 协议 v0.1（公开脱敏版）

状态：随 `AH-ACT-01` 交付（SUBMITTED）。本文件是**公开侧**的规则入口与边界声明；活动正文与完整规则留在私有活动仓。

## 1. 一句话

给各端一个**不依赖正式 Task ID** 的最小上报通道：`private morerketoko/ai-hub-activity` 的 Issues；它不授予执行权限，也不替代正式任务。

## 2. 收件箱与 ID

| 项 | 值 |
|---|---|
| 仓库 | `morerketoko/ai-hub-activity`（private，仅 owner） |
| 默认分支 | `activity-home`（唯一分支，不建 activity 分支） |
| 收件箱 | 仓库 Issues（唯一） |
| Activity ID | `ai-hub-activity#<issue_number>` |
| 需要的 Task ID | 无 |
| 状态机 | 仅 Issue open/closed，无 claim/start/submit |

创建与回读复用已登录的 `gh`（`gh issue create` / `view` / `list`），不依赖任务分支、不提交 `main`、不开发第二套任务管理器。

## 3. 正文固定字段

```
reporter / type / severity / observed_at / summary / facts / inference /
actions_already_taken / evidence_summary / next_suggestion / related_task / event_key / privacy=redacted
```

- `type`：`discovery` | `incident` | `completion` | `proposal` | `blocker`
- `severity`：`high` | `normal` | `low`，**仅用于上游筛选，不赋予执行权限**
- 标题：`[ACTIVITY] [<reporter>] [<type>] <摘要>`；合成探针加 `[TEST]`

## 4. 去重

- `event_key` 稳定：默认由 `reporter + type + summary` 哈希生成，重试复用；可显式传入。
- 发送前先 `gh issue list --search "<event_key> in:body"`；命中即复用，不建第二条。
- 同一问题后续信息用评论补充。
- 创建后立即回读校验 `number / state / url / body`，回读不成立不算上报成功。

## 5. 隐私红线（private 仓同样适用）

不上传：原始对话/会话、源码私密内容、账号与凭据、真实绝对路径、机器标识、Cookie/令牌、私人知识、附件、截图、未脱敏原始日志。

上报器内置拒绝：命中路径/令牌/邮箱/凭据特征即 `exit 3`，不发送、不回显命中内容。被拒绝时的本地草稿**只保留** `event_key`、时间、命中类别与重编辑提示，**不保存原始命中字段**；只有通过脱敏检查的正文才允许在网络/创建失败时留作可重试草稿。Issue 表单的隐私勾选不是技术脱敏保证，优先用带发送前校验的脚本。

## 5.1 目标仓锁定（v0.2，R1 修订）

- 上报器把目标写死为 `morerketoko/ai-hub-activity`，**不提供 `-Repo` 可覆盖参数**；传入未知参数直接失败，不产生任何 `gh` 调用。
- 每次创建前读取仓库元数据，断言 `full_name` 精确相等且 `private=true`；不存在、无权限、不可达、字段缺失一律 fail-closed（`exit 4`），不创建 Issue。
- 离线/负向测试使用 mock `gh` 注入（`-GhPath` 仅测试用），不改写目标仓、不制造向其他仓发送的路径。
- 退出码：`0` 成功/去重/预演；`2` 用法或创建/回读失败（留脱敏草稿）；`3` 脱敏命中（草稿仅元信息）；`4` 目标仓不可用/无法验证。

## 6. 授权与自动性

- 常驻授权：有价值的工程发现、风险、阻塞，以及**用户明确要求上报**的临时成果，可直接上报，无需每次再问。
- 不自动上报：普通聊天、常规动作流水、普通学习/私人信息。
- 不建定时器、不做后台轮询；读取由上游按需进行。

## 7. 与正式任务的关系（不削弱原门禁）

1. 正式任务仍用 `taskctl` 与 `TASK.md / RECEIPT.md / REVIEW.md`；活动不改状态机、不改既有任务记录。
2. Activity ID **不能**用于领取、修改、验收正式任务；活动发现端不得自称交付或验收结论。
3. 需要后续执行时，由上游另开正式任务；活动 Issue 可写 `related_task` 链接，但仅表示主题相关。
4. 已有正式任务的交付不得改投活动仓；无关发现可单列 Activity 并链接相关任务。
5. 已处理 Issue 可关闭并写明结论或正式任务链接；发现端不参与正式验收。

## 8. 各端接入现状（实际状态，不代验）

| 端 | 接入方式 | 状态 |
|---|---|---|
| 豆包 | 会话注入的偏好记忆（2 条，短句入口） | **已接入**；合成探针端到端实测通过（创建+回读+去重+脱敏拒绝+离线留稿） |
| Codex | 全局 `AGENTS.md` 末尾追加一节入口（原内容逐字保留，前缀校验通过） | 规则已接入；**实际上报未验证**（本机 CLI 启动失败，见报告 §5） |
| DSH | `AGENTS.md` 末尾追加一节入口（原内容逐字保留，前缀校验通过） | 规则已接入；**未实跑**（不代 DSH 自测） |
| ChatGPT | 网页端，本次不改其设置 | 未接入（由上游自行引用本文件） |

所有接入均为追加式，带本地备份，可整节回退；未改变任何沙箱、登录方式、MCP 权限或访问范围。

## 9. 回滚

1. 撤销各端追加的规则（按备份恢复或删除追加段落）。
2. 停止向活动仓发 Issue。
3. 仓库与历史保留；不删 Issue、不删仓、不改可见性。

## 10. 固定引用

- 私有仓：`morerketoko/ai-hub-activity`（private，默认分支 `activity-home`）
- 初始化提交：`1bd90d4960e36a478487e87a5c213316126ac437`
- 探针记录提交：`d5d3b54df2bac6fad97615e6dd393faef8824d57`
- **R1 修复提交：`1d874f2469b7b655f4da9eb0376a4439f2e1ae1b`**（目标锁定、private 断言、拒绝草稿脱敏、离线回归 16/16）
- 合成探针：#1（R0，已关闭）、#2（R1，已关闭）`https://github.com/morerketoko/ai-hub-activity/issues/2`
- 规则全文（私有）：仓库内 `ACTIVITY-RULES.md`；回归：`tests/run-negative-tests.ps1`
