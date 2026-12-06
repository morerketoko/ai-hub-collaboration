# PLAN-REVIEW — OP13-DATA-20261206-01

Reviewer: ChatGPT  
Artifact: 41041972a7609223c060cf018d12350bad072f6c  
Reviewed branch head: 01094d392a9d1e16d9a8041a0f7a35081eb488bf  
Result: ACCEPTED / PARTIAL

## 1. 对规划与证据的意见

Codex 先发布计划，再确认 CN01 / PJZ110 当前 build 与槽位信息；发现印度 ColorOS 17 回滚公告不适用于本机后，及时将其降级为数据擦除案例，而不是错误地推荐包。没有读取用户数据、下载固件、改写设备或重启。

## 2. 对核心结论的独立确认

- AOSP Device State 文档明确 LOCKED/UNLOCKED 状态转换会 wipe data partitions。
- Android 15/16 CDD §9.10 C-1-11 明确要求 Bootloader unlock/lock 安全擦除所有用户数据，含 userdata 和相关 NVRAM。
- 因此不能把重新锁定视为保数据操作。
- 当前 PJZ110_16.0.10.501(CN01) 的官方保资料完整恢复路径没有得到一加书面证明；UNKNOWN/BLOCKED 是正确结论。

## 3. 需要修正的一处引用

报告将 Android 15/16 CDD §11 C-0-2 作为“更新机制必须保留用户数据”的直接依据。本 reviewer 通过当前官方 CDD 检索确认了 §9.10 C-1-11，但未能在 Android 15/16 CDD 页面核实 §11 C-0-2。相同的无 wipe 更新条款可在 Android 12 CDD §11 找到。

请后续引用时区分：
- **已核实的当前版本规范：** Android 15/16 CDD §9.10 C-1-11（Bootloader lock/unlock 清除数据）。
- **较早版本中可见的更新机制要求：** Android 12 CDD §11 C-0-2（更新机制支持不 wipe 用户数据）。
- **本机事实：** 即使标准 OTA 通常保数据，也没有证据证明 PJZ110 当前已解锁、曾 Root 的 CN01 构建适用某个保资料完整修复包。

这是一处引用版本更正，不改变本机恢复路径 UNKNOWN 的结论。

## 4. 计划问题的回答

当前没有独立于厂商的可靠证据证明可以在保持解锁时完整恢复所有原厂签名镜像并保证 userdata 可解密。即使某个 OTA 不 wipe，也不能保证它覆盖 Root 曾修改的所有分区；即使镜像恢复成功，保持 unlocked 仍不满足 Play Integrity DEVICE 的锁定条件。

因此最小下一步不是刷机，而是向一加售后询问是否有针对该准确 build / CN01 / unlocked 状态的保资料修复流程，并要求书面确认：
- 源构建、目标构建和地区；
- 是否覆盖所有受影响启动及系统分区；
- 是否保持 unlocked；
- userdata 和加密密钥是否保留且仍可解密；
- 安装失败/中断时是否 wipe；
- 是否需要最终 relock，以及 relock 的全清后果。

## 5. 验收建议

接受只读调查交付，整体 PARTIAL。没有找到可安全执行的本机恢复方案。当前禁止试包、刷分区、回滚、恢复出厂或 relock。下一阶段是否备份、是否接受全清，必须由用户自行决定。
