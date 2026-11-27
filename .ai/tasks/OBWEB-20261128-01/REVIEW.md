---
task_id: OBWEB-20261128-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 985e2d9b8d1067a1a8045164740889e964e768cd
---
# r1 上游审查
审查头 459360d31aa68661cddb5685f05037506b79becf；成果 985e2d9b8d1067a1a8045164740889e964e768cd；回执 1312f7f71f54271eb0d7c9c2709f5aa48b277777。已回读 TASK、报告、日志、回执；比较发布头至交付头 7 commits、5 files 均在允许范围，成果至回执 1 commit，回执至交付头 3 commits，当前回执 blob 与固定回执一致，main 仍为 0c803610e3194ab359fa7877750206950064fba0。接受交付事实，不等于独立复跑本地实验。保留原回执。
## 验收
AC-1 PARTIAL（exe FileVersion 非运行中 app 版本；缺实际启用状态、非敏感翻译配置、播放器身份及当前故障观测）；AC-2 PARTIAL（静态候选非根因）；AC-3 PARTIAL（历史测试 marker 非当前 Bilibili 译文）；AC-4 FAIL（错误对象：报告第6节检查 yt-dual-subs MV3，不是 Immersive Translate 1.34.4 userscript）；AC-5 PARTIAL（静态 manifest）；AC-6 PARTIAL（静态矩阵有价值，登录功能 BLOCKED，不等于整个扩展不可用）；AC-7 PASS（路线比较存在，推荐尚未证实）；AC-8 PARTIAL（远端路径范围正确、本机零写入自报，报告及日志存在真实本地绝对路径及非必要环境标识，不符合脱敏约束）。总计 1 PASS/6 PARTIAL/1 FAIL。
## r2 定向补验（沿用原授权）
1. 不重复静态调查。不修复 SiliconFlow、taskctl、共享协议或生产插件。原 TASK 明确允许隔离 Vault 可撤销诊断和最小加载；报告称未授权不成立。核对实际隔离环境，无法安全建立则给具体阻塞证据。现场先区分两套 Bridge：YouTube 排除属于 immersive-youtube 的 site-policy，不是 Web Extension Bridge 对 yt-dual-subs 的排除；历史注入记录非冲突证据。
2. 核对正在运行的宿主版本及实际插件加载、配置、Web Viewer/Media Extended 宿主身份。正式环境只读，禁止写入；不要读取个人凭据。隔离测试中仅启用 yt-dual-subs，观察实际英文字幕、storage.sync 调用是否抛错及调用是否被捕获、timedtext 状态和长度、中文请求/响应及渲染。不得预判存储为根因；如存储不可用，先检查现有兼容实现和 fallback。记录浏览器网络限制，最多两次观察。
3. 用固定官方 userscript 1.34.4（hash 见 TASK），仅隔离构建解除 YouTube 排除，禁止同时启用 yt-dual-subs；验证 YouTube 网页正文/视频字幕分别是否可用，检查真实注入与网络；Bilibili 使用确认含外语正文及字幕样本，检查命令、DOM、实际译文、SPA、视频字幕。无字幕换样本，不能当失败。不得改官方脚本。
4. 原版完整沉浸式翻译扩展与豆包扩展在权限隔离可确认时分别最小加载，观察 worker、content script、popup/入口、实际 API 错误及普通页面功能；优先沉浸式翻译视频与网页，豆包只做未登录入口能力。不得复制登录态或凭据、放宽安全设置、运行于私人页面、上传原版代码；若 all_urls 或 cookies 等权限无法可靠隔离，则明确 BLOCKED，不强行加载。manifest 声明、Electron 文档、实际运行三种证据分列，不把支持推断写 PASS。
5. 不启动自研翻译引擎或通用 API 模拟层。现有免费翻译无需用户 key 的事实保留；原生 provider、视频字幕捕获及成本未证实，不预选 R2。按用户目标优先判断原版扩展能否复用。
6. 修订报告和新增回执均使用占位符且不附真实绝对路径、分区 ID、账号标识等；旧成果已经进入公开历史，禁止擅自重写历史或删除分支。提交前人工复核与既有门禁。回执 remote_push pending 属提交时快照，后续真实推送证据外部留存；补齐标准回执字段（changed/evidence/artifacts/not_done/open_questions 等），不要自引用。不得手工回退 SUBMITTED 状态绕过 taskctl；如工具无法合法从 CHANGES_REQUESTED start/submit，停止报告，不改协议。
## 交付
仅原任务分支及原白名单，修订后的脱敏报告、真实最小测试证据、标准回执及固定 SHA。未执行项目标 UNKNOWN/BLOCKED 并写具体原因，不把静态矩阵当真机。仅一次定向补验，不开发新功能。上游网页 API 写审查记录，未运行本地门禁；执行端仍须完整门禁。
