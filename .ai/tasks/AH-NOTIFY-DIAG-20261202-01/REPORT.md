# Windows / ChatGPT 通知诊断：PARTIAL

**结论：尚无证据表明那次任务已经发出通知。优先核对同一条任务是否运行，而非先调整 Windows。** 机器上的 Chrome 通知发送资格正常，操作系统当时允许通知；原生测试已提交一次，但没有人眼确认横幅，不能证明 ChatGPT 的 Web Push 到达。

|链路|结果|证据与边界|
|---|---|---|
|任务运行、服务端投递|UNKNOWN|签发端记录：北京时间 2026-12-02 09:00 尚无 last_run/latest_result，delivery unknown。本次没有再读后端，也不能判定任务未运行或发送失败。|
|ChatGPT 通知偏好|PASS（仅上游截图）|上游称 Tasks 选 Push 和 Email，Codex 选 Push。未在本机复查，不等于发送成功。|
|当前 Chrome / 站点权限|UNKNOWN|Chrome 正在运行；只读 UI 未取得可验证的地址栏，后次检查时 Chrome 不在前台。未确认活动 profile、域名及其单站权限。未打开测试标签页、未读取浏览器配置。|
|Windows 总开关、Chrome 应用资格|部分 PASS|Chrome 的 WinRT 通知资格为 Enabled；全局 ToastEnabled 与该应用 Enabled 均无显式用户值，不把缺省值冒充打开的设置开关。|
|勿扰、专注、横幅与通知中心|部分 PASS|运行时 NotificationMode=Unrestricted，FocusSessionActive=False，shell 状态为接受通知。Chrome 横幅和通知中心均无显式用户值，实际开关/展示 UNKNOWN。只代表采样时刻。|
|Windows 原生通知|PASS（调用）；展示 UNKNOWN|通过已注册的 Windows PowerShell 发送者发出一次标记为本地测试的 Toast，Show 正常返回；没有读取通知历史或获取用户目视确认。不是 ChatGPT 推送。|
|浏览器本地 Notification API|NOT RUN|未确认活动 ChatGPT 页面及已有 granted 权限，不申请权限、不触碰订阅。|

**最短下一步：** 打开那条一次性任务查看是否已有运行结果。没有结果，先排查执行时间和运行状态；有结果，再在实际使用的 Chrome 配置里打开 ChatGPT，查看地址栏站点设置中的「通知」。若已允许，随后分别核对该任务的投递记录和 Windows 通知中心，而不是重复创建测试任务。

复用：必须区分「任务运行 → 渠道投递 → 系统接受 → 看见横幅」。一个本地 API 返回成功，只能证明对应一段。没有应用级显式值时，以系统有效资格补充，不能推断横幅偏好。无持久设置更改，无需回滚。
