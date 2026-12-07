---
task_id: VVS-MVP-20261207-01
issuer: chatgpt
executor: codex
objective: "建立可复用的 HyperFrames 本机生产链并交付中文短片"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - "[\"https://github.com/heygen-com/hyperframes/blob/main/docs/guides/with-codex.mdx\"]"
allowed_scope:
  - "[\".ai/tasks/VVS-MVP-20261207-01/\"]"
forbidden_scope:
  - "[\"main\", \"other branches\", \"credentials\", \"private content\", \"paid services\"]"
depends_on: []
deliverables:
  - "[\".ai/tasks/VVS-MVP-20261207-01/RECEIPT.md\"]"
acceptance:
  - "[\"原生 doctor 与真实 10 秒渲染\",\"实播 45–60 秒 1080p30：字幕旁白同步、画面合规、无明显重叠\",\"可编辑源、自然语言局部修改重新渲染、资源和费用报告\"]"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PASS
branch: task/VVS-MVP-20261207-01
issue: none
claimed_by: codex
claimed_at: "2026-12-07T22:00:11+08:00"
artifact_sha: d56f42778b3ca9b7c56ad5e9f59179a8b5c970f2
receipt_sha: 1718fdd502041faeef9bc19b4a9f27077a7ed30e
head_sha: d56f42778b3ca9b7c56ad5e9f59179a8b5c970f2
updated_at: "2026-12-07T22:17:23+08:00"
---




# VVS-MVP-20261207-01 · 建立可复用的 HyperFrames 本机生产链并交付中文短片

独立负责安装、工程与渲染。基线已检出 Node 24.20.0、npm 11.19.0、Git 2.47.1、FFmpeg/FFprobe 9.0.2、Chrome/Edge、微软雅黑；不用重复安装。官方最新已核对到 HyperFrames v0.10.18，仍以 npm 稳定版元数据、发布页与当下官方 CLI 帮助核对。复用现有 Codex 已发现的 HyperFrames/CLI/registry/GSAP 技能及视频字幕技能；验证是否可实际使用，确实缺少再从官方来源安装，固定版本且不覆盖自定义 Skill。Studio 先核文档，当浏览器预览不足且 Studio 真能减负才装；不替用户注册登录，不依赖付费 reverse-any-video、style-sampling 或未确认 media-use 权限。

第一关：官方原生 CLI doctor/check、预览与 10 秒中英混合文字+字幕动画渲染，记录实际命令和输出。第二关：45–60 秒 1920×1080/30 FPS 中文 MP4，CPU 友好的 HTML/SVG/GSAP 动态图形与旁白、同步字幕；从免费、许可清楚的已有语音开始（例如已安装 Windows 普通话合成音，不克隆声音；没有许可明确的声音就报告）。做完整播放与关键帧版式检查；记录耗时、资源、额外费用、至少一个局部自然语言改动及重渲染证据。第三关：主样片通过后才沉淀 vibe-video-producer 轻量 Skill、入口和说明；不搭第二引擎。可先验证主题和数据模式，其余标未验证。

原创样片：《为什么反复阅读会让我们误以为自己已经掌握了知识？》0–7 秒习惯性重读，合书后想不起；7–17 秒演示答案在场和无提示提取的区别；17–39 秒原始实验 1 双栏同轴比较大学生短文要点平均回忆率，5 分钟 重读 81% vs 回忆练习 75%；1 周 重读 42% vs 回忆练习 56%。两个延迟组不画成同一批人的轨迹。39–54 秒盖住笔记、用自己的话复述三个要点、回看补漏；结尾放来源。深靛/暖白/琥珀/淡紫，避免只有 PPT 翻页。两篇原始来源：https://psychnet.wustl.edu/memory/wp-content/uploads/2018/04/Roediger-Karpicke-2006_PsychSci.pdf 和 https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/07/Koriat_RBjork_2005.pdf 。首期参考：公开 AI Arena 渲染器的回放数据—镜头表—事件动效，不复用素材；未核实 B 站参考画面，不声称看过。此次不安装 P1：Remotion 备用、Manim 专项、MiniMax 只作储备。

本机工程、可编辑源和 MP4 保留本机用户指定 SSD 类别目录下独立子目录，真实位置仅在可见任务内回报，不进公开仓。仅回执与脱敏证据进本任务分支。用现有 taskctl/协议领取、记录 RUNNING、单独提交交付与回执后 SUBMITTED 或 BLOCKED。独立验收由 ChatGPT 负责。不要重复修改其他执行端范围。

此为公开脱敏任务书，仅允许按现有 AI-Hub 流程向本分支快进写入任务回执。禁止公开私有素材、路径或密钥；不直接改 main。
| 2026-12-07 22:00 | CLAIMED | codex |  |
| 2026-12-07 22:00 | RUNNING | codex |  |
| 2026-12-07 22:17 | SUBMITTED | codex |  |