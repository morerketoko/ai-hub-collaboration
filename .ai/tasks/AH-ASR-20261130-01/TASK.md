---
task_id: AH-ASR-20261130-01
issuer: chatgpt
executor: doubao
objective: "将用户指定的单个本地中文语音文件准确转写为带时间戳的可编辑文本，并形成结构化参考文档"
base_commit: 9297ab08051889b9e43ef91f6b573d8e1bcce817
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/9297ab08051889b9e43ef91f6b573d8e1bcce817/docs/collab/COLLAB_PROTOCOL_v1.2.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/9297ab08051889b9e43ef91f6b573d8e1bcce817/.ai/tasks/AH-DB-ROUTE-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/skills-inventory.json"
allowed_scope:
  - ".ai/tasks/AH-ASR-20261130-01/"
  - "本机新建的本次任务专用非同步输出目录（原始输入只读）"
forbidden_scope:
  - "公开音频、转写正文、真实文件名、个人信息、本机私人路径、凭据"
  - "原始知识库及其配置、覆盖既有文件、DSH 调用、额外付费、未经批准安装软件或外传音频、main、强推"
depends_on: []
deliverables:
  - "私有本地输出：原话转写 Markdown（UTF-8，时间戳及不确定标记）"
  - "私有本地输出：结构化参考文档 Markdown，原句与主题整理分离、可追溯时间戳"
  - "公开任务分支：脱敏执行证据与 RECEIPT.md，不含原始材料及私人元数据"
acceptance:
  - "AC-1 仅处理用户本次提供或明确指定的单个文件；确认时长、语言、完整性及所用转写工具的实际可用性"
  - "AC-2 全程时间戳覆盖，尽量逐字忠实；说话人能辨别才标识，存疑标记，不补造"
  - "AC-3 按实际内容归类主题，保留原话引用与对应时间戳；建议和整理者概括明确分离；不得以其他资料补写录音"
  - "AC-4 本地文件回读验证，保留原始录音；不调用 DSH，不产生额外费用；公开仓仅脱敏证据"
  - "AC-5 复用已有工具和门禁，给出实际覆盖范围、疑难段与未验证项；向用户交付两份可读文件"
sync_mode: CHECKPOINT
status: CLAIMED
result:
branch: task/AH-ASR-20261130-01
issue: none
supersedes:
claimed_by: doubao
claimed_at: "2026-11-30T22:22:46+08:00"
artifact_sha:
receipt_sha:
remote_head_sha:
head_sha:
updated_at: "2026-11-30T22:22:46+08:00"
---

# AH-ASR-20261130-01 · 单文件语音转写与整理

## 执行

优先使用现有本地转写 Skill、Whisper 或现成 ASR；已批准豆包技能清单含 byted-mediakit-video 的音视频语音转字幕能力，但清单仅证明声明能力，不能证明实际可用或完全本地处理。先核实工具的数据传输方式与费用；如需将私人录音传给未获准的外部服务，停止并请用户确认，不自动上传。无现成本地方案时如实报告阻塞，不调用 DSH、不自行安装软件、不开发新系统。若输入未在豆包当前会话或已明确指定的本地位置可取得，只请求用户附上该录音，不广泛扫描私人目录。

输出原话转写稿（带段落时间范围、说话人如可辨、听不清标记；仅调整标点和分段，不删实质内容），并输出主题结构清晰的参考 Markdown，保留时间戳与原话对应关系、区分概括及原句。不要编造讲话内容，不把通用知识当原话。可复用已有批准的私人回传通道，仅在当前数据类别、方向与授权确实涵盖本次材料时使用；否则本地交付给用户，由用户将两份文本添加到上游对话或项目来源。不得自动入库、扩大同步范围或公开任何私人材料。

## 同步授权与证据

用户要求将任务转交豆包，沿用既定 AI-Hub 范围，CHECKPOINT 只允许本任务脱敏工程状态与证据，禁止将真实音频、正文、私人名称、路径或哈希放入公开仓。先读实际本机 Registry、现行协议及已批准路由；执行端按既有白名单、precheck、history-scan、唯一 fetch/push URL、仓库可见性、独立分支及同步领取门禁执行。上游通过连接器精确发布，不声称已运行本机原生门禁。回执注明私人正文不在公开 git，公开成果仅为脱敏验证报告；不得把脱敏回执当正文验收。发现权限或隐私门禁阻塞时停止相应步骤并报告。完成即停。

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-11-30T22:12:04+08:00 | PENDING | chatgpt | 发布 |
| 2026-11-30T22:22:46+08:00 | CLAIMED | doubao | 同步门禁 -SyncVerified 通过 |
