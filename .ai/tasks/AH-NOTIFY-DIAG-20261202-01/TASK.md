---
task_id: AH-NOTIFY-DIAG-20261202-01
issuer: chatgpt
executor: codex
objective: "在 Windows 上分层诊断 ChatGPT Tasks/Codex 通知为何未显示，区分自动化任务是否执行、浏览器站点通知权限与 Windows 通知展示链路；只读检查并进行无依赖的安全测试，不修改设置。"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/15cd2d3341d6efa50f337ddc43c6538618b7cc14/.ai/tasks/AH-CODEX-BOOT-01/RECEIPT.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/0c803610e3194ab359fa7877750206950064fba0/.ai/PROJECT.md"
allowed_scope:
  - .ai/tasks/AH-NOTIFY-DIAG-20261202-01/
  - .ai/tasks/index.json
forbidden_scope:
  - "main、NEXUS-WML-20261202-01 或任何其他任务分支/工作区；禁止合并、强推、覆盖、删除或切换他端未提交成果"
  - "Codex/Codex++ config.toml、主题备份、model catalog、登录认证、API Key、Token、Cookie、MCP、共享 Skills Registry、安装的 Skills"
  - "Chrome cookies、历史记录、密码、Local Storage、Session Storage、完整浏览器配置/Preferences、会话数据库、ChatGPT 私人聊天内容"
  - "Windows 注册表/系统设置写入、管理员权限操作、安装模块/软件/扩展、修改 Chrome 站点权限或通知订阅"
  - "付费 API、外部服务、上传截图/原始日志/个人路径/用户名/账户标识/凭据"
deliverables:
  - .ai/tasks/AH-NOTIFY-DIAG-20261202-01/TASK.md
  - .ai/tasks/AH-NOTIFY-DIAG-20261202-01/DESIGN.md
  - .ai/tasks/AH-NOTIFY-DIAG-20261202-01/TEST-PLAN.md
  - .ai/tasks/AH-NOTIFY-DIAG-20261202-01/REPORT.md
  - .ai/tasks/AH-NOTIFY-DIAG-20261202-01/RECEIPT.md
  - .ai/tasks/AH-NOTIFY-DIAG-20261202-01/validation.log
acceptance:
  - "AC-0 领取前只做零费用、只读 Codex 当前入口/会话与 Git 基线检查；若 Codex 不可用或无法建立独立工作区，立即 BLOCKED，不修复 Codex++ 配置，不切换/覆盖 NEXUS 工作区"
  - "AC-1 将通知链路拆分为 ChatGPT 自动化执行/投递记录、ChatGPT 通知偏好、Chrome 站点通知权限、Windows 全局/Chrome 通知与勿扰状态、浏览器本地通知 API、Windows 本地通知展示；逐层记录 PASS/FAIL/UNKNOWN"
  - "AC-2 只读核验当前 Chrome 使用配置中 chatgpt.com（及实际使用时 chat.openai.com）的通知权限；只读取所需的单个权限条目，不读取/导出完整 Preferences、Cookies、历史、会话或 Local/Session Storage"
  - "AC-3 只读核验 Windows 通知总开关、Google Chrome 应用通知、横幅/通知中心与勿扰/专注状态；不修改设置、不写注册表"
  - "AC-4 若本机支持且无需安装/提权，进行一次明确标注为本地测试的 Windows 原生通知测试；若不可用则记录 UNKNOWN，不以其他机制冒充 Windows Toast"
  - "AC-5 若可安全访问当前已登录的 ChatGPT 浏览器页面且站点权限已是 granted，可尝试一次由 chatgpt.com 页面发起的 Notification API 本地通知；不请求权限、不修改订阅；明确它不等于服务端 Web Push/ChatGPT 自动化通知"
  - "AC-6 不伪称 Codex 能读取 ChatGPT 自动化后端。上游提供的测试线索：截至北京时间 2026-12-02 09:00，一次性 ChatGPT 测试任务记录尚无 last_run/latest_result，delivery 为 unknown；若执行端通过可见 UI 获得新证据，记录证据来源与时间"
  - "AC-7 不创建/修改/删除自动化任务，不更改 Codex 重置监控，不触发付费请求；不因本地测试成功就声称 ChatGPT 服务端推送链路已通过"
  - "AC-8 报告给出最可能故障层、每层证据、无法验证项和用户最短后续操作；不以猜测补全结果"
  - "AC-9 仅在本任务独立分支提交脱敏报告与回执；执行前后不改变 main、NEXUS 或其他任务分支；固定 SHA 与远端回读一致"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-NOTIFY-DIAG-20261202-01
issue: none
claimed_by: codex
claimed_at: "2026-12-02T09:14:31+08:00"
artifact_sha: 80241336ac55c5997ab2125fd80fb17788ac1740
receipt_sha: 36b5654e87805e59cfc29e1e343139d534b78f4c
remote_head_sha: 36b5654e87805e59cfc29e1e343139d534b78f4c
head_sha: 80241336ac55c5997ab2125fd80fb17788ac1740
updated_at: "2026-12-02T09:25:00+08:00"
---




# AH-NOTIFY-DIAG-20261202-01 · Windows / ChatGPT 通知链路诊断

执行端：Codex。上游：ChatGPT。仅诊断，不实施系统或浏览器设置修复。

## 已知上游线索（不是 Codex 本机实测）
- 用户提供的 ChatGPT Settings → Notifications 截图显示：Codex 通知选择了 Push；Tasks 通知选择了 Push、Email。截图不进入公开仓库。
- 用户报告未收到上一条 ChatGPT 一次性推送测试。
- 上游在自动化运行记录中看到：该一次性测试任务截至北京时间 2026-12-02 09:00 尚无 last_run/latest_result，delivery_status 为 unknown。因此目前不能推断 Windows/Chrome 已经收到一条真实服务端推送。
- 上游没有读取用户 Chrome/Windows 本机权限；本任务负责只读核验本机展示链路。

## 执行边界
- 不更改任何设置、注册表、通知权限、浏览器配置、服务工作者或订阅。
- 不安装 BurntToast、Node 包、浏览器扩展或任何依赖；不使用管理员权限。
- 不读取 Cookie、密码、浏览历史、完整浏览器配置、私人聊天正文或会话数据库。
- 不能为了自动化检查而登录、重启浏览器、开启远程调试端口、创建新 Chrome profile 或改启动参数。
- 若当前 Codex 工作区正执行 NEXUS 任务，必须用独立 worktree/独立目录处理本任务；若无法无损建立独立工作区，停止并 BLOCKED，不切换或覆盖现有工作区。
- 本地通知测试必须清楚标明是本地测试；不向用户声称它等同于真实 ChatGPT 推送。

## 状态记录
| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|
| 2026-12-02 09:00 | PENDING | chatgpt | 独立只读通知链路诊断任务已发布，等待 Codex 领取 |
| 2026-12-02 09:14 | CLAIMED | codex |  |
| 2026-12-02 09:14 | RUNNING | codex |  |
| 2026-12-02 09:20 | SUBMITTED | codex | PARTIAL: native Toast invoked; visual and service delivery unverified |
| 2026-12-02 09:25 | ACCEPTED | chatgpt | Accepted PARTIAL; see REVIEW.md. Remaining UI delivery evidence requires user-visible confirmation |