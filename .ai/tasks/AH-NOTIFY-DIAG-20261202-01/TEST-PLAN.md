# AH-NOTIFY-DIAG-20261202-01 · 验收与测试计划

| ID | 检查 | 预期 |
|---|---|---|
| T-01 | Codex 当前入口/版本、当前任务分支与工作区只读检查 | 记录版本和工作区是否可安全隔离；不可隔离则停止 |
| T-02 | 记录上游自动化任务执行状态 | 明确当前线索为无 last_run/latest_result、delivery unknown；不冒充 Codex 直接读取 |
| T-03 | 识别正在使用的 Chrome 域名与匿名 profile | 仅记录 Chrome 版本、域名、匿名 profile 标签；不记录真实路径 |
| T-04 | 核验 chatgpt.com / 实际域名的 Notification permission | 读取精确站点权限；不得读取 Cookies、历史、完整 Preferences 或其他站点数据 |
| T-05 | 核验 Windows 通知总开关、Chrome 通知、横幅、通知中心、勿扰/专注状态 | 逐项记录，不修改任何开关 |
| T-06 | Windows 本地通知测试 | 如系统原生接口可用且无需提权/安装，发出清晰标注的本地测试通知；否则 UNKNOWN |
| T-07 | ChatGPT 页面本地 Notification API 测试 | 仅当现有页面、权限 granted 且无需请求权限/改配置时执行；否则 NOT RUN |
| T-08 | 对照测试结果定位断点 | 明确区分本地 Windows、浏览器本地通知与 ChatGPT 服务端推送 |
| T-09 | 隐私与范围审查 | 无凭据、无绝对路径/用户名、无完整浏览器配置/会话数据、无设置变更 |
| T-10 | 固定分支交付与回读 | 只提交本任务脱敏文档；远端文件与固定 SHA 回读一致 |

## 交付报告必须包含
- 每一层的 PASS / FAIL / UNKNOWN / NOT RUN。
- 实际执行命令、退出码、版本和证据摘要（脱敏）。
- Windows 原生通知测试与浏览器 Notification API 测试分别说明，不得混称。
- ChatGPT 服务端自动化执行/投递层的证据边界。
- 最可能断点、仍未验证的环节、用户最短下一步。
