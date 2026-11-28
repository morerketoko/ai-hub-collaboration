---
task_id: OBWEB-20261128-02
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: d335b0a9c9fbc3fd9bc4edc60428844895a2e428
---
# R1 上游审查与最小补验
固定审查头 bbf867e77c779aea28ff9bb672ccae991f4adeb1；成果 d335b0a9c9fbc3fd9bc4edc60428844895a2e428；回执 3d00c9c1ab89d6c474e81c65a962b92c951871b9。已读取 TASK、报告、证据、回执，比较发布头到交付头 6 commits/5 files 均在白名单，成果到回执 1 commit，回执到交付头 2 commits，当前回执 blob 与固定回执一致，main 仍 0c803610e3194ab359fa7877750206950064fba0。远端交付通过；本机实验未独立复跑。
## 验收
AC-1 PARTIAL：截图黄点与源码占位符/颜色高度匹配，运行日志及 LevelDB 历史写入支持扩展近期活跃；未实际查看当前播放器实例、当下 cues 或生效引擎。AC-2 PARTIAL：本机终端三次 GTX 429 是实测，但不证明扩展 worker 的实际响应、同一网络路由、IP 特定限流或 cfgReady 正常；缺实际 worker/message/请求链证据。源码锚点支持 rateLimited 不触发 netfail fallback 的假设，不证明当前占位符为何不消失。AC-3 PARTIAL：历史 popup sync 错误与源码支持设置兼容风险；无磁盘 sync 目录不能证明当前 API 行为、设置从未保存或默认必走 GTX；tlang 本身也未证实可用。AC-4 BLOCKED：主桌面授权两次超时；AC-5 UNKNOWN；AC-6 PARTIAL：远端范围及 SHA 一致，报告较前轮脱敏改善，但仍暴露非必要本机代理端点；零写入为执行端自报。网络探测三次超过任务每组合最多两次的规定。总计 4 PARTIAL /1 BLOCKED /1 UNKNOWN。保留原成果。
## R2 仅补关键运行证据
不重复静态调查，不做新扩展移植。先请用户在豆包发起主桌面访问时明确批准；优先利用已获授权的独立测试 Vault 和既有安全诊断手段，不开调试端口、不改宿主安全设置。授权超时则停止，不重复争取权限。正式 Vault 仍只读。
1. 确认实际播放器、当前扩展实例、原轨 cues、实际引擎；如可安全观察，记录真实 worker/config 初始化结果、消息响应错误类别、GTX/TLANG 请求状态及长度（仅脱敏，禁止凭据/签名/正文）。不能取到则 UNKNOWN。不要用独立终端探测冒充 worker 证据。
2. 尊重服务端 429 和退避/Retry-After；停止连续探测，待冷却后最多一次正常复测。不要轮换代理/IP 以规避限流，不擅改网络配置。仅在隔离环境通过现有 UI 测试支持的引擎选择、实际设置读写及刷新后留存；区分 storage API 不可用、调用抛错、空配置和真实 tlang 成功。若已有配置恢复，则按原 AC-4/5 两视频、连续播放、seek/刷新、Media Extended 测试；若实际仍 429 或无法设置，则明确阻塞。
3. 若证实 sync 不可用且须代码变更，提交最小适配设计及具体调用点即可，不修改源码（原授权不含源码修复）。设计需覆盖 content/background/popup/options、消息与 onChanged、错误处理、命名空间、保留 BYO 密钥隔离及正常 Chrome sync 语义；先验证 tlang 实际有有效字幕，不能假定切换必然恢复。不把网络恢复视为长期修复。需要源码修改另发授权任务。
4. 仅现有任务分支与白名单交付；不改正式 Vault、不改原版扩展、不动代理、不清缓存、不上传私人路径/端点/凭据/原始日志。补齐标准回执结构，遵照 v1.2 三 SHA 与合法 CHANGES_REQUESTED -> RUNNING -> SUBMITTED；门禁失败即停，不绕过。原报告保留，新增修订脱敏证据。网页端审查写回使用 GitHub API，未运行本地 PowerShell 门禁。
