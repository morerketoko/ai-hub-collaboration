# AH-P13-E · Codex 用户数据 F 盘离线迁移与新会话接入

> R3 安全收尾结果已单独记录在 `.ai/tasks/AH-P13-E/R3-RESULT.md`；R4 只读复核与 Codex++ 主题备份诊断见 `.ai/tasks/AH-P13-E/R4-RESULT.md`；本文件保留 R1/R2 历史内容，不重写、不覆盖旧结论。

- 任务：`AH-P13-E` / 第 1 轮 + R1 修订
- 执行端：豆包（`doubao`）
- 时间：迁移与首次提交 2026-11-28 15:20–15:37；R1 只读安全核查 16:00–16:20（UTC+8）
- 技术基线：`ab0e8d0737c14febdb0abc2f73e37aea68bb56b4`（AH-P13-A R1 审查）
- 上游审查：`f806b6f`，`CHANGES_REQUESTED`，`result_confirmed=PARTIAL`
- 结论：**迁移物仍在，但 F Home 不是已批准生产环境；整体 PARTIAL，等待用户授权后再做停机与凭据处置**

## 0. R1 修订（回应 `f806b6f` 审查）

R1 已按要求**暂停一切迁移与配置切换**，未删除、未覆盖、未移动任何 C/F 数据或新增会话，未读取凭据正文，未关闭 DSH，未提权，未改 ACL。本轮只做只读核查，并确认审查指出的三类问题全部成立：

1. **AC-2 FAIL 成立**：复制时 DSH 所属 `codex app-server` 仍在运行，复制期间日志 WAL 发生变化，C 侧随后有 24 个文件被该进程写入；"75 秒零变更"只能证明短窗口静止，不能替代停机。R1 起冻结迁移，F Home 不标为生产。
2. **AC-4 FAIL 成立**：`auth.json` 确实经文件系统复制；`/COPY:DAT` 不携带安全 ACL，目标从 `F:\` 继承了过宽权限。只读核查结果如下：
   - `F:\` 根 ACL 含 `BUILTIN\Users: 读取` 与 `NT AUTHORITY\Authenticated Users: 完全控制`，并被 `F:\Codex`、目标 Home 及其子目录继承；C 盘 Home 仅有本用户/System/Administrators 完全控制与 `CodexSandboxUsers` 只读。
   - 因此目标 `auth.json`、`config.toml`、`sessions`、`backups` 对本机任意已认证用户可读；`auth.json` 在 F 盘共 **53 份**（目标 Home 29 份、旧部分副本 24 份），C 盘 Home 为 29 份。均为历史备份与运行副本，R1 未新增。
   - `.sandbox-secrets` 保留了 `CodexSandboxUsers` 显式 Deny，但仍继承 `BUILTIN\Users` 读取，保护强度不等同于 C 盘。
   - 结论：目标 ACL **不等效**，凭据面存在扩散；在用户批准前不做 ACL 修改，也不删除任何认证副本。
3. **AC-5/6/7/9 的保留意见成立**：用户级 `CODEX_HOME` 仍在，C/F 具备双活条件；默认沙箱下仅凭任务 ID 的读取曾因执行器 ACL 失败，成功那次使用了完整访问；历史 resume、桌面端、Codex++ 识别新 Home 未证；回执 `remote_head_sha` 记录的是旧观测。

### 0.1 双活与数据库现状（只读）

- 进程：仅 1 个 `codex app-server`（父进程 DSH），无 Codex++、无桌面端；未关闭、未强杀。
- 60 秒双端采样：C 侧 0 文件变化、F 侧 0 文件变化，当前均空闲；但 C 进程仍持有 C Home，用户级变量指向 F Home，下一次启动即可能双写。
- 数据库：C/F 各 45 个库，`quick_check` 全部 `ok`；F 侧仅比 C 多 3 个新会话对应的 `threads`/`thread_turns`/`thread_items` 行（94→97、641→644、29,724→29,751），属 R1 前新建会话，结构无不一致。
- 复制范围：目标 Home 33 个顶层目录，其中 `.tmp` 6,185 文件、`plugins` 2,179 文件、`skills` 474 文件、`sessions` 71 文件；C 侧对应为 68 个会话文件。

### 0.2 等待授权的受控方案（R1 不执行）

| 方案 | 内容 | 前置 |
|---|---|---|
| A 完全停机 | 用户保存工作并**正常退出** DSH/Codex 后，再做一次静止确认与一致性边界 | 用户现场操作并确认 |
| B 撤销切换 | 删除用户级 `CODEX_HOME`，恢复默认 C Home；保留 F 全部数据与新会话 | 用户明确批准 |
| C 凭据收敛 | 由用户走官方入口重新认证；对本机 53 份认证副本做隔离/删除需单独批准，不代读、不代传 | 用户批准并自行认证 |
| D ACL 加固 | 收紧目标 Home（去除 `Users`/`Authenticated Users` 继承，等效 C 盘），不触碰 C 盘 | 用户批准安全配置变更 |
| E 单活收口 | 明确唯一活跃 Home，另一侧只读保留，禁止双向回灌 | 用户选定方向 |

在上述任一项获批前，F Home 维持"候选、非生产"状态。

### 0.3 默认沙箱复测与 AGENTS 证据

- 首次真实会话在默认沙箱下确实按任务 ID 触发了 `git show task/AH-P13-E:...`，失败原因是执行器 ACL（`E_ACCESSDENIED`），不是规则未生效；第二轮改用完整访问才完成读取，不能作为默认权限通过的证据。默认沙箱复测需在用户批准后、以只读沙箱重跑。
- 目标 `AGENTS.md` 追加段（脱敏，仓库根以占位符表示）：

```text
# AI-Hub 跨 AI 协作（常驻）
- 仅当用户消息出现 AI-Hub 任务 ID（形如 AH-xxx）或明确要求跨 AI 协作时进入协作流程；
  普通对话与无任务 ID 的请求只在本地处理，不上传、不推送。
