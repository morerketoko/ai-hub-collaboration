---
task_id: OP13-DATA-20261206-01
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: 41041972a7609223c060cf018d12350bad072f6c
reviewed_branch_head: 01094d392a9d1e16d9a8041a0f7a35081eb488bf
reviewed_at: "2026-12-06T13:52:00+08:00"
---

# 独立验收：PJZ110 原厂恢复与数据安全评估

## 1. 总体结论

**ACCEPTED / PARTIAL。** 接受本轮只读调查及风险评估。没有找到适用于当前国行 PJZ110 / CN01 构建、明确保证“不重锁、不清除数据、恢复完整原厂签名镜像且原数据仍可解密”的一加官方流程。此结论是“未找到可核验承诺”，不是“官方绝对不存在”。

**当前不得刷机、不得回滚、不得重锁。** 不能把“某种 OTA 通常保留数据”推导成“当前已 Root/解锁设备可通过任意完整包无损恢复”。

## 2. 验收矩阵

| AC | 独立结论 | 依据 / 限制 |
|---|---|---|
| AC-1 前序结论与 ADB 目标 | PASS | 报告及 validation.log 有显式 USB 选择、唯一物理 PJZ110 与 loopback 排除记录。此处是对 Codex 日志的审查，不是 ChatGPT 独立重连手机 |
| AC-2 当前 build / 地区 / 槽位 | PASS | 记录 PJZ110_16.0.10.501(CN01)、API 36、first API 35、CN region、slot _a、A/B 与 Virtual A/B、补丁日期及解锁属性 |
| AC-3 官方渠道核验 | PARTIAL | 已检查 ColorOS 官方历史版本入口和一加/OPPO 中国服务入口；未取得 PJZ110 CN01 精确构建的官方恢复包或保资料服务承诺。入口受限不能证明售后内部工具不存在 |
| AC-4 各类操作的数据风险 | PASS | OTA、完整包/本地升级、售后恢复、回滚、分区写入、恢复出厂、Bootloader relock 已分开，不把安装入口等同数据承诺 |
| AC-5 relock 擦除要求 | PASS；OTA 引文需谨慎 | Android 15/16 CDD 9.10 C-1-11 和 AOSP Verified Boot 文档均支持 Bootloader lock/unlock 状态转换擦除数据。报告另称 Android 15/16 CDD §11 C-0-2 要求更新不清数据；本 reviewer 未能在当前 Android 15/16 CDD 页面核实该章节/条款，检索到的同类明确条款位于较早的 Android 12 CDD。应修正该精确引用，不能让它作为本机 OTA 保数据的直接承诺 |
| AC-6 官方保资料恢复路径 | UNKNOWN / BLOCKED | 没有取得 OnePlus 对该型号、CN01、当前来源构建、解锁状态、覆盖分区和数据解密的明确承诺；正确停止，不试包 |
| AC-7 分阶段建议 | PASS | 先备份与厂商咨询；清除、回滚、分区写入及 relock 分别列出；备份不等于操作授权 |
| AC-8 脱敏交付和回读 | PASS | 固定 artifact/receipt/remote head 可在任务元数据核对；提交只涉及本任务目录；没有设备数据或个人标识进入报告 |

## 3. 独立来源核验

### 3.1 Bootloader relock 必须按数据擦除处理

AOSP Verified Boot device-state：
https://source.android.com/docs/security/features/verifiedboot/device-state

文档明确：为保护用户数据，设备 LOCKED 与 UNLOCKED 状态转换都会 wipe data partitions。

AOSP Lock and unlock the bootloader：
https://source.android.com/docs/core/architecture/bootloader/locking_unlocking

文档描述 fastboot flashing lock 会锁定 Bootloader 并重置设备。

Android 15 CDD：
https://source.android.com/docs/compatibility/15/android-15-cdd?hl=en

Android 16 CDD：
https://source.android.com/docs/compatibility/16/android-16-cdd

两份当前 CDD 的 §9.10 C-1-11 均要求 Bootloader unlock 和 lock 时安全擦除所有用户数据，包括 userdata partition 和相关 NVRAM spaces。Android 15 的变更说明移除了对早期 C-1-8 至 C-1-11 要求的旧豁免说明。结合本机 first API 35，不能以“旧设备豁免”作为免擦除依据。

### 3.2 OTA 保数据与本机可否安全恢复是两个不同命题

Codex 报告引用“Android 15/16 CDD §11 C-0-2”作为更新机制必须不清除用户数据的依据。本 reviewer 当前可检索到的 Android 15/16 CDD 页面没有找到该节/条款；明确包含“update mechanism must support updates without wiping user data”的旧版条款可见于 Android 12 CDD §11：
https://source.android.com/docs/compatibility/android-cdd.pdf#page=141

AOSP OTA 资料说明完整 OTA、增量 OTA、A/B 与 User Data Checkpoint 的工作方式：
- https://source.android.com/docs/core/ota/tools
- https://source.android.com/docs/core/ota/ab
- https://source.android.com/docs/core/ota/user-data-checkpoint

