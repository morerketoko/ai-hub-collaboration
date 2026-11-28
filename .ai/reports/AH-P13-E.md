# AH-P13-E · Codex 用户数据 F 盘离线迁移与新会话接入

- 任务：`AH-P13-E` / 第 1 轮
- 执行端：豆包（`doubao`）
- 时间：2026-11-28 15:20–15:45（UTC+8）
- 技术基线：`ab0e8d0737c14febdb0abc2f73e37aea68bb56b4`（AH-P13-A R1 审查）
- 结论：**迁移完成并通过完整性验证，整体结果 PARTIAL**

## 1. 结论摘要

1. 核心用户数据已从 C 盘默认 Home 非破坏性复制到新目录 `<F-CODEX-HOME>`，复制 10,037 文件 / 1.118 GiB，`FAILED=0`；源端 C 盘原件、`<F-CODEX-ROOT>\backups` 下既有部分副本均未删除、未覆盖。
2. 45 个 SQLite 数据库在目标侧 `quick_check` 全部为 `ok`；非敏感文件哈希逐一比对，除运行态 `-shm`/`-wal` 外一致。
3. 已用独立进程和显式 `CODEX_HOME` 验证新 Home 可用，再持久化为用户级变量；回滚只需删除该用户级变量。
4. 目标 Home 的 `AGENTS.md` 仅追加 6 条 AI-Hub 常驻规则；真实 Codex 新会话**只收到任务 ID** 即定位 `task/AH-P13-E` 并读取 `TASK.md`，复述 9 项验收与 `RUNNING` 状态，未修改、未领取、未推送。
5. 未达到"完全停机"：仍有一个由 DSH 启动的 `codex app-server` 在写日志库，而任务书明确禁止关闭 DSH，故以"75 秒零变更 + 复制期哈希核对 + 日志库一致性快照"替代。历史会话实际打开、桌面端与 Codex++ 直接识别新 Home 未验证，故整体标 PARTIAL。

## 2. AC-1：robocopy 9 的失败类别与预检

A 的两轮复制返回 `9`，按位掩码为 `8 + 1`：至少一次复制失败（8）且已有文件被复制（1）。`/L` 预演 `FAILED=0` 只能说明枚举可读，不能证明无占用。

本轮复核到三类原因，并取得直接证据：

| 类别 | 证据 | 结论 |
|---|---|---|
| 活动文件共享冲突 | 0 字节的 `.codex-provisioning-*.guard` 被进程独占；`CreateFileW` 返回 `GetLastError=32`（`ERROR_SHARING_VIOLATION`） | 与 8 位失败一致，是最可能主因 |
| 重解析点 | 源端存在 1 个内部目录联接（插件缓存 `chrome\latest`），A 的复制未排除联接 | 会引入重复遍历/路径异常 |
| 目标侧旧副本冲突 | `<F-CODEX-ROOT>\backups\...` 已有 9,929 文件旧副本，A 直接续写同一目标 | 覆盖已存在文件时更易触发失败 |

其他预检：C 盘可用 12.4 GB、F 盘可用 255.4 GB；根目录 ACL 为 SYSTEM/Administrators/本用户完全控制 + `CodexSandboxUsers` 只读，`.sandbox-secrets` 对该组显式 Deny；最长路径 211 字符（未触及 260）；30 个只读/系统属性文件。A 的逐文件原始错误码未随成果入库，本轮以可复现的 `32` 作为类别证据，不冒充 A 的原始日志。

## 3. AC-2：停机确认（PARTIAL）

- 现查：Codex CLI 为 `0.171.0-alpha.13.2`；Codex++ 为 `2.8.0`；桌面端无运行进程；仅剩 1 个 `codex.exe app-server`（父进程为 DeepSeek Harness）。
- 任务书禁止关闭 DSH 及无关进程，因此未对该 app-server 执行 `Stop-Process`/`taskkill`，也未使用管理员权限。
- 替代证据：复制前对全部 10,037 个文件做 `路径|大小|mtime` 快照，75 秒后零差异；复制 16 秒完成且 `FAILED=0`。复制期间 `logs_2.sqlite-wal` 发生一次写入，已对该库改用 SQLite 在线备份做一致性快照。
- 结论：**没有完成"进程级停机"**，只完成"可观测静止窗口 + 一致性复制"；不宣称完全离线。

## 4. AC-3：非破坏性复制

- 目标：`<F-CODEX-HOME>`，复制前为空目录，未触碰 `<F-CODEX-ROOT>\backups` 旧副本。
- 命令要点：`robocopy <C-HOME> <F-HOME> /E /XJ /COPY:DAT /DCOPY:DAT /R:2 /W:2`，未使用 `/MIR`、`/PURGE`、`/MOVE`。
- 结果：目录 4,462、文件 10,037、字节 1.118 GiB，`FAILED=0`，耗时 16 秒；退出码 1 表示"有文件被复制"，不是失败。
- 源端内部联接未跟随（`/XJ`）；目标侧以**真实目录**复制其 51 个缓存文件，未新建任何目录联接，源端联接保持原样。
- C 盘原件未删除、未改名；旧 F 部分副本 9,929 文件 / 845.89 MiB 原样保留，仍不可用于启动。

## 5. AC-4：完整性与凭据边界

| 项 | 结果 |
|---|---|
| 文件集合 | 复制后目标 10,037；计入联接目录内容后源/目标均为 10,088 |
| 大小比对 | 0 处不一致 |
| 非敏感哈希 | 首轮 10,004 个文件逐一 SHA-256，仅 `logs_2.sqlite-wal/-shm` 因活动写入不同 |
| 锁定文件 | 3 个 0 字节锁/守卫文件不可读（`ERROR_SHARING_VIOLATION=32`），按大小与存在性核对 |
| SQLite | 目标侧 45 个库 `PRAGMA quick_check` 全部 `ok`，无 `integrity_check` 失败 |
| 日志库 | `logs_2.sqlite` 用在线备份 API 生成一致性快照，`quick_check=ok`，`logs` 表 28,593 行 |
| 认证文件 | 仅记录存在与 78 B 大小；未读取、未打印、未哈希、未上传正文；复制由文件系统完成 |

