---
task_id: AH-P14-02
issuer: chatgpt
executor: dsh
objective: "在 AH-P14-01 只读盘点基础上，定向核验豆包桌面端 C 盘用户数据的官方迁移/安全回收可能性，以及 Codex Desktop MSIX 向 F 盘迁移的 Appx 卷前提；形成最小可执行、可回滚方案，本轮仍不搬迁或清理"
base_commit: 319ca1c204d9a0e2fcac6b6de8b6e13077fad02b
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/319ca1c204d9a0e2fcac6b6de8b6e13077fad02b/.ai/tasks/AH-P14-01/TASK.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/319ca1c204d9a0e2fcac6b6de8b6e13077fad02b/.ai/tasks/AH-P14-01/INVENTORY-SUMMARY.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/319ca1c204d9a0e2fcac6b6de8b6e13077fad02b/.ai/reports/AH-P14-01.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/319ca1c204d9a0e2fcac6b6de8b6e13077fad02b/.ai/tasks/AH-P14-01/REVIEW.md"
  - "https://learn.microsoft.com/en-us/windows/msix/package/package-volumes"
  - "https://learn.microsoft.com/en-us/powershell/module/appx/move-appxpackage?view=windowsserver2025-ps"
  - "https://www.doubao.com/legal/privacy"
  - "https://www.doubao.com/download/desktop"
allowed_scope:
  - .ai/tasks/AH-P14-02/
  - .ai/reports/AH-P14-02.md
  - .ai/evidence/AH-P14-02-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - "main、AH-P14-01、AH-P13-E、AH-P13-A 及其他任务分支；不改写历史报告或回执"
  - "任何实际移动、复制、删除、剪切、重命名、覆盖、压缩归档或清理本机文件/目录"
  - "关闭、启动、重启或终止 Doubao、Codex、Codex++、DSH 等进程"
  - "Add-AppxVolume、Set-AppxDefaultVolume、Move-AppxPackage（包括不带 WhatIf 的调用）、Windows Apps Move、应用安装/卸载/修复安装"
  - "任何注册表、环境变量、ACL、所有权、快捷方式、配置、目录联接、符号链接或系统设置写入"
  - "读取、打印、哈希、复制、导出或上传 Cookie、auth、token、凭据、登录材料、私人会话/聊天/记忆正文、数据库表内容或日志正文"
  - "全盘扫描、跟随未知重解析点、逆向破解/反编译豆包客户端、安装新依赖、修改 Skills/MCP/Registry/共享脚本"
  - "公开仓上传真实绝对路径、用户名、机器标识、私人数据、日志内容或凭据"
depends_on:
  - AH-P14-01
deliverables:
  - .ai/tasks/AH-P14-02/RECEIPT.md
  - .ai/tasks/AH-P14-02/INVENTORY-DELTA.md
  - .ai/reports/AH-P14-02.md
  - .ai/evidence/AH-P14-02-validation.log
acceptance:
  - "AC-1 仅针对 AH-P14-01 已发现的有限候选路径复核当前元数据、占用、活动/锁定状态；不全盘扫描，不读取文件正文"
  - "AC-2 豆包：查证官方客户端/安装器是否支持自定义 User Data 路径；只读提取运行参数中明确的数据目录开关并过滤其他参数；无官方证据时标 UNKNOWN，不把 Chromium 通用参数当作豆包官方支持"
  - "AC-3 豆包：仅对 sdk_storage/log、update、gecko_cache、aha、Cache/Code Cache 等候选统计文件数、字节、扩展名类别、mtime、活动占用；不读取日志正文/数据库/登录资料；区分可再生成、可归档、不可判定"
  - "AC-4 Codex Desktop：只读核验 F 盘文件系统/固定或可移动属性、当前 Appx volumes/default volume、目标包与框架包元数据；给出 Add-AppxVolume 与 Move-AppxPackage 官方流程的适用前提和限制，不执行任何 Appx 状态变更"
  - "AC-5 给出按实际证据排序的候选方案、理论可释放空间、必须保留的回滚副本、净释放估算、停机与验证步骤、回滚草案；不把理论容量当作已释放"
  - "AC-6 全程 READ_ONLY：前后元数据证明未修改文件、进程、配置、注册表、环境变量、ACL、Appx volumes 或默认卷"
  - "AC-7 公开交付脱敏；本地精确路径与完整命令输出仅留本地，不同步"
  - "AC-8 结果明确区分已证实、推断、未知；若没有安全且官方支持的路径，提出最小用户决策点，不擅自采用 junction/symlink"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PASS
