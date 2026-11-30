---
task_id: AH-P13-E
issuer: chatgpt
executor: doubao
objective: "Codex 用户数据 F 盘离线迁移与新会话接入验证"
base_commit: ab0e8d0737c14febdb0abc2f73e37aea68bb56b4
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/ab0e8d0737c14febdb0abc2f73e37aea68bb56b4/.ai/tasks/AH-P13-A/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/ececcb6bbe4880ae8c33f1cd84585d457d88b756/.ai/tasks/AH-P13-A/MIGRATION_REPORT.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/ececcb6bbe4880ae8c33f1cd84585d457d88b756/.ai/reports/AH-P13-A.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/ab0e8d0737c14febdb0abc2f73e37aea68bb56b4/docs/collab/COLLAB_PROTOCOL_v1.2.md"
allowed_scope:
  - .ai/tasks/AH-P13-E/
  - .ai/reports/AH-P13-E.md
  - .ai/evidence/AH-P13-E-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - "main、AH-P13-A 原任务分支、其他执行端成果"
  - "删除或覆盖 C 盘原数据及现有 F 盘部分副本、强制终止进程、管理员提权、卷影副本、未经批准的目录联接"
  - "凭据读取/导出/上传、私人会话正文、批量安装技能、修改共享注册表或脚本"
depends_on: []
deliverables:
  - .ai/tasks/AH-P13-E/RECEIPT.md
  - .ai/reports/AH-P13-E.md
  - .ai/evidence/AH-P13-E-validation.log
  - .ai/tasks/AH-P13-E/HANDOFF.md
acceptance:
  - "AC-1 复用 A 的迁移清单，定位 robocopy 9 的实际失败类别与错误码，检查空间、ACL、重解析点及目标冲突"
  - "AC-2 用户授权正常关闭 Codex CLI、桌面和 Codex++，保存工作并确认无相关数据写入进程，禁止强制终止"
  - "AC-3 使用独立前台进程将核心资产复制至全新 F 盘候选目录，原 C 盘及旧 F 部分副本均保留"
  - "AC-4 数据库一致性及目标完整性验证，保留会话、记忆、配置、Skills 与 AGENTS，凭据安全边界"
  - "AC-5 仅在隔离新进程验证通过后进行必要用户级路径切换，记录精确回滚"
  - "AC-6 新环境 AGENTS 最小增量接入，真实 Codex 新会话仅凭任务 ID 读取规则；普通任务不上传"
  - "AC-7 验证历史会话、实际 Skills、MCP、原生登录与 Codex++ 兼容、新写入实际落在 F 盘，未覆盖项诚实标注"
  - "AC-8 不修改共享脚本/Registry，不安装、不批量 Apply，保留 Codex 后续独立验收与接手任务"
  - "AC-9 全待推历史扫描、脱敏证据、三 SHA、远端回读及 main 不变"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-P13-E
issue: none
supersedes: 
claimed_by: doubao
claimed_at: "2026-11-29T20:39:41+08:00"
artifact_sha: 39e350f2cb8a9ca2d075f6db655fda5fd051721e
receipt_sha: 72bf33af5c61d29259e2e280d44a269df299d928
remote_head_sha: f806b6f2d3f42057904a435391978e8fd0a16e6a
head_sha: 39e350f2cb8a9ca2d075f6db655fda5fd051721e
updated_at: "2026-11-30T14:52:00+08:00"
---











# AH-P13-E · 离线迁移与新环境验证

## 授权和范围
用户本轮明确批准正常关闭 Codex/Codex++ 后由豆包负责离线迁移，保留 C 盘原件，不删除、不覆盖、不上传凭据，迁移后验证真实新会话与 AI-Hub 接入。固定 A 的 R1 审查 ab0e8d0737c14febdb0abc2f73e37aea68bb56b4 为技术基线；A 仍 CHANGES_REQUESTED，不伪称验收、不改其 executor/claimed_by 或原成果。此为独立可并行任务，不以 A ACCEPTED 为硬依赖（否则形成循环阻塞）。本机只允许正常停机、非破坏性复制到新 F 目录、必要且可回滚的 Codex 用户级路径配置及目标 AGENTS 最小追加、受控验证；不触碰其他应用或共享主副本。先按 CHECKPOINT 门禁领取并远端回读，确认 A 当前没有活跃写入且用户已保存工作；若有未保存会话，提示用户保存并正常关闭，等待其现场操作，绝不强关。不得关闭豆包、DSH 或无关进程。

