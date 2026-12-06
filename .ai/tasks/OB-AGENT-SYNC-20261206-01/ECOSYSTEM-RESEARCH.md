# Obsidian 插件与调用方式

| 候选 | Windows 现场与官方能力 | 建议 |
| --- | --- | --- |
| Obsidian Git | 已启用 2.43.0，上游当前 release 2.44.0。现场配置显示自动提交同步间隔 60 分钟、启用启动时 pull、push 未禁用、pull before push 打开、basePath 为空。现用完整 Vault Git 工作目录。提供 Source Control、History、Diff、提交、pull/push 和 Commit-and-sync。版本与现场配置均为只读查看，未触发任何命令。 | 保留完整库历史、差异、备份功能。自动暂存 glob 只改变 Git 选择，缺少内容发布政策、队列和逐文件远端回读。在严格隔离完成后为备份选独立权限边界。 [Git 功能文档](https://publish.obsidian.md/git-doc/Features) · [2.44.0](https://github.com/Vinzent03/obsidian-git/releases/tag/2.44.0) |
| QuickAdd | 已启用 2.33.1，choices 为 0。可配置宏、自写脚本、命令及 QuickAdd Ribbon 入口，脚本在桌面拥有 Electron/Node 能力。 | 沙箱或管理员手动验证可复用。满足完整需求仍需自写固定 CLI 适配、预览和常驻状态，且脚本通常位于 Vault。生产优先采用边界较小的独立伴侣。 [宏](https://quickadd.obsidian.guide/docs/Choices/MacroChoice/) · [脚本](https://quickadd.obsidian.guide/docs/UserScripts/) · [Ribbon 设置](https://quickadd.obsidian.guide/docs/Settings/) |
| Templater | 已启用 2.27.0，用户脚本目录为空，启动模板未配置。支持桌面用户脚本和可选系统命令；本轮未触发模板。 | 保留模板能力。发布任务需要显式触发、结构化状态和预览，在模板系统启用通用命令缺少相应收益。 [Templater 系统命令](https://silentvoid13.github.io/Templater/user-functions/system-user-functions.html) |
| Knowledge Garden 与视频剪藏辅助 | 现场启用 Knowledge Garden 1.0.2 和视频剪藏辅助 1.0.0。此次只核对清单、版本及相关配置字段，未观察到已启用的共享发布 UI。 | 保留现有笔记和知识工作流。Atlas 未来消费独立的已发布清单，等待明确对接契约。 |

## 正式 UI 的 API

官方 TypeScript 声明核对了 addRibbonIcon、addCommand、addStatusBarItem、addSettingTab、registerObsidianProtocolHandler 和 Platform.isDesktopApp。设置页只需显示连通状态与帮助；发布器可执行位置由本机信任配置或安装器管理。用 Modal 显示可发布与拒绝项，用状态栏显示上次成功和待处理数量，插件卸载时注销事件并移除状态项。Windows MVP 设置 manifest.isDesktopOnly，运行时复核平台与受支持的启动能力。官方示例与实际 Windows Electron 子进程可用性分别验收。 [官方 API 声明](https://github.com/obsidianmd/obsidian-api/blob/master/obsidian.d.ts) · [插件入门](https://docs.obsidian.md/Plugins/Getting%20started/Build%20a%20plugin) · [桌面和移动边界](https://docs.obsidian.md/Plugins/Getting%20started/Mobile%20development)

| 桥接 | 取舍 |
| --- | --- |
| 固定 CLI 子进程 | MVP 首选。使用可信固定二进制和脚本、参数数组或 stdin JSON、禁用 shell、限时与输出上限。无常驻端口，结构化回执可直接消费。插件只发四类固定请求，凭据由本机发布器访问。 |
| Windows 命名管道 | 若需要常驻后台、低延迟状态和隔离执行身份，再考虑。使用 ACL 限定 SID，校验客户端和协议版本，跨身份部署须另行验证。 |
| localhost HTTP | 增加监听、Origin 检查、请求认证、防重放和生命周期工作，且插件 HTTP API 可绕过浏览器 CORS。Windows MVP 无此依赖。 [官方 requestUrl](https://docs.obsidian.md/Reference/TypeScript%20API/requestUrl) |
| Obsidian URI | 适合打开预览；用户以外的本机程序、网页也可触发协议。URI 不承载笔记、凭据或执行发布授权。 |
| 模板或通用命令脚本桥 | 可在隔离环境检验可执行性。正式入口使用固定命令，避免把笔记文字、宏变量或仓库路径当任意命令。 |

Windows 为当前目标。上游明确指出 Obsidian Git 的移动实现不稳定，缺少原生 Git、SSH 和子模块，对仓库大小也有限制。移动端后续可独立研究；本轮未安装或试验 GitSync。 [上游移动端说明](https://github.com/Vinzent03/obsidian-git#mobile-support-experimental)