branch: task/AH-P14-02
issue: none
claimed_by: dsh
claimed_at: "2026-12-01T00:05:53-06:00"
artifact_sha: 73afbcb1faf7f024622d4261586e6008d5814b52
receipt_sha: 0e7bee0603fefe27179e520c4f918d65631fe2e9
head_sha: 73afbcb1faf7f024622d4261586e6008d5814b52
updated_at: "2026-12-01T14:43:37+08:00"
---




# AH-P14-02 · C 盘低风险空间释放可行性复核

## 背景
AH-P14-01 已完成只读盘点并由上游 ACCEPTED/PARTIAL。当前最大候选是豆包 User Data；其中包含日志、更新包、运行时、Chromium 用户资料和登录状态，不能整目录搬动。Codex Home 与 DSH Home 已在 F；C 侧 Codex 原 Home 是必须保留的回滚材料。Codex++ 的小状态目录占用收益极低。Codex Desktop 的 MSIX 主包、框架与包数据在 C，原盘点时 F 不是已注册 Appx 卷。

## 上游已完成的公开资料核验
- Microsoft 官方文档说明：Appx package volume 需要由 Package Manager 识别并挂载；可用 Add-AppxVolume 注册卷；Move-AppxPackage 将包移至目标 AppxVolume，并同时移动应用数据。此流程涉及系统状态，本任务只核验前提，不执行。见 context_refs。
- 豆包官方桌面下载页与隐私政策确认 PC 客户端与本地 Cookie/缓存相关行为，但目前未找到官方 Windows 桌面版 User Data 迁移/自定义路径说明。豆包插件开发者的 clearStorage API 标注 PC 不支持，且仅作用于插件自己的缓存，不可当作桌面客户端 User Data 清理方案。
- 通用 Chromium/Electron 参数（例如 --user-data-dir）不自动等于豆包支持；必须现场发现客户端真实启动参数/官方说明，不可自行猜测。

## 执行目标
本轮只做定向只读复核，为之后可能的单项用户批准提供证据。优先复核豆包约 2.25 GiB 日志候选、约 0.79 GiB 更新包候选，以及 Appx F 卷可行性；对用户资料、凭据与会话不做内容访问。若目标目录活动或无法确认可再生成性，标 UNKNOWN，不以“文件名像 cache/log”作为可删除依据。

## 执行步骤
1. 先验证远端依赖 AH-P14-01 当前仍 ACCEPTED，领取前确认本任务分支 HEAD 与远端一致；只在本任务分支操作。
2. 读取 F 盘卷类型/文件系统/固定盘属性与当前 Appx volume 清单，仅读取 Get-AppxVolume、Get-AppxDefaultVolume、Get-Volume、Get-AppxPackage 等信息。不得运行 Add/Set/Move 命令；不得改默认安装卷。
3. 在 AH-P14-01 已列出的豆包目录范围内重采样文件元数据。只统计名称类别、扩展名、大小、mtime 与当前句柄/活动状态；不打开文件正文、不读取 SQLite、不枚举 Cookie/登录数据库。
4. 只读检查豆包进程参数时，仅解析并输出 --user-data-dir 等明确路径参数；对其余参数整体丢弃，不记录完整命令行，避免意外采集 token/URL。
5. 查证厂商官方资料及应用设置中是否存在受支持的数据目录设置；若没有证据，明确标 UNKNOWN。不得反编译、破解或修改客户端。
6. 汇总每个候选的理论可释放空间、必须保留的数据/回滚副本、净释放估算与风险；提供下一阶段最小动作草案，不执行。

## 停止条件
遇到需要管理员提权、修改系统设置、关闭应用、打开私人数据/数据库/日志正文、跟随未知联接或无法过滤敏感命令行参数时，立即停止对应检查并标 UNKNOWN。

## 同步与交付
只提交本任务允许路径中的脱敏摘要和日志。任何真实路径、原始进程命令行、日志正文、Cookie/Token、私人会话内容均不得进入远端。按 CHECKPOINT 协议完成预检、历史扫描、推送 URL 校验、显式暂存、提交、推送与 ls-remote 回读。执行报告不得把只读复核写成迁移完成。
| 2026-12-01 00:05 | CLAIMED | dsh |  |
| 2026-12-01 00:07 | RUNNING | dsh |  |
| 2026-12-01 14:43 | SUBMITTED | dsh |  |