## 1. 只读预检
复用 A 的本地清单及原始日志，重新核对当前源端和 F 盘部分副本，定位 robocopy=9 的具体错误类别/Windows 错误码（8+1，不是单纯锁定证据）。检查空间、ACL、目录冲突、重解析点、链接目标、长路径、动态文件及必要数据库；敏感原始日志只留本机。记录实际宿主 CLI、桌面、Codex++ 的版本、启动方式及 CODEX_HOME 三态；不读取或哈希认证文件内容。源端原统计 10030 文件/1150.77 MiB、部分副本 9929 文件/845.89 MiB 仅历史观察，以现查为准。既有 F 目录不覆盖、不删除，创建独立空候选目录（路径以现场既有布局为准），保留旧部分副本并明确不可用于启动。空间不足则 BLOCKED，不清理其他资产。

## 2. 正常停机与离线复制
先提示保存当前会话/未提交工程成果及关闭入口，正常退出 Codex CLI、桌面客户端及 Codex++，确认相关进程及写入句柄已释放；无法确认静止就停止，禁止 taskkill /F、Stop-Process -Force、关闭不相关进程或使用管理员绕过。豆包自身独立前台 PowerShell 执行，不依赖被关闭的 Codex。复制核心用户资产（会话及归档、记忆、AGENTS、Skills、非敏感配置、必要数据库、自建脚本及实际依赖的用户数据），应用安装组件原位保留；通用 Agents 根、插件缓存另列清单，不盲合并或移动，不改变加载优先级。不得执行 /MIR /PURGE /MOVE、剪切、源目录改名、覆盖已有目标文件、盲跟随链接；链接如需重建另报批准，暂用安全明确的复制边界。若再次出现复制错误，停止并报告，不反复试错。可重建缓存若拟排除须先明确依据、影响和恢复方式并请用户批准；不得自行排除核心资产。

## 3. 完整性与凭据
核心数据在所有相关进程停止后做一致性复制或宿主支持的快照；SQLite 按实际 WAL/SHM 状态处理，目标库 quick_check/必要 integrity_check 与会话索引对照，不在源库执行写操作。比较源/目标文件数量、字节、非敏感哈希和遗漏清单；数据库若经一致性备份可比较逻辑完整性，不要求字节哈希相同。权限及 ACL 不得放宽，F 盘必须为用户受控本地位置。认证文件、含秘密的配置或令牌只允许宿主支持的安全引用/原位保留机制，禁止读取、解密、导出、打印、上传或手工复制认证材料；如必须重新认证，提示用户自行在官方入口完成并单独确认，不代输、不采集凭据。对含敏感数据的数据库不导出正文；完整性检查仅返回状态。不能安全迁移的资产列 BLOCKED，不宣称全量完成。

## 4. 切换及回滚
优先在独立新进程设置临时 CODEX_HOME 指向通过完整性验证的 F 候选目录，验证实际宿主支持；禁止先设置机器级变量或修改系统组件。保留原用户级环境变量值（包括未设置状态）、原启动方式和配置，记录还原命令。确认真实 CLI/桌面/Codex++ 分别识别目标；允许仅在已实测通过且无冲突的入口持久化必要用户级路径配置，不覆盖原配置正文。若某入口不支持，保留 C 原入口并报告 PARTIAL，不强制目录联接、不修改第三方包装器内部代码。避免 C/F 双活写入，切换后标记唯一活跃 Home；回滚时先停新进程，恢复原路径，保留 F 新增会话并说明数据差异，禁止直接覆盖 C 或盲同步回去。不得清理 C 原件或旧 F 部分副本。

