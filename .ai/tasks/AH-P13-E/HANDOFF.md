# HANDOFF · AH-P13-E → Codex A

## 1. 固定引用

| 项 | SHA |
|---|---|
| A 审查基线（REVIEW / base） | `ab0e8d0737c14febdb0abc2f73e37aea68bb56b4` |
| A 迁移报告（成果） | `ececcb6bbe4880ae8c33f1cd84585d457d88b756` |
| A 回执 | `1c41ec762c12a3beb3cfb50e6fa5b0559b9faa70` |
| 本任务分支 | `task/AH-P13-E` |
| 本任务成果 / 回执 | 见 `RECEIPT.md`（三 SHA 字段） |

A 仍为 `CHANGES_REQUESTED`，本文件不构成对 A 的验收，也不改 A 的 executor、领取记录或成果。

## 2. 已完成

1. 完成 C 盘默认 Home → `<F-CODEX-HOME>` 的非破坏性复制：10,037 文件 / 1.118 GiB，0 失败；源端与 `<F-CODEX-ROOT>\backups` 旧部分副本均保留。
2. 45 个 SQLite 库目标侧 `quick_check` 全部 `ok`；`logs_2.sqlite` 使用在线备份生成一致性快照；非敏感哈希逐一比对通过。
3. 内部插件缓存联接以真实目录落地，未新建目录联接；源端联接未动。
4. 用户级 `CODEX_HOME` 已指向新 Home，机器级未设置；回滚只需删除用户级变量并继续用 C 盘 Home。
5. 目标 `AGENTS.md` 追加 6 条 AI-Hub 常驻规则（3,556 B → 4,520 B），原文未删改，C 盘原文件未动。
6. 真实 Codex 新会话仅收到 `AH-P13-E` 即定位 `task/AH-P13-E`、读取 `TASK.md`、复述 9 项验收与 `RUNNING`，明确未修改、未领取、未推送。
7. 普通会话验证不触发上传；新会话文件写入 F 盘。

## 3. 未完成 / 需接手

| 项 | 状态 | 说明 |
|---|---|---|
| 进程级停机 | PARTIAL | 仍有 1 个 DSH 所属 `codex app-server` 写日志库；任务书禁止关闭 DSH，未强杀 |
| 桌面端 / Codex++ 识别新 Home | 未证 | Codex++ 可启动、网关可用，但启动环境未继承新变量；需用户正常重启后复核 |
| 历史会话实际打开 | 未证 | 仅确认会话文件与数据库存在，未 resume 打开 |
| `Sync-Skills.ps1` 硬编码 / Registry 来源 | 提案 | 未改共享脚本，未 Apply |
| 备用接手完整演练 | 未做 | 属 A 的后续范围，不由本任务替代 |

## 4. 当前活跃 Home 与写入状态

- 活跃 Home：`<F-CODEX-HOME>`（用户级变量，脱敏标识 `F-CODEX-HOME`）。
- C 盘默认 Home 仍存在且可回滚；因 DSH 的 app-server 仍运行，C 侧日志/状态库会被它继续写入，这不是迁移写入，也未由迁移删除或覆盖任何 C 文件。
- 迁移操作本身已结束，未在 C 侧执行写、删、改名。

## 5. 测试证据

- 文件/哈希/数据库：`.ai/evidence/AH-P13-E-validation.log`。
- 报告与 AC 判定：`.ai/reports/AH-P13-E.md`。
- 新会话证据为真实 Codex 进程输出（仅任务 ID 输入，读取 TASK 并复述 9 项），未由豆包模拟。

## 6. 安全边界

未读取/上传凭据，未强制终止进程，未提权，未用卷影副本，未新建目录联接，未改 main、未强推、未合并，未改共享脚本/Registry，未上传私人会话正文与真实用户绝对路径。

## 7. R1 修订（2026-11-28，回应 f806b6f）

- 状态：迁移与配置切换已冻结；未删除、未覆盖、未移动任何数据或新会话，未改 ACL，未读凭据正文。
- AC-2 仍为 FAIL：复制期 DSH 所属 `codex app-server` 在写；R1 只做 60 秒双端空闲采样（C/F 均 0 变化），不当作停机。
- AC-4 仍为 FAIL：目标 Home 继承 `F:\` 的 `Users: 读` 与 `Authenticated Users: 完全控制`，与 C 盘不等效；`auth.json` 在 F 盘共 53 份，均可被本机已认证用户读取。
- 数据库：C/F 各 45 库 `quick_check` 全 `ok`；F 多 3 个新会话对应行，无结构错误，未做任何修复写入。
- 当前：用户级 `CODEX_HOME` 仍指向 F，C 侧 app-server 仍持有 C Home，具备双活条件；未擅自撤销。
- 待用户批准：完全停机、撤销变量、凭据收敛、ACL 加固、单活收口；任一获批前 F Home 仅作候选，不标生产。
- 默认沙箱仅凭任务 ID 的读取仍失败（`E_ACCESSDENIED`），成功轮为完整访问，不能作为默认权限证据。
