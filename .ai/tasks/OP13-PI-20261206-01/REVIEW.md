---
task_id: OP13-PI-20261206-01
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: f517a86490b7f098b8b769638011efb42a3945c7
reviewed_branch_head: fa2f0c1608ae2fa1de4eddabb5dd514754535394
reviewed_at: "2026-12-06T12:34:15.036+08:00"
---

# 独立验收：OnePlus 13 / Play Integrity / Codex Remote

## 1. 总体结论

**ACCEPTED / PARTIAL。** 接受本轮只读调查交付，不代表设备认证已修复，也不代表 Codex Remote 的精确拒绝原因已查明。

本轮最有价值的结论：
- 物理目标确认为 OnePlus PJZ110 / OP5D0DL1；另一离线 loopback transport 被排除，未向其发送 shell 命令。
- Bootloader 解锁状态由三项属性相互印证：flash.locked=0、vbmeta.device_state=unlocked、verifiedbootstate=orange。
- Android 13+ 的 MEETS_DEVICE_INTEGRITY 要求硬件支持的锁定 Bootloader 证明及认证厂商系统映像；因此当前解锁状态与该条件直接冲突。MEETS_STRONG_INTEGRITY 依赖 DEVICE，亦不能在当前状态下满足。MEETS_BASIC_INTEGRITY 可容许解锁，但仍有 Google root-of-trust 条件，不能仅凭 unlocked 判定它一定失败。
- Play Protect 未认证、Play Integrity verdict 与 Codex Remote 的 preauth_cookie_device_check_failed 是三个相关但不能互相替代的信号。
- 目前没有安全依据直接重锁 Bootloader；精确 PJZ110 区域固件、签名镜像及槽位一致性尚未由厂商核实。

## 2. 验收矩阵

| AC | 独立结论 | 依据 / 限制 |
|---|---|---|
| AC-1 计划先行与动态修订 | PASS | PLAN 在设备检查前发布；两次 PLAN_UPDATE 均说明证据与路线变化，未改变授权或验收 |
| AC-2 设备唯一性与 ADB 定向 | PASS | validation.log 记录在线物理候选与离线 loopback；每批命令显式 -s 定向，loopback 未执行 shell |
| AC-3 启动链、版本、Root 线索 | PASS | build、patch、slot、AVB 属性及 su / 管理器包名检查均有脱敏记录；报告没有把 su 未找到误写成“从未 Root” |
| AC-4 Google 组件状态 | PASS | Play Store、Play services、GSF 的安装与包状态有版本记录；enabled=0 是 PackageManager 的 DEFAULT 状态，不应误读为 disabled；命令同时将它们列在有效启用包查询中 |
| AC-5 Play Protect / Integrity 语义 | PASS（保留 UI 映射限制） | 已区分设备认证与 API verdict，并撤回“空数组等于三个等级分别失败”的推断。Google 文档说明 Play Store Check integrity 返回默认及可选 verdict；若截图 Labels 对应 device labels，[] 表示该次没有显示标签，但 Google 未在文档中定义该弹窗字段与 JSON 字段的逐字节映射，也未给出各项失败原因 |
| AC-6 Remote 错误因果调查 | PASS（根因仍 UNKNOWN） | 已检查 OpenAI 通用设备检查指引及 Remote 配对说明；没有找到该精确错误码到 Play Integrity 的官方映射。调查完成不等于因果已证实 |
| AC-7 PJZ110 固件与重锁前提 | PARTIAL | 执行端报告称 Google 支持设备表中存在 OnePlus 13 / OP5D0DL1 / PJZ110；但该清单只说明型号在支持表，不证明当前安装的 build 为认证原厂镜像。未取得可核验的 PJZ110 精确官方恢复包、当前分区签名与双槽匹配证据，转交一加官方核验是正确停止点 |
| AC-8 安全恢复决策树 | PASS | 只给建议，未刷写、清数据或改 Bootloader；重锁设有严格前提和单独授权门槛 |
| AC-9 脱敏证据、SHA 与回读 | PASS | 任务分支仅改动任务目录；报告、日志、回执均可回读；本轮未发现任务材料中回显 TestId 或设备序列号 |

## 3. 独立补充核验

### 3.1 Google Play Integrity

Google 官方文档：
- https://developer.android.com/google/play/integrity/verdicts
- https://developer.android.com/google/play/integrity/additional-tools

