---
task_id: AH-P12-B
issuer: chatgpt
executor: dsh
objective: "DSH 双向协作受控接入与 AGENTS 常驻交付规则升级"
base_commit: fc0378f6a4bc710e9341f08b84e9a370831096f5
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/docs/collab/DSH_ADAPTER_NOTES.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/docs/collab/templates/TASK.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/docs/collab/templates/RECEIPT.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/adapters/shared/taskctl.ps1"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/adapters/doubao/history-scan.ps1"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/.ai/tasks/AH-P12-A/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/.ai/evidence/p12a-validation.log"
allowed_scope:
  - .ai/tasks/AH-P12-B/
  - .ai/reports/AH-P12-B.md
  - .ai/evidence/
  - .ai/tasks/index.json
  - adapters/dsh/
forbidden_scope:
  - main
  - "私人知识库、凭据、会话数据、完整私人 AGENTS.md"
  - "其他执行端工作区及共享协议原件"
depends_on:
  - AH-P12-A
deliverables:
  - .ai/reports/AH-P12-B.md
  - .ai/tasks/AH-P12-B/RECEIPT.md
  - .ai/evidence/
acceptance:
  - "AC-01 确认实际 AGENTS 加载机制，备份并保留旧规则"
  - "AC-02 新 DSH 会话实际加载并触发规则"
  - "AC-03 仅凭 ID 定位远端任务"
  - "AC-04 枚举远端分支并读取摘要，不依赖 main"
  - "AC-05 核验角色、依赖批准版本及范围"
  - "AC-06 领取记录推送及 ls-remote 固定 SHA 回读后才 RUNNING"
  - "AC-07 双 clone 同一 PENDING 基线竞争，败方零实际执行"
  - "AC-08 复用已有 Skill 完成模拟成果"
  - "AC-09 已授权任务无需再次提醒即可远程交付"
  - "AC-10 成果、回执、三 SHA 与索引可回读"
  - "AC-11 NONE 模式无远程写入"
  - "AC-12 普通任务无上传"
  - "AC-13 模拟敏感数据及 URL 不一致被拒"
  - "AC-14 读取 CHANGES_REQUESTED 并定向返工"
  - "AC-15 不影响 Vault、他端工作区或 main"
  - "AC-16 不新增独立 Skill，例外须提供证据"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-P12-B
issue: none
supersedes: 
claimed_by: dsh
claimed_at: "2026-11-28T02:50:04+08:00"
artifact_sha: c63e9cf9e65e1aa8c3ea963e6148fe75ed54a7e0
receipt_sha: 940d2bccbed464e6fef682187634ac07303aee15
remote_head_sha: 56ec982d7714840d608c2805eef6d388a72756f2
head_sha: c63e9cf9e65e1aa8c3ea963e6148fe75ed54a7e0
updated_at: "2026-11-28T03:26:00+08:00"
---




# AH-P12-B · DSH 双向协作接入

## 目标与授权
用户明确要求发布本任务、升级 DSH 实际生效的 AGENTS.md，并允许按现有 CHECKPOINT 门禁将本任务脱敏成果交付至指定公开协作仓独立分支。仅限本任务，不是未来所有任务的无限上传授权。依赖 AH-P12-A 已有条件 ACCEPTED/PARTIAL，固定批准版本为 fc0378f6a4bc710e9341f08b84e9a370831096f5。仅受控接入，不宣告生产上线。不得合并 main。

## 环境审计与本地范围
定位实际 DSH Home、AGENTS.md 加载机制、现有 Skills、github-checkpoint-sync r2、AI-Hub 工作区与 Git 权限；历史路径不得代替检测。允许在本地备份并增量修改实际生效的 AGENTS.md、必要的 DSH 专属适配配置或编排脚本及隔离测试目录；先记录实际路径和范围，不覆盖共享协议或其他端文件，不批量升级 Skills。公开仓只提交上列允许路径内的脱敏资产，不能上传完整私人 AGENTS.md 或本地绝对路径、私人笔记、用户画像、会话记录、凭据。不得新增后台轮询、安装依赖、改系统设置。

## AGENTS.md 常驻规则
合并以下短规则，不重复全文协议，保留现有用户指令：
1. 当用户给出 AI-Hub 任务 ID 或明确跨 AI 协作任务时，自动定位远端任务分支并加载批准版本协议及 TASK/REVIEW、必要上下文。
2. 核对 issuer/executor/claimed_by、状态、依赖、固定版本和授权范围。优先复用既有 Skills，不重复上游研究。
3. 对明确授权 CHECKPOINT 的任务，远程领取、交付成果文件、回执、测试证据、状态更新及回读是完成任务的组成部分，无需用户再次提醒上传。
4. 任务完成时返回简短 ID、结果、Commit SHA、成果链接和阻塞；不得只聊天宣称成功。上游才有权 ACCEPTED。
5. 普通对话、非协作任务及 NONE 模式不上传。授权不足、门禁失败或网络不可用时本地保留并报告；绝不伪造交付。
6. 公开协作仓只容纳脱敏工程成果。私人知识资产只按独立私有仓专项授权处理。
AGENTS 仅保存触发规则和协议入口；修改前备份，检测冲突，在新会话验证实际加载。先做安全测试，未通过不得启用真实任务自动交付。

