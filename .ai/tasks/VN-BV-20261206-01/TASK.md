---
task_id: VN-BV-20261206-01
issuer: chatgpt
executor: doubao
planner: doubao
reviewer: chatgpt
planning_mode: COLLABORATIVE
objective: "复用现有视频笔记 Skill，为公开 B 站视频 BV1aYsV6sEay 生成一篇有真实素材依据、可供上游批判性评价的 Obsidian 笔记，附可视化论证结构，并通过已批准私有读取机制交付。"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - https://www.bilibili.com/video/BV1aYsV6sEay/
  - https://github.com/morerketoko/ai-hub-collaboration/blob/922c5cfd816360aa3305889cdf2abb8a3158667f/.ai/tasks/VNE-20261130-01/REVIEW-R3.md
  - https://github.com/morerketoko/ai-hub-collaboration/blob/b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82/.ai/tasks/AH-SR-02/skills-inventory.json
  - https://github.com/morerketoko/ai-hub-collaboration/blob/98489ca88efb6e8759e44b3855b4ee350d478cdc/.ai/tasks/OBSHARE-PLAN-20261204-01/REPORT.md
  - https://github.com/morerketoko/ai-hub-collaboration/blob/3df150ea64859271ec6c76e2dfd72b9ae0a0e9e9/docs/collab/COLLAB_PROTOCOL_v1.3.md
allowed_scope:
  - .ai/tasks/VN-BV-20261206-01/
  - "既有 video-note-exporter、素材获取及 obsidian-markdown 能力的正常调用；现有明确获准的主 Vault 视频笔记目录中仅新增本视频的一篇 Markdown 及确有必要的同源可视化附件；本地临时素材按既有规则处理"
forbidden_scope:
  - "公开协作仓上传真实笔记正文、私人文件名/路径、内容哈希、字幕全文、截图、音频、凭据、Cookie、Token、签名URL或原始日志"
  - "改动或覆盖原有笔记、原始学习记录、KG 成绩/调度、其他 Skill、全局配置、共享筛选规则、定时器、main、其他分支、强推或自动合并"
  - "新付费 API、依赖安装、绕过平台访问限制、Cookie/PO token 试探；不能凭简介、弹幕或标题虚构字幕/对话/时间戳"
depends_on: []
deliverables:
  - "一篇本地 Obsidian 视频笔记及至少一个清晰可视化论证图（优先内嵌 Mermaid；若现有 Excalidraw 真实可调用可复用，不为此安装工具）"
  - "已批准私有共享入口可读的本笔记派生副本；按现行筛选及授权核对，如未入选则如实报告 BLOCKED，不扩权、不直写共享分支、不公开正文"
  - .ai/tasks/VN-BV-20261206-01/REPORT.md
  - .ai/tasks/VN-BV-20261206-01/RECEIPT.md
  - .ai/tasks/VN-BV-20261206-01/validation.log
acceptance:
  - "AC-1 实际调用现行 video-note-exporter，确认生效版本/目标 Vault；优先复用已有字幕获取链路，确认本视频 ID、来源、时长及素材覆盖。缺完整材料可部分交付并明确缺失；无可用内容即 BLOCKED"
  - "AC-2 保留原视频对话双方的区分、实际时间锚点（如存在）、重要论点、理由、例子、反驳与分歧，避免把 AI 对话当作事实证明；标明作者设置已知/未知及素材准确性限制"
  - "AC-3 笔记内清楚区分原视频观点、概括、执行端解释、待上游检验的主张；原文引用适量，不虚构模型身份、内部状态、意识或真实情感"
  - "AC-4 至少一张清晰可视化：双方论证关系/共同点/分歧/反例，图中节点可对应正文证据；无可视化工具则使用 Markdown Mermaid，不新增系统"
  - "AC-5 正常新增单篇笔记，按 BV 号查重，遵守现行模板、Media Extended 时间戳和命名约定，读回核验；已有同源文件则停止覆盖并报告"
  - "AC-6 按既有只读共享分支发布机制检查能否读取该笔记；不扩大分享范围、不修改同步配置，不将私有正文上传公开仓；若规则排除，明确原因和最小后续私有交付需求"
  - "AC-7 按固定 SHA 交付脱敏报告、实际命令/素材覆盖/回读证据、已运行与未运行项；只同步本任务目录，按既定门禁检查"
sync_mode: CHECKPOINT
status: PENDING
branch: task/VN-BV-20261206-01
issue: none
updated_at: "2026-12-06T18:30:12+08:00"
---

# 单视频笔记与上游评价

用户明确要求：不是检索旧笔记，而是调用现有视频笔记 Skill 生成此视频的新笔记，然后 ChatGPT 评价其内容，最好可视化。选择豆包因为现有 video-note-exporter 本地生效候选已通过阶段验收；不重新建设 Skill。

上游已从公开视频页面获取元数据：UP 主北辰mScarlet，时长 22:46，页面简介标注 GPT 6.1Sol / Claude Sonnet 5.5；标题主题为两个 AI 自由聊天、讨论人类。模型名称仅为上传者标注，未经独立核验。页面未提供可用完整对白，故上游没有生成视频观点摘要。用户明确该视频尚未写入笔记，现场仍只做局部查重。

执行：先读现行 Skill、素材路由及目标库规范；仅走正常获准素材渠道。如已有合法可处理的素材与可用本地 ASR，可按现行 Skill 授权条件处理；如不可用、空字幕或被拦截，按 VNE 既有分类停止，不反复探测。以真实字幕/文字稿为依据，保留时间锚点和双方发言，结构化成一篇新视频笔记。整理具体主张、论证前提、反例、话语中的拟人化和认识论边界；不要替 ChatGPT 写最终评价，不把 AI 自述当作意识的直接证据。图优先复用现有 Mermaid 兼容方式，确保节点来源可追溯。若源不足，明确 partial/blocked，不用标题补齐。

用户要求上游评价构成本次单篇笔记正常新增及按现有私有筛选机制供上游只读的任务级授权。原始 Vault 只新增本任务笔记，不修改其他内容；先确认唯一实际主库与目的地。现行 Obsidian 写入端负责共享分支发布；仅在已有获准筛选及正常发布机制允许时使用，禁止直写共享分支、改筛选或新建调度。私有共享读取入口以既有规则为准；若不入选或不能发布，保留本地笔记，公开回执仅说明缺口，不把私有路径、标题清单、内容哈希或私有固定链接发到公开仓。上游将自行读取私有共享树定位；如需额外私有通道必须核实方向、数据范围及现行授权，不用公开任务仓传正文。最终由 ChatGPT 独立对照笔记与外部可靠来源，给出论证评价、反例、证据边界及可视化，不要求豆包重复生成最终评价。

完成即停。公开提交仅限脱敏任务回执与通用质量证据；使用既有 precheck/history-scan/唯一远端及固定 SHA 回读，不改 main。