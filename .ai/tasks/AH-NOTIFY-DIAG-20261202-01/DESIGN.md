# AH-NOTIFY-DIAG-20261202-01 · 诊断设计

## 目标
定位“ChatGPT 通知设置看起来已开启，但用户没有看到测试通知”的断点。不要把不同层级合并成一个笼统的“推送失败”。

## 通知链路模型

1. **自动化任务执行层**：定时任务是否到期、是否启动、是否完成、是否产生可见结果。
2. **ChatGPT 通知偏好层**：Settings → Notifications 中 Tasks / Codex 对应渠道是否为 Push。
3. **浏览器权限层**：当前使用的 Chrome profile 对 ChatGPT 实际域名是否授予 Notification 权限。
4. **Windows 展示层**：Windows 通知总开关、Chrome 应用通知、横幅与通知中心、勿扰/专注模式。
5. **浏览器本地通知层**：由已打开的 ChatGPT 页面调用 Notification API 能否创建本地通知。
6. **服务端 Web Push / 自动化投递层**：ChatGPT 是否实际生成通知并通过浏览器订阅投递。此层不能由本地 Notification API 测试替代；若 Codex 无权读取服务端运行记录，应标 UNKNOWN。

## 关键区分
- Windows 原生 Toast 测试成功，只证明本地 Windows 展示能力在该测试方式下可用。
- 从 chatgpt.com 页面调用 Notification API 成功，只证明浏览器站点权限与本地展示路径可用；不证明 ChatGPT 服务端 Web Push 订阅/发送成功。
- 自动化运行记录无 last_run/latest_result 时，不能说“服务端推送已发出但 Windows 丢失”。
- ChatGPT Settings 截图中显示 Push，只证明偏好选择，不证明 Chrome site permission 或 Windows 横幅设置。
- Chrome permission 为 granted 也不证明当前 profile/正在使用的 ChatGPT 域名、后台服务工作者订阅及服务端投递都正常。

## 诊断顺序
1. 只读检查 Codex 当前入口与独立工作区安全性。
2. 记录上游提供的自动化执行记录线索；不要试图访问隐藏 API。
3. 确认实际浏览器、活动 profile（只记录匿名 profile 标签）、ChatGPT 实际域名。
4. 只读核验该域名的通知权限；禁止读取整个浏览器 Preferences 或敏感数据。
5. 只读核验 Windows 通知总开关、Chrome 应用通知、横幅/通知中心、勿扰/专注状态。
6. 在不安装依赖、不提权的前提下，先尝试 Windows 本地测试通知；再视条件尝试 ChatGPT 页面 Notification API 测试。
7. 汇总各层结论，指出唯一最可能断点及最短用户动作；无法验证的层级明确 UNKNOWN。

## 报告要求
使用层级矩阵：层级 / 检查方式 / 结果（PASS、FAIL、UNKNOWN、NOT RUN）/ 证据时间 / 解释边界。不要上传原始截图、账户资料、绝对路径、用户名、浏览器完整配置或系统原始日志。
