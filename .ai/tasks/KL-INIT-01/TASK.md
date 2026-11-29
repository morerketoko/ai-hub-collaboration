---
task_id: KL-INIT-01
issuer: chatgpt
executor: doubao
objective: "部署可持续更新的本地优先学习实验室，建立独立私有项目、正常更新入口与实际作答回流"
base_commit: c0f39cf1d653f41acd7a93ff6e77d4d941e10767
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/5ffa6e7ac8d59a322240ba54c6745b5fb1e7c36d/.ai/tasks/KH-KG-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b5955a667e9cfb5ea382cdab959a8cf5e11389d8/.ai/tasks/KH-NOTE-02/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/skills-inventory.json"
allowed_scope:
  - .ai/tasks/KL-INIT-01/
  - .ai/tasks/index.json
  - .ai/reports/KL-INIT-01.md
  - .ai/evidence/kl-init-01-validation.log
forbidden_scope:
  - "公开私人数据、旧HTML原件及其云凭据、原始Obsidian修改、KG成绩/调度/历史写入、Atlas反向导入、新付费服务、外网端口、新定时器、权限扩大、main合并或强推、覆盖已有资产"
depends_on:
  - KH-NOTE-02
  - KH-KG-01
  - KH-AUTO-01
deliverables:
  - .ai/tasks/KL-INIT-01/RECEIPT.md
  - "独立 private morerketoko/knowledge-lab 项目：固定运行分支 lab-live，源码、内容、记录分离；本地一键更新启动器"
acceptance:
  - "AC-1 创建独立private仓（如同名已存在先读且不覆盖），上游GitHub可读写运行分支；若连接器未获访问，只报告真实最小阻塞"
  - "AC-2 复用seed，真实浏览器可打开考试、错题、速算、比例实验；提交有真实用时、信心、答案、思路、正确性，刷新保留且可导出；测试记录隔离不混入真实学习"
  - "AC-3 从现有已验收入库的私有源笔记复用真实错题、可用考试候选及卡片关联，稳定ID，检查数学答案；不重复研究、不将候选写成已作答"
  - "AC-4 正常启动自动检查更新，离线仍可使用；以受控一次内容变更验证更新不丢本地历史；建立实际作答文件私有回流，按ID去重"
  - "AC-5 一条日常使用入口、固定代码/内容SHA及实际回执，明确自动回流是否成立；无需新平台、长期二次维护或额外审批"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/KL-INIT-01
issue: none
claimed_by: doubao
claimed_at: "2026-11-29T20:11:11+08:00"
artifact_sha: c73242dc605d8ecc610bcd297d7ee9f3bde7ae5b
receipt_sha: 868cfdd26bd4a9d18909a9a1a3264ceb88273c8f
remote_head_sha: 868cfdd26bd4a9d18909a9a1a3264ceb88273c8f
head_sha: c73242dc605d8ecc610bcd297d7ee9f3bde7ae5b
updated_at: "2026-11-29T20:27:19+08:00"
---



# Knowledge Lab V0.1 一次性部署
用户批准上游提出的本地优先站点、ChatGPT日常内容/代码演化与私有回流方案。上游已经实现可独立运行的脱敏种子（seed/），直接使用，不要求执行端重写或重新研究。连接器未提供新建仓库动作，且目标仓查询返回404；执行端用既有 gh / github-checkpoint-sync、html / frontend-design、obsidian-markdown能力初始化。检查账户与可见性，只在明确新建且为private的目标仓初始化（不得改已有仓可见性）；以空仓首个正常提交建立专用 lab-live 运行分支，不合并/覆盖任何已有main。若平台需要初始化默认分支，使用新仓 lab-live 作默认分支，不能推已有main。真实仓身份、运行分支、固定SHA回执；现有账号访问不足才请用户处理最小连接权限，不改全局授权。
本任务明确授权仅新增独立项目内文件和该项目专用本地目录，真实数据仅 private 项目中最小必要学习内容和Lab实际作答（不复制全库，不上传旧COS配置/代码/凭据/任意本地路径）。公开只seed和脱敏工程回执。旧HTML含明文云密钥且存在任意JS解析、整包覆盖风险，完全不沿用，不执行原件、不访问旧云端；用户自行轮换旧密钥。不要迁移旧数据库，等真实需要。 
先从已验收 KH-NOTE-02 的主笔记和两条错题本地原件或已批准私有交付包读取，依现有来源保留原始实际作答和AI候选边界，导出最小 JSON 到新私有仓 content/。6道候选如适合 choice/number 则录入；开放解释题没有自动判分依据的保留原笔记关联，不强塞。11张候选保留在Obsidian/KG来源关联，不重建记忆调度。原错题作为 wrong_sources 独立记录，复测题 source_id 关联；不把旧答案冒充本站作答。可参考seed README契约，不执行非信任 JSON；安全生成 content.js（仅JSON序列化赋值）。代码与个人数据路径分离，真实回流 records/ 只接受本机实际作答文件，按事件ID去重，冲突保留不覆盖。首次提供一个稳定本地启动入口（例如已有环境可用的PowerShell快捷方式），正常启动获取已授权运行分支更新、快进或固定版本读取，检查更新失败则使用最后可用本地版本；不能自动部署到公开网站。浏览器本地存储和导出一键功能已有，测试保存/重开；优先复用现有本地脚本/私有同步能力，导出文件可由启动器或一次明确选择的目录收集并安全同步到私有仓。若不能自动写文件，就保持导出一键、启动器回收，真实自动程度如实报告。不要把下载目录整体上传、不要扫描其他私密数据，不新增常驻服务或定时器。启动器以用户本地实际路径和现有工具为准，公开报告不含路径。
一次最小真实浏览器验证即可：隔离示例作答、刷新、导出、重复导入/回流去重、一个内容更新及保留历史。生产个人题库不生成虚假成绩。当前seed手写草稿临时使用、无持久高亮、无远端自动部署/写入，均非V0.1阻塞；以后按真实需求迭代。现有 Obsidian 可嵌入则顺便试一次，不兼容直接浏览器打开，不阻塞。复用原协议实际门禁，精确白名单、唯一目标、私有可见性、precheck/history-scan、普通提交及回读；不重造门禁、不要求大量边缘测试。新私有项目日常维护由ChatGPT直接更新已授权lab-live分支，非快进停止核对；首次初始化后明确README/AGENTS约定允许新增修改自身项目代码、内容、真实证据读取（records由本地回流写，ChatGPT不改实际作答）。完成即停止。
| 2026-11-29 20:11 | CLAIMED | doubao |  |
| 2026-11-29 20:12 | RUNNING | doubao |  |
| 2026-11-29 20:18 | SUBMITTED | doubao |  |

## R1 上游独立验收
ACCEPTED / PARTIAL，详见 REVIEW.md。核心MVP投入使用；不另派发测试任务。