## 5. 新会话及 AI-Hub 验证
在目标 Home 上核对原 AGENTS 字节和规则，保留全文，备份后仅追加经批准的 AI-Hub 常驻区块（A 任务正文及 R1）；有同名区块/冲突先停，不覆盖。复用实际存在的 memory/INDEX、skills/_registry.json、taskctl、github-checkpoint-sync 与固定 v1.2 协议。新 Codex 会话仅给任务 ID，要求只读识别仓库、远端任务、执行端及状态；不得让 Codex 领取豆包本任务或他端任务。另起普通非协作会话验证无自动上传。由真实 Codex 新进程/会话产生证据，不由豆包模拟其回答；必要时请用户在本机打开新会话，无法取得真实证据标 PARTIAL。验证历史会话可打开但不输出私人正文、长期记忆可访问、AGENTS 实际加载、Skills 可见/安全合成调用、MCP 安全只读可用、登录状态及 Codex++ 兼容、新会话和数据实际写入 F 而非 C。不得为了验证进行高成本模型调用或有副作用的 MCP 操作，需额外付费或授权时先报告。共享 Sync-Skills.ps1 的 CODEX_HOME 硬编码修正、Registry 来源更新、同名 Skill 定版仅列后续提案，不执行 Apply 或修改主副本。完整备用接手演练仍属 Codex A 后续 R1，豆包只交环境接手证据，不替代 A 验收。

## 6. 交付
报告实际失败原因（若未确定标假设）、新旧数据清单统计、验证命令与退出码、数据库一致性、原件不变证明、路径切换/回滚验证、未覆盖入口和下一步。HANDOFF.md 给 Codex A 固定成果 SHA、已完成/未完成、当前活跃 Home 的脱敏标识、是否停止写入、测试证据及安全边界。真实本机路径、私人内容、认证资料、完整备份清单留本地；公开报告仅角色占位符。特别吸取 P13-B/C 的脱敏失败：提交前检查全部新增文件，推送前逐个扫描所有待推 commit（包括成果、回执、状态），禁止仅扫描 start 前历史；发现敏感路径不得推，修订须在尚未公开的本地历史安全处理或停止报告，不强推远端。复用 precheck/history-scan、人工复核、URL 唯一且 fetch=push、非快进停。三 SHA 及标准回执，远端回读后 SUBMITTED，main 保持不变。不修改 A 分支、不合并 main、不强推、不新增定时任务。未实际完成的验收标 PARTIAL/BLOCKED。

- AC-1：复用 A 的迁移清单，定位 robocopy 9 的实际失败类别与错误码，检查空间、ACL、重解析点及目标冲突。
- AC-2：用户授权正常关闭 Codex CLI、桌面和 Codex++，保存工作并确认无相关数据写入进程，禁止强制终止。
- AC-3：使用独立前台进程将核心资产复制至全新 F 盘候选目录，原 C 盘及旧 F 部分副本均保留。
- AC-4：数据库一致性及目标完整性验证，保留会话、记忆、配置、Skills 与 AGENTS，凭据安全边界。
- AC-5：仅在隔离新进程验证通过后进行必要用户级路径切换，记录精确回滚。
- AC-6：新环境 AGENTS 最小增量接入，真实 Codex 新会话仅凭任务 ID 读取规则；普通任务不上传。
- AC-7：验证历史会话、实际 Skills、MCP、原生登录与 Codex++ 兼容、新写入实际落在 F 盘，未覆盖项诚实标注。
- AC-8：不修改共享脚本/Registry，不安装、不批量 Apply，保留 Codex 后续独立验收与接手任务。
- AC-9：全待推历史扫描、脱敏证据、三 SHA、远端回读及 main 不变。
| 2026-11-28 15:21 | CLAIMED | doubao |  |
| 2026-11-28 15:33 | RUNNING | doubao |  |
| 2026-11-28 15:37 | SUBMITTED | doubao |  |

| 上游审查 | CHANGES_REQUESTED | chatgpt | PARTIAL；见 REVIEW.md；原回执保留 |
| 2026-11-28 15:51 | RUNNING | doubao |  |
| 2026-11-28 15:51 | SUBMITTED | doubao |  |

| 上游审查 | CHANGES_REQUESTED | chatgpt | R2：只读核查认可，等待安全处置授权；见 REVIEW-R2.md |
| 2026-11-28 15:58 | RUNNING | doubao |  |
| 2026-11-29 20:23 | SUBMITTED | doubao |  |
| 2026-11-29 20:25 | CHANGES_REQUESTED | chatgpt | 本轮审查及定向下一步见 REVIEW.md。 |
| 2026-11-29 20:40 | RUNNING | doubao | R4 start: read-only verify and Codex++ theme-backup diagnosis |
| 2026-11-29 20:46 | SUBMITTED | doubao |  |
| 2026-11-30 14:52 | ACCEPTED | chatgpt | R4 只读复核与 Dream Skin 诊断接受，整体 PARTIAL；见 REVIEW.md。 |
