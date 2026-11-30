---
task_id: AH-P13-E
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: 39e350f2cb8a9ca2d075f6db655fda5fd051721e
receipt_sha: 72bf33af5c61d29259e2e280d44a269df299d928
reviewed_head: e999b977af8f6ad01c1a9f71d206b7b800672b0d
revision: R4
---
# R4 上游审查：只读复核与 Dream Skin 诊断接受（PARTIAL）
固定审查头 e999b977af8f6ad01c1a9f71d206b7b800672b0d。R4 成果至回执 1 提交、仅新增回执；回执至审查头 2 提交，仅更新脱敏验证日志、TASK 与索引。成果4个文件在允许范围；未发现运行时配置、ACL、数据库、主题备份或注册表改动。artifact/receipt SHA 与固定提交一致。未本机复跑；现场数据依据执行端报告与日志。
## R4 专项验收
- F 为活跃 Home、C 自记录时点后无业务写入：PARTIAL（执行端现场只读观察，非持续监控）。
- F ACL 宽泛主体 0、CodexSandboxUsers 只读、secrets 拒绝保留：PARTIAL（递归扫描证据，未独立复跑）。
- 102 条线程全部指向 F、0 条指向 C：PARTIAL（执行端只读统计；3 条历史空引用保留）。
- Dream Skin 错误定位到 Codex++ 2.9.0 内置 dream_skin.rs 备份身份保护：PASS（静态二进制字符串和模块归属）；迁移后 config 身份/路径变化与该拒绝机制高度吻合：PARTIAL；未找到备份文件或读取旧身份，根因未逐字证实。
- 未改配置/备份/数据库/ACL，未启动 Codex++、未强杀进程：PASS（Diff 与报告一致）。
## 原任务综合状态
AC-1 PASS（迁移资产、复制及路径问题有历史证据）；AC-2 PARTIAL（历史轮次未满足完整停机硬门，R4 不掩盖该偏差）；AC-3 PASS（复制结果和原件保留有报告证据）；AC-4 PARTIAL（数据库局部完整性证据存在，但3条空引用保留，且曾有一次 C 原会话追加）；AC-5 PARTIAL（F Home 已生效，但 Dream Skin 主题备份拒绝未修复）；AC-6 PARTIAL（新会话仅凭任务 ID读取协议有证，普通会话不上传有证）；AC-7 PARTIAL（CLI/DSH/Codex++写入 F 有证，桌面端、登录、长期记忆及成功 MCP/Skills 调用未完整验证）；AC-8 PASS（未改共享脚本/Registry、未安装或批量 Apply）；AC-9 PARTIAL（远端成果、回执、状态已核对，但未声称对所有历史提交完成独立秘密扫描）。总体 ACCEPTED/PARTIAL：迁移及只读诊断阶段可结束，不能宣称全量迁移或所有入口兼容 PASS。
## 后续边界
1. Dream Skin 最小可逆修复需要用户在 Codex++ UI 重应用主题/重建备份，或明确授权执行端操作；本轮未获得独立明确写入授权，故不自动改动。若暂不修复，CLI/DSH 的 F 单活可继续使用，Codex++ Dream Skin 恢复保持已知局限。
2. Codex A 的独立接手/复核仍是 AH-P13-A 原任务，状态不变；本次验收不替代它。
3. 不清理3条空引用、认证观察副本、C原件或旧F部分副本；不重复迁移、不恢复危险配置。
上游使用 GitHub API 读取和写回，未执行本机原生门禁；执行端现场事实均非上游本机实测。
## 前次审查历史（原文保留）
---
task_id: AH-P13-E
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 6b00983a74d39a0dc68506ef6a11803e276345ff
receipt_sha: 8c1edb29ad77de94fe9c058ae5202f4d7f10a722
reviewed_head: 535250ea30887c77fadbef0c9b329c360ad4f1bd
revision: R3
---
# 上游审查 R3
已读固定 R3 成果、专项授权、回执及日志，成果到审查头2提交、仅回执/任务/索引变化；成果4路径在范围内。证据为下游实际观测，未本机复跑。AC1/3/5/6/8 接受已证部分；AC2 未遵守完整停机硬门（托盘驻留非停机）；AC4 PARTIAL（7库 quick_check OK、3历史空引用、C原会话被追加一次）；AC7 PARTIAL（新/历史CLI、DSH及Codex++写F有证，桌面/登录/记忆/MCP成功读取未证）；AC9 PARTIAL，回执有远端证据但本轮不声称全历史扫描已独立通过。F权限加固、94条路径修正、默认workspace-write及规则修订具有实际价值，保留现状，不重跑迁移、不恢复危险配置、不清理3空引用或53份认证观察副本；不覆盖C文件。明确不接受未停机继续数据库修复的过程偏差，不能宣称全量迁移PASS。
## R4 最小下一步（doubao）
只读核实当前F活跃Home、C无业务写入、F权限和数据库路径；优先定位用户实际反馈 Codex++ 启动提示 Dream Skin theme backup belongs to a different config.toml 的配置路径/主题备份所属身份，确认是否与迁移后配置路径变动有关。仅调查当前入口及脱敏元数据，不读取凭据或会话正文，不自动恢复或覆盖配置、不删除备份、不改第三方代码、不开全权限。若发现需改动，提出具体最小可逆方案及备份边界；若原授权内只是已批准F配置的只读复核则直接完成。不得为未使用桌面入口反复测试；实际需要登录或完整停机，由用户自己操作，不能强杀或在未证实停机时继续修库。仅此任务授权路径、脱敏报告和固定回执，明确现有故障与迁移遗留的关系是否证实。无新增付费。保留此前审查和全部事故记录。

