---
task_id: AH-P14-01
issuer: chatgpt
executor: dsh
objective: "完成 Windows 上 Codex/Codex++ 与豆包桌面端的 C 盘占用只读盘点，形成精确、分阶段、可回滚的 F 盘迁移方案；本轮不实际搬迁或清理数据"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/a4ecfd6a8b6e990cd75d0e0974b62a656408e534/.ai/tasks/AH-P13-E/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/6b00983a74d39a0dc68506ef6a11803e276345ff/.ai/tasks/AH-P13-E/R3-RESULT.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/a4ecfd6a8b6e990cd75d0e0974b62a656408e534/.ai/tasks/AH-P13-E/HANDOFF.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/a4ecfd6a8b6e990cd75d0e0974b62a656408e534/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/commit/0c803610e3194ab359fa7877750206950064fba0"
allowed_scope:
  - .ai/tasks/AH-P14-01/
  - .ai/reports/AH-P14-01.md
  - .ai/evidence/AH-P14-01-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - "main、AH-P13-A、AH-P13-E 及其他任务分支；不修改或接管正在进行的 AH-P13-E R4"
  - "任何应用安装、卸载、升级、修复安装、Windows Apps Move、注册表写入、系统/用户环境变量修改、目录联接、符号链接、ACL/所有权修改"
  - "删除、剪切、重命名、覆盖或移动任何 C/F 现有目录、文件、数据库、缓存、配置、备份"
  - "读取、解密、打印、哈希、复制、导出或上传 auth.json、Cookie、令牌、凭据、登录材料"
  - "读取 Codex/豆包私人会话正文、聊天正文、记忆正文、数据库表内容；不得对活动数据库执行 quick_check 或其他可能写入 WAL/SHM 的操作"
  - "扫描整个 C:/F: 盘、跟随未知重解析点、上传真实绝对路径/用户名/私人数据"
  - "修改 F 盘现有 Codex Home、C 盘 Codex 原备份、旧 F 部分副本、Codex++ 主题备份、DSH profiles/skills/.credentials.yaml/sessions"
  - "修改共享脚本、Registry、MCP 配置、Skills、AGENTS、定时任务或任何无关应用"
depends_on: []
deliverables:
  - .ai/tasks/AH-P14-01/RECEIPT.md
  - .ai/tasks/AH-P14-01/INVENTORY-SUMMARY.md
  - .ai/reports/AH-P14-01.md
  - .ai/evidence/AH-P14-01-validation.log
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
artifact_sha: ecf4c4dc480b7913801626327ed403cc2bbe0452
receipt_sha: fdb726196b966123fb2ed352923956172f4c3630
remote_head_sha: 48b98e4899961fd876a1ec81419dc7cc7d3371d5
head_sha: ecf4c4dc480b7913801626327ed403cc2bbe0452
branch: task/AH-P14-01
issue: none
claimed_by: dsh
claimed_at: "2026-11-30T01:44:46+08:00"
updated_at: "2026-11-30T23:29:48+08:00"
---



# AH-P14-01 · Codex / 豆包 C→F 迁移前盘点

## 1. 背景与已知基线

用户希望将 Codex 与豆包中仍位于 C 盘的组件迁移到 F 盘，降低 C 盘占用。此任务采用模式 C：先只读调查，形成精确迁移方案；本轮不执行实际迁移。不得把“看到目录”直接等同于“可以搬动”。

已知但必须现场复核的历史信息：

- AH-P13-E R3 已将 Codex 的活动 Home 固定在 F 盘；C 盘原 Home 及旧 F 部分副本作为回滚材料保留。不得再次复制、覆盖、改名或清理这些目录。
- R3 曾修复 F 侧数据库中 94 条历史 rollout 路径指向 C 的问题；修复后 101 条指向 F。修复前曾有一次历史 resume 向 C 盘原会话文件追加测试 turn，该文件必须保留，不能用旧副本回写覆盖。
- R3 报告称 DSH 与 Codex++ 在修复后写入 F；DSH 原生 Home 此前报告位于 F 盘，profiles、skills、.credentials.yaml、sessions 未迁移。DSH 与字节跳动豆包桌面端是不同产品，必须分别识别，不得混称。
- 过去曾观察到 Codex Runtime/CLI 的候选目录 %LOCALAPPDATA%\OpenAI\Codex、运行时缓存 %USERPROFILE%\.cache\codex-runtimes，以及 Codex++ 的独立状态目录变量 CODEX_PLUS_STATE_DIR。这些均是历史候选，不是当前路径事实，必须现场核验。
- %USERPROFILE%\.codex 曾作为旧 Codex Home 路径出现；当前应以真实 CODEX_HOME 与实际进程写入位置为准，不得把旧 C 目录误判为活动目录。
- 历史工作区可能包含 %USERPROFILE%\Documents\Codex，但项目工作区不是应用安装/缓存，本任务不迁移工作区。
- 已存在 F 盘 DSH 环境及 Codex Marketplace 资产；不因本任务重建或覆盖。

