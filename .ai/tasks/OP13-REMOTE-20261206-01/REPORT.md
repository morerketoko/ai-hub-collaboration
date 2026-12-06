# OP13-REMOTE-20261206-01 · 现有手机与电脑的 Remote 配对排查

## 1. 结论摘要

**只读调查已完成，精确拒绝原因 UNKNOWN。** 目前没有组件缺失、Chrome 未设为默认、WebView 提供者不一致或自动时间开关关闭的证据。没有理由据此更换浏览器、清数据或重新扫码。最有价值的下一项证据是电脑端是否已保留这部手机的配对关系。只查看现有列表即可，见第 4 节。

## 2. 授权、基线与停止条件

任务来源 482582bb9d216f1fb2124e46699e1429fbf07b4c，基线 0c803610e3194ab359fa7877750206950064fba0。Codex 规划和执行，ChatGPT 独立复核。新分支未带旧任务目录，已在临时分离工作树核对 [ACCEPTED / PARTIAL](https://github.com/morerketoko/ai-hub-collaboration/blob/8e58ce8148f80e7fc2ed1e52363d1ce27412e96e/.ai/tasks/OP13-PI-20261206-01/REVIEW.md) 和批准成果后由 taskctl 检查依赖，临时树已清理。

沿用[上轮报告](https://github.com/morerketoko/ai-hub-collaboration/blob/f517a86490b7f098b8b769638011efb42a3945c7/.ai/tasks/OP13-PI-20261206-01/REPORT.md)的启动状态、认证现象和空标签证据边界，未重做完整性检测。上轮换机建议不适用。本轮仅文档可写。凡需新扫码、读取身份信息、原始日志或修改配置的路径均停止。

## 3. 实际执行（命令与退出码）

[脱敏记录](validation.log)列出命令、退出码和范围。ADB 目标检查、包查询、WebView 服务、链接解析、开关查询均返回 0。唯一非网络候选的 PJZ110 / OP5D0DL1 匹配，另一个回环本轮在线，已排除。Windows 安装包 OpenAI.Codex 版本 26.1123.13983.0，仅说明安装记录。

|手机组件|版本|可见更新日期|用户 0 状态|
|---|---|---|---|
|ChatGPT · com.openai.chatgpt|1.2026.328|2026-12-04|启用|
|Chrome · com.android.chrome|158.0.8127.92|2026-11-29|启用|
|Android System WebView · com.google.android.webview|158.0.8127.92|2026-12-06|启用|
|Google Play services · com.google.android.gms|26.46.33|2026-12-06|启用|

ChatGPT 首次安装记录为 2025-07-04，安装来源字段为 Google Play。各包 installed=true，enabled=0 表示默认，启用列表均精确命中。WebView 当前与首选一致。自动日期时间、自动时区、Wi-Fi 和移动数据开关均开，飞行模式关。开关不能证明时钟准确、实际路由、蜂窝可用性或两端请求可达。更新时间与错误先后关系未知，不据此判断版本已最新。

只读解析对照固定当前用户、VIEW、BROWSABLE、HTTPS 与根路径，只改变主机名。保留测试域与公开登录域均解析到 Chrome。未启动浏览器、未发送请求。若仅登录域无处理器，才支持该域分派异常。此次只降低通用 HTTPS 分派失败的可能性，不能验证应用内浏览器、具体回调或配对令牌。

## 4. 修复明细与唯一建议

没有执行修复。**待用户自行查看一次**：保持同一台电脑、同一手机、原网络和现有登录状态不变，仅把观察点从手机报错切到电脑端已有的 Remote Control / 远程控制配对列表。只看是否已有这部手机的记录。无需提供设备名、截图或账号。不要点设置配对、添加、移除或开关；如直接出现二维码、登录要求或没有可辨识列表，立即退出。

|观察结果|能区分什么|
|---|---|
|已有记录|电脑保留了关联，不能认定从未配对。可能是旧记录，不能证明本次成功或当前可连接。|
|列表明确为空|没有可见持久关联，优先定位配对建立或保存阶段。仍可能是工作区差异或显示不同步，不能据此断定设备检查失败。|
|不可判读|记 UNKNOWN，停止。不要用新扫码补证。|

这是改变观察端的单变量检查，不能证明因果。无后备操作。若仍需确诊，缺少原失败请求所属阶段和服务端拒绝类别；只能由 OpenAI 支持在私密渠道核对，本轮未联系、未收集请求标识。

## 5. 验收矩阵

|项|执行端结果|依据|
|---|---|---|
|AC-1|PASS|固定验收、旧报告和计划复核，未重测完整性|
|AC-2|PASS|四包、默认处理器、提供者及日期见第 3 节|
|AC-3|PASS|仅布尔开关，实际连接质量 UNKNOWN|
|AC-4|PASS|完成安全评估，日志内容 UNKNOWN|
|AC-5|PASS|一手来源见第 6 节，精确映射 UNKNOWN|
|AC-6|PASS|一项待用户观察，结果 UNKNOWN，无后备|
|AC-7|PASS|零扫码，零配置变更，未访问凭据|
|AC-8|PASS|命令见日志，成果 SHA 与回读见回执和 TASK|

## 6. 调查发现（按价值排序）

1. [OpenAI 发布说明](https://help.openai.com/en/articles/6825453-chatgpt-release-notes)明确 Remote 采用移动设备与主机一对一认证配对，退出登录可关闭远控但保留配对。因此“已配对”和“当前可用”应分开看。[官方手机工作指南](https://developers.openai.com/training/walkthroughs/working-on-your-phone)要求电脑保持唤醒、在线，两端同账号和工作区。未读取这些身份信息。
2. [移动端排障](https://help.openai.com/en/articles/7910461-troubleshooting-the-chatgpt-mobile-app)把时间、网络和设备环境列为检查方向。没有公开证据把通用 DeviceCheckError 等同于 preauth_cookie_device_check_failed，也没有证实 Remote 必须取得某一 Play Integrity 标签。上轮已知解锁仅是候选因素。
3. [OpenAI 登录排障](https://help.openai.com/en/articles/7426629-why-cant-i-log-in-to-chatgpt)针对 Android 登录页无法打开或完成建议默认 Chrome，另提及网页 Cookie 和 JavaScript。当前静态配置符合这项建议。官方资料未明确本次扫码是否经过 Chrome、WebView、特定回调或哪一项服务端校验。错误字符串不能证明 Cookie 被阻止。

## 7. 偏离、风险与限制

现存日志没有已确认能在读取前隔离敏感内容的专用错误字段。按进程或标签过滤仍可能带出链接、票据和用户信息，故未读取原始手机或电脑日志。只有将来存在预先脱敏的结构化来源时，才适合仅匹配组件和精确错误枚举，拒绝其余字段；不为此复现。账户一致性、历史请求阶段、当前配对列表及服务端策略仍 UNKNOWN。未代写独立审查，未修改共享索引。