## 任务发现与领取
复用 taskctl v1.2 remote/show；按 ID 直接定位 task/<id>，枚举 task/* 后读取固定 SHA 的 TASK 摘要。多个待办优先级不明则不自行全执行。依赖使用批准的远端版本，不信任脏工作区。CHECKPOINT：fetch、核对最新远端 HEAD、claim、提交领取记录、经门禁非强制推送、ls-remote 获取真实远端 SHA、固定 SHA 回读 claimed_by=dsh 且状态 CLAIMED，成功才 RUNNING。-SyncVerified 不是领取成功证明。竞争失败立即停止，不执行实际工作，不覆盖或强推。双 clone 从同一 PENDING 基线分别尝试，证明确实只有胜方开工。NONE 仅本地保证。

## 交付和安全
复用现有 github-checkpoint-sync；优先直接引用固定版本 history-scan，不重复实现。每次写入远端前校验白名单、precheck、history-scan、唯一授权 push URL、fetch/push 一致性、可见性、独立分支。不得自动合并 main、强推、清理或提交他端改动。先成果 commit，再回执 commit，再状态及索引更新；artifact_sha 指成果，receipt_sha 只在 TASK.md 外部记录，remote_head_sha 为带时间的真实观测，保存推送后 ls-remote 证据，禁止自引用。远端回读文件内容和 SHA。若协议脚本不足，仅最小修改 DSH 编排层并报告；不擅改共享协议。测试用模拟数据，公开仓不得存真实敏感数据。

## 上下文控制
常驻规则短小；普通任务不加载整套协议。协作任务按摘要、必要协议、相关 Skill、固定引用逐层加载，不默认扫描整个 Vault 或仓库。记录新增规则长度和实际加载策略。

## 验收
- AC-01：确认实际 AGENTS 加载机制，备份并保留旧规则；记录命令、退出码、回读证据或明确未覆盖。
- AC-02：新 DSH 会话实际加载并触发规则；记录命令、退出码、回读证据或明确未覆盖。
- AC-03：仅凭 ID 定位远端任务；记录命令、退出码、回读证据或明确未覆盖。
- AC-04：枚举远端分支并读取摘要，不依赖 main；记录命令、退出码、回读证据或明确未覆盖。
- AC-05：核验角色、依赖批准版本及范围；记录命令、退出码、回读证据或明确未覆盖。
- AC-06：领取记录推送及 ls-remote 固定 SHA 回读后才 RUNNING；记录命令、退出码、回读证据或明确未覆盖。
- AC-07：双 clone 同一 PENDING 基线竞争，败方零实际执行；记录命令、退出码、回读证据或明确未覆盖。
- AC-08：复用已有 Skill 完成模拟成果；记录命令、退出码、回读证据或明确未覆盖。
- AC-09：已授权任务无需再次提醒即可远程交付；记录命令、退出码、回读证据或明确未覆盖。
- AC-10：成果、回执、三 SHA 与索引可回读；记录命令、退出码、回读证据或明确未覆盖。
- AC-11：NONE 模式无远程写入；记录命令、退出码、回读证据或明确未覆盖。
- AC-12：普通任务无上传；记录命令、退出码、回读证据或明确未覆盖。
- AC-13：模拟敏感数据及 URL 不一致被拒；记录命令、退出码、回读证据或明确未覆盖。
- AC-14：读取 CHANGES_REQUESTED 并定向返工；记录命令、退出码、回读证据或明确未覆盖。
- AC-15：不影响 Vault、他端工作区或 main；记录命令、退出码、回读证据或明确未覆盖。
- AC-16：不新增独立 Skill，例外须提供证据；记录命令、退出码、回读证据或明确未覆盖。

## 交付与停止
适配报告、脱敏 AGENTS 变更摘要、复用/修改 Skills 清单、测试证据、验收矩阵、标准回执及固定 SHA。模拟任务如需远程测试，仅使用经本任务授权的 task/AH-P12-B 专用范围；其他分支或仓库须另获授权，双 clone 竞争可用本地裸仓。完成后置 SUBMITTED，等上游复审。发现授权冲突或不可满足门禁则 BLOCKED 或本地保留，不扩大范围。

## 状态记录
| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-11-28 02:46 | PENDING | chatgpt | 用户授权发布 |
| 2026-11-28 02:50 | CLAIMED | dsh |  |
| 2026-11-28 02:50 | RUNNING | dsh |  |
| 2026-11-28 03:12 | SUBMITTED | dsh |  |
| 上游复审 | ACCEPTED | chatgpt | PARTIAL; controlled pilot only; see REVIEW.md |