## 2. 本轮任务边界

### 2.1 必须识别的产品

分别识别并报告：

1. OpenAI Codex CLI / Codex Desktop（若安装）。
2. Codex++ 包装器、状态目录与 Dream Skin 主题备份所属位置。
3. 字节跳动豆包 Windows 桌面端（若安装）。
4. DSH / DeepSeek Harness（作为独立对照项，核实是否已有 F 盘 Home；默认不迁移）。

若用户口中的“豆包”在现场实际指 DSH 而非字节跳动豆包桌面端，明确报告产品身份，不自行替用户改写目标。

### 2.2 只读调查范围

只检查与上述产品直接相关的有限目录和元数据，不全盘扫描：

- 当前 Codex Home：从实际进程环境解析 CODEX_HOME，核实真实活动 Home 与 C/F 路径关系。
- Codex 程序 / Runtime / CLI / MCP 宿主：进程映像路径、已安装应用包信息、快捷方式目标、相关目录元数据。
- Codex++：仅读取 CODEX_PLUS_STATE_DIR 是否设置及其路径值；识别 config.toml、状态目录和 Dream Skin 备份的归属。不要读取配置中的密钥值、会话正文或令牌。
- Codex Runtime 候选目录：仅在存在时检查文件数量、字节数、最后写入时间和目录类型。
- 豆包桌面端：通过进程映像、已安装应用清单、Appx/MSIX 包元数据、卸载项和快捷方式识别实际安装类型与数据目录。注册表只读查询，不写入。
- DSH：只读核实进程映像、Home 路径和已知 F 盘目录是否存在；不得改动其 profiles、skills、凭据或 sessions。
- 仅读取与路径相关的环境变量（例如 CODEX_HOME、CODEX_PLUS_STATE_DIR、DSH_HOME 及现场明确存在的应用专用路径变量）；不得 dump 全部环境变量或命令行中的潜在秘密。

每个发现的目录记录：产品归属、路径（本地报告保留精确值）、C/F 盘、目录类别、文件数、总字节数、最后写入时间、当前是否活动、是否可再生成、可能包含的用户数据类别。公共仓库只记录脱敏路径别名和统计，不上传真实用户名或绝对路径。

## 3. 分类与迁移评估

将每个目录明确分类为：

- 安装程序 / 应用二进制；
- Runtime / CLI / MCP 宿主组件；
- 可再生成缓存；
- 非敏感配置；
- 会话数据库 / 历史记录 / 记忆；
- 凭据 / 登录状态；
- 项目工作区；
- 日志 / 崩溃转储；
- 备份 / 旧副本。

逐项给出：
- 当前实际路径、C 盘占用；
- 是否为活动路径，依据是什么；
- 是否已有 F 盘对应副本；
- 官方支持的迁移方式（应用设置、Windows“已安装的应用→移动”、厂商安装器自定义路径等）是否真实存在；
- 是否需要停机、重新登录、重新安装或修改环境变量；
- 迁移风险、回滚方式；
- 建议：可安全迁移 / 需用户单独批准 / 不建议迁移 / 已在 F 无需处理。

不要预设 junction/symlink 是方案。只有官方方式不存在且有充分证据时，才把链接方案作为后续备选建议，本轮不得创建。

## 4. 停止条件与安全边界

本轮严格 READ_ONLY：

- 不关闭、启动、重启或终止任何应用进程；不要求用户此刻退出应用。
- 不复制、移动、改名、删除、覆盖任何本地文件或目录。
- 不修改任何环境变量、注册表、配置、权限、快捷方式、应用安装位置。
- 不触碰 Codex 会话数据库，不读取私人会话正文；只统计数据库文件元数据。
- 不读取、哈希、复制或上传任何凭据/认证材料；即使发现认证副本也只报告数量和权限类别，不报告文件名清单。
- 不运行会改变数据库状态的完整性检查；不要打开活动数据库进行 SQLite 检查。
- 不把 C 盘旧备份当作待清理垃圾，不把 F 盘已有活动 Home 当作目标覆盖。
- 发现空间不足、路径冲突、多个活动 Home、C/F 双活、未知重解析点或目录归属不明时，只记录证据并停止对应分支，不猜测。

## 5. 交付的迁移方案

INVENTORY-SUMMARY.md 和本地报告必须给出一张总表：

| 产品 | 组件 | 当前盘符 | 占用 | 活动/备份 | 迁移建议 | 方法 | 风险/回滚 |
|---|---|---:|---:|---|---|---|---|