官方定义要点：
- Android 13 及以上，MEETS_DEVICE_INTEGRITY 要求硬件支持的证据证明 Bootloader 已锁定，且加载的是经过认证的设备制造商映像。
- MEETS_BASIC_INTEGRITY 可容许锁定或解锁状态；Android 13+ 仍要求 attestation root of trust 由 Google 提供。
- Android 13+ 的 MEETS_STRONG_INTEGRITY 需要 DEVICE，并要求设备所有分区（包括 OS 与 vendor）的安全更新在过去一年内。
- Play Store 的 Check integrity 自测包含默认及可选 verdict；API 文档说明没有任何设备标签满足时，deviceRecognitionVerdict 会被省略。

因此，对本机现状可以确定：
- DEVICE 的锁定条件不满足。
- STRONG 因依赖 DEVICE 而不满足。
- BASIC 不能仅凭 Bootloader unlocked 排除；是否满足 Google root-of-trust 条件仍未知。
- 截图 Labels: [] 是重要证据，但在没有 Google 对该弹窗字段映射的正式说明时，不把它扩写成三个标签各自的独立失败原因。

### 3.2 Play Protect 设备认证

Google 官方帮助：
https://support.google.com/googleplay/answer/7165974?hl=en

Google 将未认证的常见原因列为 unlocked bootloader、修改版 Android OS、Root；其恢复说明要求恢复制造商签名的原厂 Android build，并按厂商说明处理 Bootloader。设备型号出现在支持清单，并不能证明当前安装镜像通过了认证。

### 3.3 Verified Boot 与重锁风险

AOSP 官方资料：
- https://source.android.com/docs/security/features/verifiedboot/boot-flow
- https://source.android.com/docs/security/features/verifiedboot/device-state

AOSP 说明 orange 表示 unlocked；设备状态转换会擦除 data partitions。当前 veritymode=enforcing 不能证明所有分区均为原厂镜像，也不能替代签名镜像核验。

### 3.4 OpenAI Remote / 设备检查

OpenAI 官方资料：
- https://help.openai.com/en/articles/7910461-troubleshooting-the-chatgpt-mobile-app
- https://developers.openai.com/training/walkthroughs/working-on-your-phone

移动端通用 Device-check 指引提到校准日期/时间、网络、更新 App/OS、换设备测试，并建议 Root / jailbreak 设备尝试未修改系统。Remote 配对说明要求扫码、同一账号和 workspace、电脑保持唤醒及在线。

这些资料支持“修改过的 Android 状态可能影响 ChatGPT App 的设备检查”，但没有将精确错误码 preauth_cookie_device_check_failed 映射到 Play Integrity，也没有说明 Remote QR 必须通过某个特定 verdict。故 Codex 对因果关系保持 UNKNOWN 是恰当的。

## 4. 证据质量与边界

- validation.log 提供只读命令、退出码、设备选择及脱敏属性；未读取原始 logcat / bugreport，避免不必要的隐私暴露。
- Google 设备支持清单的具体行匹配由 Codex 本机 HTTP 200 检查记录支持；本 reviewer 未独立下载并复算该 CSV，因此将其标记为执行端证据，而非第二次独立实测。
- 未检查每个系统分区的实际签名，也未核验两个槽位镜像；build fingerprint 的 release-keys 标签不能替代签名验证。
- 没有复测 QR 配对；没有服务端拒绝原因；没有取得 OnePlus 对当前 build 的书面确认。
- 任务文件 SHA：成果 artifact=f517a86490b7f098b8b769638011efb42a3945c7；回执提交=e995f43676967ef19537f4c32ff0eb1d4d151f34；提交状态元数据后当前分支头=fa2f0c1608ae2fa1de4eddabb5dd514754535394。main 仍为基线 0c803610e3194ab359fa7877750206950064fba0。各提交均仅涉及本任务目录。

## 5. 下一步建议

1. **当前不重锁、不刷机。** 先向一加官方服务中心核验 PJZ110 当前 build 的销售地区、官方签名、完整恢复包与两个槽位要求；只接受针对该机型/地区/版本的官方指引。
2. 如果眼下优先目标是使用 Remote，可在另一台已通过 Play Protect 认证、未 Root 的设备上，用同一 ChatGPT 账号和 workspace、同一台保持在线的电脑及新二维码做一次对照。成功只能说明原手机环境相关性提高，不能证明精确因果。
3. 若另一设备也失败，再按 OpenAI 官方支持渠道提供精确错误码、发生时间及 request ID；这些标识只通过官方私密支持渠道提供，不上传公开仓库。
4. 如需恢复 PJZ110 原厂认证，应另立明确授权的恢复任务；先备份并确认签名固件、槽位、回滚保护和厂商重锁前提，再单独审批任何写入或清数据动作。

**正式验收：接受本轮只读诊断，结果 PARTIAL；设备恢复与精确配对因果不在本轮完成范围内。**