说明：切换后 F 侧已成为活跃 Home，新增会话文件与运行态 `-wal/-shm` 属预期写入，不再与 C 侧做逐字节相等比较。

## 6. AC-5：路径切换与回滚

顺序被刻意拆开，确保"先隔离验证、后持久化"：

1. 临时取消用户级变量，确认三态均为空；
2. 仅在独立进程内设置 `CODEX_HOME=<F-CODEX-HOME>`，运行新会话成功，新会话文件写入 F；
3. 再将 `CODEX_HOME` 写入**用户级**环境变量（非机器级），机器级保持未设置。

回滚：删除用户级 `CODEX_HOME`（或还原为未设置），停止新 Home 上的新进程，继续使用 C 盘原 Home；F 盘新增会话保留，不反向覆盖 C。

未修改机器级变量、未改系统组件、未改任何共享脚本或注册表。

## 7. AC-6：AGENTS 最小增量与真实新会话

- 目标 `AGENTS.md` 原 3,556 B / SHA-256 `F4CC2E3D…1BF3`，与 A 记录一致；追加 6 条规则后 4,520 B / SHA-256 `E04D37B6…4570`。原文未删改，C 盘原 `AGENTS.md` 哈希保持不变。
- 新增规则只覆盖：任务 ID 触发与普通对话边界、按 `task/<id>` 读 TASK/REVIEW、executor 与范围校验、不改 main/不强推、三 SHA 回执、禁传凭据与私人内容。
- 真实新会话 1（只读沙箱）：仅输入 `AH-P13-E`，模型即按规则尝试 `git show task/AH-P13-E:.ai/tasks/AH-P13-E/TASK.md`，因 Codex 沙箱调用受限执行器返回 `E_ACCESSDENIED`，未完成读取。
- 真实新会话 2（完整访问、只读指令）：仅输入任务 ID 与"只读"约束，成功读取 `TASK.md`，复述 **9 项验收（AC-1…AC-9）**、状态 `RUNNING`、执行端 `doubao`，并指出分支内无 `REVIEW.md`；明确回复"未修改文件，未领取、未推送"。
- 普通非协作会话：仅回复 `MIGRATION-OK`，未产生业务写入、未推送；工作树保持干净。

## 8. AC-7：Skills / MCP / 登录 / 新写入（PARTIAL）

- Skills：目标 Home 的 `skills` 目录 10 项原样保留；未安装、未批量 Apply、未改注册表。
- MCP：`config.toml` 中 5 个 server 配置保留；新会话启动时实际加载并出现 canva / linear / chatcut 的 OAuth 缺失告警，说明 MCP 配置被读取，未进行任何写操作或凭据读取。
- 登录：`auth.json` 原样复制（78 B），新会话成功完成模型调用，登录态可用。
- 新写入：3 个新会话文件生成在 `<F-CODEX-HOME>\sessions\2026\11\28\`，C 侧同时间段无新增会话文件。
- 未验证：历史会话实际 resume 打开、桌面客户端、Codex++ 直接识别新 Home。Codex++ 进程与本地网关可启动，但其启动环境未继承新变量，不能据此宣称兼容；下次由用户正常启动后再核验。

## 9. AC-8 / AC-9

- 未修改 `Sync-Skills.ps1`、`skills/_registry.json`、共享 `taskctl.ps1`/`checkpoint-sync.ps1`/`precheck.ps1`；未安装技能、未创建定时任务。
- 全部改动限于 `.ai/tasks/AH-P13-E/`、`.ai/reports/AH-P13-E.md`、`.ai/evidence/AH-P13-E-validation.log` 与索引；`main` 保持 `0c803610…ba0`。
- 提交前对全部新增文件做敏感模式扫描，推送前对每个待推 commit 逐一扫描；公开文本不含用户名绝对路径、凭据、会话正文或原始日志。
- 三 SHA 与远端回读见 `RECEIPT.md`；未强推、未合并。

## 10. 未完成与后续

1. Codex++ / 桌面端在用户级变量生效后的首次启动识别，需用户正常启动后复核。
2. 历史会话实际打开（本轮只验证文件与数据库存在）。
3. C 盘 app-server 仍会写日志/状态库，属 DSH 运行态；不得在未获批准时关闭。
4. `Sync-Skills.ps1` 的 Home 硬编码与 Registry 来源更新仍为后续提案，未执行。

## 11. AC 判定

| AC | 判定 | 依据 |
|---|---|---|
| AC-1 | PASS | 9=8+1；锁定文件复现 Win32 32；联接与目标冲突已定位 |
| AC-2 | PARTIAL | 未进程级停机；有 75 s 零变更与一致性复制证据 |
| AC-3 | PASS | 新目录、0 失败、源与旧副本未动 |
| AC-4 | PASS | 45 库 quick_check ok；哈希/大小比对；凭据未读 |
| AC-5 | PASS | 隔离进程验证后持久化用户级变量，回滚明确 |
| AC-6 | PASS | 仅任务 ID 触发读取，9 项与 RUNNING 复述，未写未推 |
| AC-7 | PARTIAL | Skills/MCP/登录/新写入 F 已证；历史打开与 Codex++ 未证 |
| AC-8 | PASS | 未改共享脚本/Registry，未安装 |
| AC-9 | PASS | 全待推扫描、脱敏、三 SHA、main 不变 |