上游使用精确API路径写回，未执行本机原生门禁；执行端仍需按原协议执行。

## 前次审查（原文保留）
---
task_id: AH-P13-E
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: c5265aa604440fcef19fb0b7b03f9bb109060cff
receipt_sha: 03309fac970f305d6df6c736827080fae42f6b59
---
# 上游独立审查
固定审查 HEAD 745e60d75ef8f78e17ba577fa1cb9f253f77cae5。已读取远端实际交付、回执、任务与提交差异；未访问本机或复跑。

AC-1 PASS（现场复现 Win32 32，原 A 失败根因仍为推断）；AC-2 FAIL（任务明确要求无法确认静止即停止，但 DSH app-server 仍写入，复制期间 WAL 变化，切换后 C 侧24文件变化，75秒采样不能替代停机）；AC-3 PASS（按报告新目录、复制退出1、原件和旧副本保留）；AC-4 FAIL（报告明确 auth.json 原样经文件系统复制，违反禁止手工复制认证材料，未打印/上传并不等于合规；/COPY:DAT 不保留源安全ACL，目标敏感目录 ACL 未提供同等保护证据；45库 quick_check 仅证明局部结构健康）；AC-5 PARTIAL（CLI 临时及用户级路径测试有记录，但前置停机/凭据门禁未满足，C/F 双活）；AC-6 PARTIAL（真实新会话证据有价值，首轮沙箱失败，第二轮完整访问且追加只读约束，不等于默认权限下任务ID独立触发；未交脱敏新增规则文本）；AC-7 PARTIAL（MCP OAuth警告仅证明加载，Skills存在不等于运行；历史resume、记忆访问、桌面、Codex++尚未证实）；AC-8 PASS（共享资产未改，实际差异范围合规）；AC-9 PARTIAL（5个提交及6个变更文件已核对，当前差异无实际本机绝对路径匹配；扫描原始证据和回执executor/三SHA结构仍不充分，remote_head_sha是旧RUNNING观测）。合计3 PASS /4 PARTIAL /2 FAIL。报告时间范围与提交时刻不一致，请以真实记录澄清。
R1：立即停止进一步迁移、登录复用和配置切换；保留 C/F 两端及新会话，不删除、不覆盖、不主动关闭 DSH、不强杀、不提权。请用户在本机确认实际活跃客户端及当前 Home，未解决双活和凭据安全之前不把 F Home 标为已批准生产环境。先只读核对目标 ACL（尤其认证及敏感目录，勿读凭据正文）、复制范围、可能存在的其他秘密文件类别；只报告类别与状态，禁止公开路径和内容。若需要用户正常关闭 DSH、撤销用户级变量、重新认证、隔离或清理复制的认证文件，分别提出受控方案，由用户明确批准；不自行删除或移动。建议以用户保存并正常退出所有相关写入进程后建立一致性边界，认证材料不手工复制，必要时用户自行官方认证；保全 F 新增会话，不盲回灌 C。检查目标 ACL 等效性、DB快照一致性及实际历史恢复；真实 CLI/桌面/Codex++各自识别 Home、Skills/MCP只读验证与默认沙箱最小权限，完整访问不作为默认解决方案。Codex A 后续独立验收保留，不接管当前迁移修订或改其分支。按原任务范围交付修订与真实回执，不强推、不改 main。
