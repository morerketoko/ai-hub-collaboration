# OP13-PI-20261206-01 · OnePlus 13 只读诊断

## 1. 结论摘要

**PARTIAL，暂勿重锁。** 手机仍处于解锁状态。它与 Android 16 的 DEVICE 必要条件冲突，也是 Play Protect 认证失败的首要已知风险。没有证据确定哪个分区被改动，或确认 Google 后台的唯一拒绝原因。空标签和 Remote 配对报错分别保留证据边界。若眼下只需远程连接，优先考虑另一台可信的已认证手机，避免为配对冒险改系统。

## 2. 授权、基线与停止条件

Codex 负责规划和执行，ChatGPT 独立复核。任务基线 0c803610e3194ab359fa7877750206950064fba0，上游任务快照 87668b951cd3c744025ce3c5409c089ce23b13af。仅本任务文档可写。先领取并回读，启动后[发布计划](https://github.com/morerketoko/ai-hub-collaboration/blob/cfbf556459de4c7e5c2e3f7ab5f75fe971b815fa/.ai/tasks/OP13-PI-20261206-01/PLAN.md)，再查设备。目标歧义、需要写入或提权、无法脱敏均止步。无法独立核实地区和完整签名固件，已停止包匹配。

## 3. 实际执行（命令与退出码）

见 [validation.log](validation.log)。adb devices -l 返回 0。唯一在线非网络候选的品牌、厂商、产品、设备名匹配，另一个离线回环未发 shell 命令。全部设备命令显式定向。getprop、id、包查询均返回 0。两种 su 查找均返回 1。仅使用公开文档和官方支持列表，不读取账号、配对票据或原始日志。截图信息仅按任务书转述，未重新触发测试。

## 4. 修复明细

本轮零设备修复。以下每项涉及改动或新增授权的操作均需另行批准。

1. **只需 Remote**。先核对电脑在线、未休眠、两端账号及工作区一致，确认时间、网络和官方应用版本。可另行授权使用同一可信电脑和账号、另一台已认证且未改机的手机及新二维码对照。成功仅提高原手机环境相关性，无法单独证明完整性门槛。两机都失败则优先找 OpenAI 支持排查会话、工作区与服务状态。不要分享二维码。对照结束后可撤销新增连接。
2. **只处理认证**。先记录商店“关于”里的确切提示，区分网络、服务过旧和明确提示解锁。若是网络或时间异常，先核对后按授权逐项纠正，保留旧值供恢复。若官方渠道提示更新，再单项更新商店或服务并复测。更新不保证可降级。GSF 已启用，不建议侧载或清数据。若明确提示解锁，转厂商核验，停止反复清缓存。
3. **核验原厂状态**。向[一加中国服务中心](https://www.oneplus.com/cn/support/service-center)核对销售地区、型号、当前构建、是否跨区、启动链和两个槽位的签名镜像、回滚保护及厂商认可的恢复方案。仅在厂商确认镜像不一致或确有必要时讨论完整原厂恢复。恢复出厂会清用户数据，不能据此认定被改镜像已恢复。
4. **最后才讨论重锁**。需厂商确认该机型支持、所有相关分区和目标槽位为匹配的官方签名版本、恢复后可正常启动、无残留补丁或版本冲突，先验证备份可恢复、账号找回及售后救援路径。刷写、清除数据、锁状态变更逐项另批。任何条件未知立即停止。锁状态切换应按会清数据处理；不兼容镜像在锁定时可能被拒绝启动，导致变砖或需送修。没有可靠的一键回滚，不保证解决配对。

## 5. 验收矩阵

|项目|执行端结果|依据或缺口|
|---|---|---|
|AC-1|PASS|计划先行，两次证据修订，审查待上游|
|AC-2|PASS|唯一在线目标和回环排除|
|AC-3|PASS|启动、版本、槽位及有限 Root 检查，bootloader 版本空|
|AC-4|PASS|三包均安装且在启用列表|
|AC-5|PASS|官方定义已核，弹窗逐级原因 UNKNOWN|
|AC-6|UNKNOWN|没有配对错误到具体 API 的官方映射|
|AC-7|PARTIAL|型号和售后渠道可查，精确固件与重锁适配 BLOCKED|
|AC-8|PASS|仅建议，含审批、停止和恢复边界|
|AC-9|PASS|本目录证据和独立回执，固定提交见回执及 TASK|

## 6. 调查发现（按价值排序）

**启动链。** flash.locked=0、vbmeta.device_state=unlocked、verifiedbootstate=orange 一致，符合 [AOSP 启动流程](https://source.android.com/docs/security/features/verifiedboot/boot-flow)。verity enforcing 说明强制校验策略，不能证明整机原厂。当前槽 _a，AVB 1.3、vbmeta AVB 1.2。shell 身份可见范围内无 su、三个管理器关键词未命中，不能排除改名、隐藏、残留或历史 Root。user/release-keys 不能替代签名校验。[AOSP 锁状态及数据清除](https://source.android.com/docs/security/features/verifiedboot/device-state)。

**型号与认证。** [Google 支持清单入口](https://support.google.com/googleplay/answer/1727131?hl=en)所链[设备表](https://storage.googleapis.com/play_public/supported_devices.html)有 OnePlus 13 / OP5D0DL1 / PJZ110 精确记录。与实机吻合。当前 OTA 标识 PJZ110_11.C.93_1930_202608031342、Android 16、补丁 2026-08-01。清单不认证此刻安装的镜像。[一加规格页](https://www.oneplus.com/cn/13/specs)也不能证明具体包匹配。根据 [Google 认证排障](https://support.google.com/googleplay/answer/7165974?hl=en)，认证涉及 Android 兼容性与授权，解锁、非原厂系统、Root 或服务问题均应区分。关闭恶意应用扫描不会修复认证。商店 43.7.20-23 与转述一致，Play services 26.46.33、GSF 16-15304122 均启用。无缺件证据，不能证明版本最新、运行健康或服务端注册正常。

**完整性。** [Google 自测说明](https://developer.android.com/google/play/integrity/additional-tools?hl=en)明确商店 Check integrity 包括默认和可选 verdict。[API 契约](https://developer.android.com/google/play/integrity/verdicts)区分三个标签。Android 13 以上 BASIC 可容许解锁，要求 Google 提供证明信任根。DEVICE 要求硬件证明锁定和认证厂商系统。STRONG 还要求 DEVICE 且所有相关分区含系统、供应商的补丁在一年内。一个补丁日期不足。现场状态强烈预示 DEVICE 和 STRONG 条件不满足，BASIC 未知。应用调用还受可选配置及许可条件影响，无标签时字段可缺省。不能把应用返回结构直接套到自测弹窗。撤回“Labels: [] 就是三项分别失败”的推断。只能确认据报该次没有显示正向标签，没有原始裁决或逐项原因。

**配对。** [OpenAI 移动端排障](https://help.openai.com/en/articles/7910461-troubleshooting-the-chatgpt-mobile-app)提到设备检查、时间、网络及未修改设备对照。[Remote 说明](https://developers.openai.com/training/walkthroughs/working-on-your-phone)列明扫码和账号、工作区条件。查到的官方资料没有把 preauth_cookie_device_check_failed 对应到 Play Integrity、指定标签或 Play Protect 认证。泛称 DeviceCheckError 不能替代精确映射。同一手机同现，不足以证实相关强度或因果。

## 7. 偏离、风险与限制

可选日志因缺少可可靠脱敏且能定位原事件的依据未取。未复测配对、未运行认证修复、未下载镜像。仅厂商或服务端的匹配证据能进一步收窄关键未知。未收到独立审查，未代写 PLAN-REVIEW.md。任务白名单仅本目录，不改公共索引。
