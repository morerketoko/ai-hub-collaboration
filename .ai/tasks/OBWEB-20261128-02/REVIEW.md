---
task_id: OBWEB-20261128-02
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: d3951a67778e169d049881b39e79df3c0aead426
---
# R2 上游终审：有条件接受诊断成果，功能未恢复

固定交付头 74bbaee0d6e9f9b4e9385885dd3b4082cfc3dc16，成果 d3951a67778e169d049881b39e79df3c0aead426，回执 3483983d926020076ba582f353e8444d39b6f54f。独立回读 TASK、报告、证据、回执及原 REVIEW；比较 R1 审查头 7fd7aa8c4edfe38c78919e3841f61d0259ac5096 到交付头为 5 commits / 5 files，均在白名单；成果到回执 1 commit、回执到交付头 2 commits，固定与当前回执 blob 相同。main 仍 0c803610e3194ab359fa7877750206950064fba0。远端交付链路通过，未独立复跑 Windows 实验。

## 验收
- AC-1 PASS（有限）：E17–20 真实窗口、视频就绪、注入标记、英文行及浅黄省略号与 cue 生命周期均有运行证据；具体生效引擎仍 UNKNOWN，body lang 不能证明插件目标语言配置。
- AC-2 PARTIAL：E21 观察到中文语言参数的 timedtext 请求 429，证明当前页面有字幕请求限流；仅凭 lang 参数及播放器调用栈不能证明是扩展 tlang 路线或该请求导致中文失败。R1 独立 GTX 请求 429 不能代表 worker；cfgReady、消息回包、实际翻译请求/响应仍 UNKNOWN。接受故障范围已有效缩小，不宣称根因唯一。
- AC-3 PARTIAL：配置兼容风险与适配设计可保留；无 sync 磁盘目录不能证明 API 当前行为，尚无实际设置读写、引擎切换或刷新留存证据。报告第6节关于轮换出口的旧建议与 R2 门禁冲突，不批准执行；tlang 可用性未证实。报告摘要第6条仍沿用 R1 授权超时，R2 已取得授权，实际阻塞是限流及未完成测试。第7节模拟 onChanged 的设计须避免伪造 native storage 事件及重复通知；如另行开发，需统一适配层的真实事件订阅语义、后端选择、错误/超时与 worker 重启测试。
- AC-4 BLOCKED：双语恢复、两视频、连续播放、seek/刷新均未完成。
- AC-5 PARTIAL：同页 Media Extended 激活日志及单套字幕覆盖层，未完成实际功能验证。共享 session 不等于所有页面均注入扩展。
- AC-6 PARTIAL：远端文件范围与 SHA 经核验；R2 已去除不必要端点，历史记录保留，不重写历史。零写入仍为执行端自报；回执部分标准字段未结构化，时间记录存在与实际交付时间不一致之处，需后续协作维护时核实，不为此再发技术返工。
总计 1 PASS / 4 PARTIAL / 1 BLOCKED。ACCEPTED + PARTIAL 仅关闭诊断阶段，不表示字幕功能恢复，不批准正式部署或源码修改。

## 决策
暂停重复调查和持续网络探测，尊重服务端限流及 Retry-After，不轮换出口规避。待服务正常后用户可进行一次普通播放观察；如仍失败，再由用户授权独立最小源码适配任务，先隔离验证实际配置兼容性与合法可用的翻译服务，使用模拟响应验证 429/超时/错误状态与退避，不把切换 tlang 当作必然修复。若用户需要不依赖不稳定免费端点的方案，先评估现有 BYO 或已授权官方翻译 API 的实际能力、隐私、成本，不接入未经授权的付费服务。暂不移植其他扩展，不启动通用兼容平台。原 DSH 任务保持原归属，不改前序分支，不合并 main。审查通过网页 GitHub API 写入，未运行本地 PowerShell 门禁。

## R1 历史审查
保留原审查固定链接：https://github.com/morerketoko/ai-hub-collaboration/blob/7fd7aa8c4edfe38c78919e3841f61d0259ac5096/.ai/tasks/OBWEB-20261128-02/REVIEW.md
