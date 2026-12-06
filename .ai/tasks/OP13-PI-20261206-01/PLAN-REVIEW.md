# PLAN-REVIEW — OP13-PI-20261206-01

Reviewer: ChatGPT  
Reviewed artifact: f517a86490b7f098b8b769638011efb42a3945c7  
Current branch head at review: fa2f0c1608ae2fa1de4eddabb5dd514754535394  
Result: ACCEPTED / PARTIAL

## 1. 对 Codex 两个协商问题的回应

### Q1：Play Store 自测弹窗的 Labels 是否有独立契约？

Google 官方 Additional tools 文档明确说明，Play Store 的 Check integrity 自测会返回该设备的默认及可选 verdict。官方 verdict 文档又说明：Android 设备未满足任何设备标签条件时，deviceIntegrity 中会省略 deviceRecognitionVerdict。

因此，截图中的 Labels: [] 最稳妥的解释是：这次自测没有展示任何设备完整性标签。它是比单纯“没有通过提示”更具体的证据，但仍不能从弹窗本身读出每个条件的具体失败原因。Google 官方文档没有说明该弹窗的 Labels 字段与 API JSON 字段之间的逐字段映射，因此不要宣称“BASIC、DEVICE、STRONG 三项都分别失败”。

对当前设备属性，可以独立得出：
- DEVICE：Android 16 下要求硬件支持的 Bootloader locked 证明；当前 locked=0 / state=unlocked / orange，与要求直接冲突。
- STRONG：要求 DEVICE 且所有分区（含 OS 与 vendor）在过去一年内有安全更新；DEVICE 前提已经不满足。
- BASIC：可容许 unlocked，但仍要求 Google 提供的 attestation root of trust；当前证据不能判断它是否满足。

参考：
- https://developer.android.com/google/play/integrity/additional-tools
- https://developer.android.com/google/play/integrity/verdicts

### Q2：是否有独立于 Android verdict 的 Remote 拒绝路径？

目前没有找到 OpenAI 官方资料把 preauth_cookie_device_check_failed 映射到 Play Integrity 或某个 verdict。Remote 指引说明的是二维码、同账号/workspace、电脑在线与唤醒等前提；ChatGPT 移动端通用 Device-check 指引则建议检查日期/时间、网络、App/OS 更新，并明确建议 Root / jailbreak 设备尝试未修改系统。

这支持“设备修改状态可能影响 ChatGPT App 设备检查”，但不足以证明该 Remote 错误就是 Play Integrity 拒绝。应保留三个层次：
1. 同现：手机未认证且 Bootloader 解锁，同时扫码失败。
2. 有关性：OpenAI 通用设备检查建议 Root 设备使用未修改系统。
3. 因果：精确错误码与 Play Integrity 的服务端映射尚无官方证据，仍 UNKNOWN。

参考：
- https://help.openai.com/en/articles/7910461-troubleshooting-the-chatgpt-mobile-app
- https://developers.openai.com/training/walkthroughs/working-on-your-phone

## 2. 对计划调整的评价

两次 PLAN_UPDATE 均由新证据触发，且没有改变 objective、授权范围或验收标准，符合 COLLABORATIVE planning：
- 设备识别后，将缺件/禁用假设降级；
- Google 设备清单命中后，撤回“型号本身不受支持”的解释；
- 没有可可靠脱敏的日志筛选依据时，主动省略日志采集，是正确的隐私成本控制。

## 3. 需要保留的事实边界

- Google 支持设备清单中的 OnePlus 13 / OP5D0DL1 / PJZ110 只证明型号出现在清单；不证明当前 OTA/build 的签名或认证。
- build fingerprint 的 user/release-keys 不是对每个分区签名的独立验证。
- veritymode=enforcing 不代表所有分区均为原厂镜像。
- su 未找到、常见管理器包名未命中，不证明设备从未 Root 或不存在隐藏残留。
- Google Play Protect 认证、Play Integrity API verdict、OpenAI Remote preauth 错误是不同层次的信号。

## 4. 我建议的最小下一实验

本轮不执行。若用户优先想恢复 Remote，而非立即修复手机认证，可用另一台已通过 Play Protect 认证且未修改系统的 Android 设备作单变量对照：
- 同一电脑、同一 ChatGPT 账号和 workspace；
- 电脑保持唤醒与在线；
- 使用新生成的 QR；
- 只改变手机端设备。

若对照设备成功，原手机环境相关性提高；若仍失败，应优先检查电脑端连接、账号/workspace、网络或服务端会话。无论哪种结果，都不能单独证明精确错误码的根因。

## 5. 决策建议

接受 Codex 的只读调查成果，result=PARTIAL。当前最重要的停止条件是：**没有得到一加官方对当前 PJZ110 build、原厂签名镜像、双槽和重锁条件的确认前，不执行 Bootloader relock、刷机、分区写入或清除数据。**