- 收到任务 ID 后，先从远端任务分支 task/<任务ID> 读取 TASK.md 与 REVIEW.md，
  再按需读已批准协议；协作仓根：<AI-HUB-REPO>。不凭记忆猜任务状态。
- 只在 TASK 的 allowed_scope 内改动；executor 不是 codex、未完成领取或状态不符时停止并报告。
- 不修改 main、不强推、不合并、不清理其他执行端的改动。
- 交付顺序：claim → start → 成果 → 回执 → submit → 索引 → 推送 → 远端回读；
  回执必须含 artifact_sha、receipt_sha、remote_head，不自标 ACCEPTED。
- 禁止上传凭据、私人聊天正文、真实绝对路径与未脱敏日志。
```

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
| AC-2 | FAIL（已冻结） | 复制期间 app-server 仍写入；75 s 采样不等于停机；R1 起停止迁移，等待用户正常停机授权 |
| AC-3 | PASS | 新目录、0 失败、源与旧副本未动 |
| AC-4 | FAIL（已止损） | auth.json 经文件系统复制；目标继承 F 盘过宽 ACL，53 份认证副本可被本机已认证用户读取；R1 未再复制、未改 ACL |
| AC-5 | PARTIAL | 隔离验证后持久化用户级变量；停机/凭据门禁未满足，C/F 具备双活条件，撤销需授权 |
| AC-6 | PARTIAL | 仅任务 ID 触发已证；成功轮使用完整访问，默认沙箱仍失败；已补脱敏规则文本 |
| AC-7 | PARTIAL | Skills/MCP/登录/新写入 F 已证；历史 resume、桌面端、Codex++ 未证 |
| AC-8 | PASS | 未改共享脚本/Registry，未安装 |
| AC-9 | PARTIAL | 待推历史扫描通过、无路径泄漏；remote_head_sha 仍为旧观测，需以最终回读为准 |
