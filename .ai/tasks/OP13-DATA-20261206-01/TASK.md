---
task_id: OP13-DATA-20261206-01
issuer: chatgpt
executor: codex
planner: codex
reviewer: chatgpt
planning_mode: COLLABORATIVE
mode: C
authorization: READ_ONLY
objective: "使用现有 USB ADB 连接，对 OnePlus PJZ110 只读核验官方原厂恢复路径是否存在不清除用户数据的阶段，明确恢复系统镜像、OTA、回滚与 Bootloader relock 各自的数据风险，并提出可执行但未经批准不执行的安全方案。"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/f3eae5d46baf1606935862fc00a6d4d120185e00/.ai/tasks/OP13-REMOTE-20261206-01/REVIEW.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/8e58ce8148f80e7fc2ed1e52363d1ce27412e96e/.ai/tasks/OP13-PI-20261206-01/REVIEW.md"
  - "https://source.android.com/docs/security/features/verifiedboot/device-state"
  - "https://source.android.com/docs/core/architecture/bootloader/locking_unlocking"
  - "https://service.oneplus.com/global/search/search-detail?id=2096330"
  - "https://community.oneplus.com/thread/2224228344713445385"
allowed_scope:
  - .ai/tasks/OP13-DATA-20261206-01/
forbidden_scope:
  - "main、其他任务分支及任何其他仓库；不得合并、强推、覆盖或删除已有成果"
  - "不得刷写任何分区、安装 OTA/本地升级包、降级、恢复出厂、清除数据、重启、进入 fastboot/bootloader、锁定或解锁 Bootloader"
  - "不得安装/卸载/启用 Root、Magisk、KernelSU、APatch 或完整性伪装模块；不得绕过 Play Integrity"
  - "不得修改手机设置、应用数据、账号状态、电脑 ADB/Codex/代理/驱动配置；不得安装依赖或付费服务"
  - "不得读取用户存储、照片、聊天记录、应用私有数据、账号资料、Cookie、令牌、密码或无关文件"
  - "不得将设备序列号、ADB transport ID、账号标识、IP、个人路径、完整日志或私人数据上传到公开仓库"
  - "不得承诺恢复过程无数据损失；不得将 OTA 保数据与 Bootloader relock 保数据混为一谈"
depends_on:
  - OP13-PI-20261206-01
deliverables:
  - .ai/tasks/OP13-DATA-20261206-01/PLAN.md
  - .ai/tasks/OP13-DATA-20261206-01/REPORT.md
  - .ai/tasks/OP13-DATA-20261206-01/RECEIPT.md
  - .ai/tasks/OP13-DATA-20261206-01/validation.log
  - .ai/tasks/OP13-DATA-20261206-01/PLAN-REVIEW.md
acceptance:
  - "AC-1 先核对前序任务已验收结果与当前 ADB 环境；只对唯一在线物理 PJZ110 使用显式设备选择，不对 loopback/emulator 运行 shell"
  - "AC-2 只读确认当前完整 build/fingerprint/OTA 标识/地区可见线索/槽位/安全补丁及必要版本；不访问用户数据"
  - "AC-3 通过 OnePlus 官方资料核验 PJZ110 的官方更新、完整恢复、回滚与售后恢复渠道；第三方包仅作风险对照，不作为推荐方案"
  - "AC-4 明确区分 OTA 覆盖更新、官方完整恢复包、回滚包、分区刷写和 Bootloader relock；每种方式分别标明是否保证保留用户数据、已知擦除行为和未知条件"
  - "AC-5 以 AOSP 官方规范说明 relock/状态转换的数据清除要求，并结合 Android 15+ CDD 与 OnePlus 13 官方回滚说明核验；不得暗示 relock 无损"
  - "AC-6 评估是否存在经 OnePlus 官方明确支持、可在不清除用户数据且不重锁前提下恢复原厂签名镜像的路径；若没有明确依据，结论为 UNKNOWN/BLOCKED，不猜"
  - "AC-7 形成明确的分阶段建议：数据备份前可做什么、备份后哪些操作会清除数据、重锁前必须满足哪些固件/槽位/签名条件；不实际执行任何修改"
  - "AC-8 交付脱敏命令、退出码、官方来源、验收矩阵、固定 SHA 和远端回读；未验证项标 UNKNOWN"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
claimed_by: codex
claimed_at: "2026-12-06T13:25:45+08:00"
artifact_sha: 41041972a7609223c060cf018d12350bad072f6c
receipt_sha: 4d56570ac7680e4868e5262db59c923b89397780
remote_head_sha: 4d56570ac7680e4868e5262db59c923b89397780
head_sha: 41041972a7609223c060cf018d12350bad072f6c
updated_at: "2026-12-06T13:52:00+08:00"
branch: task/OP13-DATA-20261206-01
result: PARTIAL
artifact_sha: 41041972a7609223c060cf018d12350bad072f6c
head_sha: 41041972a7609223c060cf018d12350bad072f6c
receipt_sha: 4d56570ac7680e4868e5262db59c923b89397780
remote_head_sha: 01094d392a9d1e16d9a8041a0f7a35081eb488bf
---

# OP13-DATA-20261206-01 — PJZ110 原厂恢复与数据安全评估

## 1. 用户目标

用户希望恢复曾 Root 的 OnePlus 13（PJZ110）原厂安全状态，以解决 Google Play Protect 未认证及 ChatGPT/Codex Remote 预认证疑似故障；但明确条件是**不能在未告知的情况下丢失个人数据**。用户授权通过 AI-Hub 让 Codex 使用当前电脑已连接的 ADB 做调查。

