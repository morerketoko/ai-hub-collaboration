---
task_id: OBWEB-20261129-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: cbbbbd1e0fa05f6973781f76b6526b3747e35ca8
---
# R1 审查及 R2 最小真机验证
固定交付头 0cc0eb679bc23d3bd0c95044c27122f8e4027f06；成果 cbbbbd1e0fa05f6973781f76b6526b3747e35ca8；回执 dc5ce44ce22d6f683c0b0069bd44e1343a94bb18。已回读 TASK、固定报告、日志、回执；发布头至交付头 6 commits/5 files 均属白名单；成果至回执 1 commit、回执至交付头 2 commits；固定与当前回执 blob 一致；main 仍 0c803610e3194ab359fa7877750206950064fba0。未独立复跑本地测试或查看候选源码。
## 验收
AC-1 PARTIAL：内置 siliconflow provider、非流式接口及 optional host permissions 有具体源码锚点，接受复用路线；真实宿主权限授予、设置 API 行为未证实。
AC-2 PARTIAL：已有五文件候选及模拟 worker 持久化证据，但 VM 模拟不代表 Electron 真机；原生 chrome.storage.sync 对象/方法是否可替换、各 context 的初始化竞态、读写失败及 content/popup/options 的 onChanged 语义未测。报告仅后台归一事件，需确认其余监听者也能正确刷新；不假定已存在缺陷。
AC-3 PARTIAL：接受报告所载 14/14 VM 测试，未上传 harness 原件、无法独立复跑；后台请求/对齐/退避不等于真实字幕渲染结束等待。S13 最坏约91秒为已知体验局限，不单独阻塞 MVP。Retry-After 及正常 Chrome sync 保持行为未明确覆盖。
AC-4 BLOCKED：无费用授权、无专用 key、无真实调用。
AC-5 PARTIAL：本地候选和回滚自报，只有截断哈希，正式零写入自报；公开文件范围符合白名单；成本估算仅假设，逐句请求的固定提示开销需计入，价格和实际可用模型以账户页面为准。时间字段不一致及回执部分字段未结构化，后续正常交付补齐即可，不单独返工。
## R2：只做必要的真实宿主接入，沿用原任务授权
1. 优先复用已有隔离测试 Vault；如果没有满足条件的实例，在独立临时目录使用现有 Bridge 构建创建空白测试 Vault、独立 session，不安装新依赖、不改正式 Vault、原版扩展、其他端工作区或系统安全设置。确认实际路径/窗口/session；必要时申请一次主桌面授权。禁止同时加载两套字幕接管。无法安全隔离则给具体阻塞。
2. 记录候选五文件完整 SHA256、实际加载及 worker 启动结果。先在真实 Electron 中确认原版 sync API 行为，再加载候选；用非敏感测试设置、不填真实 key，验证 popup/options/content/background 一致的 provider/site/model/engine/targetLang 读写、切换、刷新、重启后留存，真实 local 前缀事件能传播，普通网页 MAIN world 无 key。核对正常 Chrome 后端语义（可用现有测试夹具）。若 shim 实际失败，仅允许一次小范围修复，保留原候选和回滚；不要重写 Bridge。
3. 核查 optional host permission 在 Electron 的实际支持与正常授权入口；不得绕过权限或开启 all_urls，不向真实服务发送假 key。尽可能通过已有 mock/测试夹具验证真实调用层与错误退出；明确区分 VM 测试与真机。无须为90秒超时另起优化项目；若实际永久等待或请求失控才最小处理。明确 Retry-After 支持情况、缓存、限流和重试，不持续探测。
4. 在无费用条件下把真实配置界面准备到用户可自行填 key 的状态，核对候选模型官方价格与账号可用性（无凭据时标 UNKNOWN），估算测试成本。用户需要明确同意实际费用上限后才调用 API，建议人民币0.10元上限、最多20请求且总输入输出2万 token，三者任一先达到即停；无法可靠限制或估算则先缩小测试样本。用户在本机输入专用 key；禁止读取 DSH 凭据、聊天或公开仓传输 key，不记录请求头/原字幕。用户批准且真实配置正常后才进行小样本与两段公开视频短时播放/seek/刷新验证；原轨或 provider 429 则尊重退避并停。没有批准时不阻塞无费用真机验证，AC-4 仍 BLOCKED。
5. 候选包仅本地保留；报告实际 UI 操作、可复现结果、完整哈希、最小修改摘要、回滚、真实运行或费用阻塞。正式部署不在本轮授权。保持原版及正式环境不变。仅本任务白名单脱敏 CHECKPOINT，按批准协议提交成果/标准回执/状态索引，远端回读。不得修改 main 或前序任务。审查通过 GitHub API 写入，未执行本地 PowerShell 门禁。