方案按优先级分三组：

A. 可通过应用官方设置或 Windows 原生 Move 安全迁移的安装组件/缓存；

B. 需要单独批准的用户数据、会话数据库、记忆、登录状态、安装器重装或环境变量切换；

C. 不建议迁移或已经在 F 的组件。

给出预计可释放的 C 盘空间，但必须区分：
- 理论可迁移占用；
- 迁移后 C 盘仍需保留的回滚副本；
- 只有未来获得单独清理批准后才能释放的空间。

提供下一阶段最小迁移顺序、停机要求、每一步验证与回滚命令草案。不要在本轮执行这些迁移步骤。

## 6. 验收标准

- AC-1：真实识别 Codex CLI/Desktop、Codex++、豆包桌面端、DSH 的产品身份、版本、安装类型与实际进程映像；不存在的组件标明 NOT INSTALLED，不推测。
- AC-2：确认 Codex 当前活动 Home 在 F；区分 C 盘原备份、旧 F 部分副本和当前活动 Home；不对其执行写入。
- AC-3：发现 Codex/Codex++/豆包在 C 盘的直接相关目录，给出目录分类、文件数、字节数和活动状态；不全盘扫描。
- AC-4：确认 DSH Home 当前所在盘符；不将 DSH 与豆包桌面端混为一谈，不修改 DSH。
- AC-5：每个候选目录都有官方迁移方式、风险、回滚和是否需要单独批准的判断；没有证据的路径标 UNKNOWN。
- AC-6：本轮本机应用数据、配置、注册表、环境变量、权限、快捷方式、数据库和进程均未改变；用执行前后可验证的元数据/状态证明。
- AC-7：公共仓库交付全部脱敏，不含真实用户名、绝对路径、私人正文、凭据、认证文件名或机器标识。
- AC-8：提交完整迁移建议与证据，明确本轮没有执行搬迁；不得把盘点 PASS 表述成迁移完成 PASS。

## 7. 下一阶段授权门槛

完成本轮后由上游根据真实路径和占用量发布 AH-P14-02（或明确下一轮 ID）：

- 可再生成缓存：优先采用应用官方路径设置，复制/切换后验证；原 C 目录先保留，不立即清理。
- 安装组件：只有 Windows 原生 Move 或厂商明确支持的迁移流程且有可验证回滚时，才纳入实施；不得手工搬动 Program Files / WindowsApps。
- 会话数据库、记忆、登录状态、凭据：本轮不迁移。若确有必要，必须先提交独立方案与数据保全/回滚边界，等待用户单独批准；认证材料不得由执行端手工复制。
- Codex Home 已在 F，不得整库重迁；C 原备份与旧 F 副本在后续稳定期之前不得清理。
- 项目工作区不属于本任务，除非用户另行指定。

## 8. 交付与同步

- 先按协议核对仓库、分支、基线 SHA、远端 HEAD 与 executor；CHECKPOINT 领取必须有 HEAD == remote task/AH-P14-01 的同步证据。
- 本任务仅允许提交 .ai/tasks/AH-P14-01/、.ai/reports/AH-P14-01.md、.ai/evidence/AH-P14-01-validation.log、.ai/tasks/index.json。
- 只提交脱敏摘要，不上传本地完整清单。
- 不使用 git add -A；执行提交前检查全部待推历史与敏感信息；push 后 ls-remote 回读。
- 不改 main、不强推、不合并、不覆盖他端提交。
- 回执按协议记录 task_id、status、result、base_sha、artifact_sha、branch、changed、evidence、artifacts、sync、workspace_state、not_done、open_questions。receipt_sha 只写 TASK.md，不写入回执自身。
- 本轮执行完成即停止，等待上游独立审查，不自行启动搬迁。
| 2026-11-30 01:44 | CLAIMED | dsh | DSH claim: HEAD==origin/task/AH-P14-01 cc8cb47 |
| 2026-11-30 01:45 | RUNNING | dsh | DSH start: claimed, entering read-only inventory |
| 2026-11-30 02:38 | SUBMITTED | dsh | DSH commits ecf4c4d (inventory+report+log) / fdb7261 (RECEIPT.md), 2 ahead of origin 38dfe0c |
| 2026-11-30 22:53 | SUBMITTED | dsh | DSH submit: artifact_sha ecf4c4d, receipt_sha fdb7261; TASK→SUBMITTED, index→SUBMITTED/PARTIAL; push + remote readback pending |
| 2026-11-30 22:59 | SUBMITTED | dsh | DSH push verified: 38dfe0c..48b98e4 on origin/task/AH-P14-01, observed remote_head_sha 48b98e4899961fd876a1ec81419dc7cc7d3371d5 (deliverable push; this bookkeeping row follows) |