本任务仅 READ_ONLY。Codex 可以在用户电脑上使用已授权 ADB 对手机做只读检查，但不得对设备做任何状态修改。不要要求用户重复手动搬运长指令。

## 2. 已知证据

前序任务 OP13-PI-20261206-01 已独立验收 ACCEPTED / PARTIAL：
- 目标：OnePlus PJZ110 / OP5D0DL1，Android 16。
- 当前系统 OTA 标识曾读取为 PJZ110_11.C.93_1930_202608031342。
- Bootloader：flash.locked=0，vbmeta.device_state=unlocked，verifiedbootstate=orange，veritymode=enforcing，当前槽 _a。
- Play Protect 显示设备未认证。
- 用户曾 Root，称已恢复；卸载方式和镜像恢复范围未知。
- Google 支持设备表中有 OnePlus 13 / OP5D0DL1 / PJZ110，但不证明当前安装 build 为厂商认证镜像。
- 用户当前没有另一台未 Root Android 设备。
- 之前 ADB 已能识别并读取唯一在线 PJZ110，另有 loopback transport 必须排除。

前序报告和审查：
- https://github.com/morerketoko/ai-hub-collaboration/blob/f517a86490b7f098b8b769638011efb42a3945c7/.ai/tasks/OP13-PI-20261206-01/REPORT.md
- https://github.com/morerketoko/ai-hub-collaboration/blob/8e58ce8148f80e7fc2ed1e52363d1ce27412e96e/.ai/tasks/OP13-PI-20261206-01/REVIEW.md
- https://github.com/morerketoko/ai-hub-collaboration/blob/f3eae5d46baf1606935862fc00a6d4d120185e00/.ai/tasks/OP13-REMOTE-20261206-01/REVIEW.md

## 3. 关键数据安全事实（不可弱化）

AOSP 官方 Verified Boot device-state 文档说明，设备在 LOCKED/UNLOCKED 状态之间转换会擦除 data partitions；Android bootloader locking/unlocking 文档也说明 relock 会重置设备。Android 15 CDD 对擦除要求更明确。OnePlus 13 官方社区回滚说明对指定 rollback package 明确提示会擦除所有数据。普通 OTA 更新通常不等于 relock，但不应把“通常保数据”承诺成特定恢复流程一定保数据。

官方来源：
- AOSP device state: https://source.android.com/docs/security/features/verifiedboot/device-state
- AOSP lock/unlock: https://source.android.com/docs/core/architecture/bootloader/locking_unlocking
- Android 15 CDD: https://source.android.com/docs/compatibility/15/android-15-cdd
- OnePlus software update backup recommendation: https://service.oneplus.com/global/search/search-detail?id=2096330
- OnePlus 13 rollback package warning: https://community.oneplus.com/thread/2224228344713445385

**本任务不得执行 relock、刷写、OTA、回滚、清除数据或重启。**

## 4. 调查工作

1. 检查 Codex 当前工作区冲突；不得打断或覆盖其他任务。必要时隔离 worktree。
2. 使用 ADB 只读检查设备当前 build、OTA 标识、槽位和启动属性。明确指定设备，不对 loopback/emulator 发送 shell。
3. 通过 OnePlus 中国大陆官方支持、官方 OS 更新入口及服务中心信息核验 PJZ110 对应的公开恢复渠道。若找不到官方完整包或官方 relock 指引，明确报告，不用第三方 ROM 站补空。
4. 对每种可能操作分别说明：
   - 常规 OTA 更新是否通常保留数据，哪些情况可能要求 wipe；
   - 官方完整恢复包/本地升级包是否有保数据承诺；
   - 回滚包是否明确 wipe；
   - 分区刷写对 userdata 的影响取决于具体命令/包，不能保证；
   - Bootloader relock 会擦除数据，且错误镜像可能导致无法启动。
5. 评估是否存在官方支持的“保留 userdata 恢复原厂签名镜像，但暂不 relock”的阶段。即使有，也不能保证 Google DEVICE integrity 恢复，因为当前 Bootloader 仍 unlocked。
6. 给出恢复路径的前提、数据风险、失败模式、厂商核验问题清单，以及最少的用户决策点。
7. 如果需要向一加售后咨询，只提供可复制的问题草稿和官方联系入口；不要代用户提交个人信息、设备 IMEI 或购买凭据。

## 5. 停止条件

- ADB 设备不唯一或未授权；
- 任何命令涉及写入、重启、进入 bootloader、安装、清除、锁定或解锁；
- 需要访问私人用户数据或账号；
- 无法确认官方包的精确型号、地区、版本和签名；
- 官方文档不足以证明某恢复路径保数据；
- 发现恢复必须擦除数据而用户尚未明确授权。

## 6. 最终交付

给出一张“操作类型 × 数据风险 × 认证效果 × 证据等级”表；明确哪些可以安全先做、哪些必须备份、哪些必须用户另行批准。不得执行任何恢复动作。报告按 AI Workflow v1.1 七节，记录固定 base/artifact/receipt/remote head SHA 和回读证据。
| 2026-12-06 13:25 | CLAIMED | codex |  |
| 2026-12-06 13:26 | RUNNING | codex |  |
| 2026-12-06 13:31 | SUBMITTED | codex |  |

| 2026-12-06 13:52 | ACCEPTED | chatgpt | 独立验收：PARTIAL；国行保资料恢复路径仍无厂商承诺，CDD OTA 条款引用需更正说明 |