这支持“正常设计的系统 OTA 以保留用户数据为目标，失败时可有回滚保护”等一般机制，但不能推出：
- 某个 OnePlus 本地升级 ZIP 一定保数据；
- 已修改或不匹配的分区仍能通过 OTA 前置校验；
- 官方完整恢复/救援工具不会 wipe；
- 恢复后用户数据加密密钥仍然可用；
- 保持 unlocked 的同时可恢复所有受影响分区为原厂签名镜像。

因此建议把“普通同地区、厂商支持的前向 OTA”表述为**通常设计为保数据，但须由厂商确认本机升级路径适用**；不把当前 Android 15/16 CDD §11 C-0-2 作为已核实引用。此处是来源编号更正，不改变“本机适用路径仍 UNKNOWN”的结论。

### 3.3 印度 ColorOS 17 回滚公告的适用范围

OnePlus Community 官方公告：
https://community.oneplus.com/thread/2224228344713445385

公告针对 OnePlus 13 的 India-only ColorOS 17 Open Beta，明确该回滚流程会擦除设备全部数据。它能证明**该特定印度 beta 回滚路径**有 wipe 风险，不能作为 PJZ110 CN01 的可用固件或恢复说明。Codex 将它限制为异地区风险案例、没有推荐包，是正确的。

### 3.4 中国官方入口

ColorOS 官方历史版本下载入口：
https://www.coloros.com/upgrade/rom/

当前页面将“历史版本下载”标注为仅支持 ColorOS 7 及以下。该限制只说明公开历史下载入口的覆盖范围，不证明一加售后内部不存在恢复工具。

一加中国支持/服务入口：
https://www.oneplus.com/cn/support/service-center

Codex 未找到覆盖 PJZ110 当前 CN01 构建及解锁状态的公开保资料恢复承诺。把问题转交厂商书面核验是合理停止点。

## 4. 关键事实与风险

本机报告的当前构建为 PJZ110_16.0.10.501(CN01)，Android 16 / API 36，first API 35，Bootloader unlocked。报告没有读取用户存储，也没有下载或刷写固件。

| 操作 | 数据风险 | 对认证的可能影响 | 当前建议 |
|---|---|---|---|
| 厂商支持的正常前向 OTA | 一般设计为保数据；本机是否可接受及失败救援未知 | 可能更新系统；不保证修复 Root 修改或恢复 DEVICE | 先向厂商核验，暂不执行 |
| 官方完整包 / 本地升级 | 入口名不等于保资料承诺；需核实包类型、前置 build、分区范围 | 可能覆盖部分系统镜像；保持 unlocked 仍不满足 DEVICE 锁定条件 | 无精确适配证明不试包 |
| 售后完整恢复 | 可能 wipe 或重建加密元数据 | 可能恢复原厂镜像，但结果需重新认证 | 要求书面说明数据处理和失败救援 |
| 官方回滚 | 特定 OnePlus 13 India beta 公告明确全清；不适用于 CN01 | 可能降版本/补丁，不解决 unlocked 本身 | 不用于本机 |
| 分区刷写 | 取决于命令、镜像、slot 和 userdata 操作；可能导致无法启动/解密 | 错误镜像可破坏 Verified Boot | 不执行 |
| 恢复出厂 | 清除本地用户数据；不会自动证明系统镜像已恢复 | 不保证恢复设备认证 | 不作为本问题的修复手段 |
| Bootloader relock | AOSP 明确擦除用户数据 | 是 DEVICE 的必要条件之一，但仍需可信厂商镜像及其他条件 | 必须备份后另行批准，当前禁止 |

## 5. 对用户的实际建议

当前最安全的行动是**先不操作手机**，把现有数据和可启动状态保留下来。向一加售后询问以下问题，并要求工单/书面回复：
1. 是否有适用于 PJZ110、当前 PJZ110_16.0.10.501(CN01)、当前解锁状态的官方完整签名修复流程？
2. 是否能保持 Bootloader unlocked，覆盖所有需要恢复的启动/系统/vendor 分区，同时不格式化 userdata、不重建数据加密密钥，并保证原数据仍可解密？
3. 若安装校验失败或更新中断，是否会触发 wipe？售后是否有保资料救援方案？
4. 是否必须先恢复特定官方构建，再单独 relock？rel​ock 是否必然全清？目标构建和两个槽位的要求是什么？
5. 当前是否存在官方支持的“保资料修复”服务；如果没有，请明确写明。

不要只接受“可以保资料刷机”这种笼统口头答复；要求确认型号、地区、源构建、目标构建、解锁状态、数据保留范围和失败处理。

## 6. 验收结论

本轮**接受，结果 PARTIAL**。Codex 完成了授权内只读调查，关键数据风险结论正确。保资料恢复路径和精确固件仍未知，停止执行是正确决定。CDD 更新条款的版本/章节引用需要更正说明，但不影响“relock 必须按清除数据处理”的结论。

没有授权或执行任何刷机、OTA、重锁、清除数据或售后联系。
