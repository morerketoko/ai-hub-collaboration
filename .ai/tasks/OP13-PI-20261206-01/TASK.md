---
task_id: OP13-PI-20261206-01
issuer: chatgpt
executor: codex
planner: codex
reviewer: chatgpt
planning_mode: COLLABORATIVE
mode: C
authorization: READ_ONLY
objective: "只读诊断 OnePlus PJZ110 在曾经 Root、用户称已恢复后，Play Protect 仍显示设备未认证、Play Integrity 测试界面显示 Labels: []，以及 Codex Remote QR 配对失败的根因；给出有官方依据、可回滚且不冒险的恢复建议，不实际修改设备。"
base_commit: 0c803610e3194ab359fa7877750206950064fba0
depends_on: []
allowed_scope:
  - .ai/tasks/OP13-PI-20261206-01/
forbidden_scope:
  - "main、其他任务分支及任何其他仓库；不得合并、强推、覆盖或删除已有成果"
  - "不得修改手机任何分区、系统属性、设置、应用数据或认证状态；不得执行刷机、fastboot 写入、Bootloader 上锁/解锁、OTA 安装/降级、恢复出厂、清除数据或重启进入 bootloader"
  - "不得安装、卸载或启用 Root/Magisk/KernelSU/APatch、隐藏 Root、伪装设备完整性、绕过 Play Integrity、修改 Google Play 服务或使用第三方完整性修复模块"
  - "不得修改电脑上的 Codex/Codex++、代理、ADB、驱动或全局配置；不得安装依赖或要求新的付费服务"
  - "不得读取无关个人文件、账号资料、浏览器 Cookie、令牌、密码、私聊或会话数据库"
  - "不得将设备序列号、ADB transport ID、Play Integrity TestId/nonce、账号标识、IP、完整原始 logcat/bugreport、个人路径或未脱敏截图上传到本公开协作仓"
  - "不得把 Play Protect 设备认证与 Play Integrity API verdict 混为一谈；不得仅凭 Labels: [] 宣称 BASIC/DEVICE/STRONG 三项均失败"
  - "不得在证据不足时将 Codex Remote 的 preauth_cookie_device_check_failed 直接归因于 Play Integrity"
deliverables:
  - .ai/tasks/OP13-PI-20261206-01/PLAN.md
  - .ai/tasks/OP13-PI-20261206-01/REPORT.md
  - .ai/tasks/OP13-PI-20261206-01/RECEIPT.md
  - .ai/tasks/OP13-PI-20261206-01/validation.log
  - .ai/tasks/OP13-PI-20261206-01/PLAN-REVIEW.md
acceptance:
  - "AC-1 Codex 先发布可审阅的 PLAN.md，明确事实、推断、假设、未知、候选根因及区分性实验；执行中可按现场证据修订计划并记录时间与理由"
  - "AC-2 只读确认本机 ADB 环境与目标设备；通过设备属性确认物理 OnePlus PJZ110，明确排除或解释其他 transport；多个设备无法无歧义选择时停止，不对默认设备盲目执行"
  - "AC-3 复核 Bootloader / AVB / dm-verity / build fingerprint / incremental build / security patch / slot 等可读取属性，并核查 Root 残留线索；明确 which su 无输出仅是有限证据，不能证明从未 Root 或当前绝无 Root"
  - "AC-4 读取 Google Play Store、Google Play services、Google Services Framework 的版本与安装状态（不读取账号数据），判断组件异常是否有证据"
  - "AC-5 依据 Google 官方文档准确解释 Play Protect 设备未认证、Play Integrity Labels: []、MEETS_BASIC_INTEGRITY / MEETS_DEVICE_INTEGRITY / MEETS_STRONG_INTEGRITY 之间的关系与证据边界；若 Labels: [] 不能证明具体 verdict，明确更正此前推断"
  - "AC-6 调查 Codex Remote 的 preauth_cookie_device_check_failed 是否与 Play Integrity / Android 设备认证存在可证实因果关系；区分同现、相关性和已证实根因"
  - "AC-7 核对 OnePlus PJZ110 对应的官方固件/恢复渠道及重新锁定 Bootloader 的必要前提、数据清除风险和变砖风险；只提供建议与停止条件，不实际下载、刷写或锁定"
  - "AC-8 形成最小、分阶段、官方优先的恢复决策树，先处理低风险软件/服务问题；任何涉及刷机、分区写入、Bootloader 状态改变或清除数据的步骤必须单独交由用户批准"
  - "AC-9 交付脱敏报告、命令与退出码、必要的最小日志摘录、来源链接、验收矩阵和固定 SHA；未执行/无法验证的项目标 UNKNOWN 或 BLOCKED"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
claimed_by: codex
claimed_at: "2026-12-06T12:19:45+08:00"
artifact_sha: f517a86490b7f098b8b769638011efb42a3945c7
receipt_sha: e995f43676967ef19537f4c32ff0eb1d4d151f34
remote_head_sha: e995f43676967ef19537f4c32ff0eb1d4d151f34
head_sha: f517a86490b7f098b8b769638011efb42a3945c7
updated_at: "2026-12-06T12:34:15.036+08:00"
branch: task/OP13-PI-20261206-01
---

# OP13-PI-20261206-01 — OnePlus 13 / Play Integrity / Codex Remote 只读诊断

## 1. 目标与工作方式

执行端 Codex，同时担任本任务 planner；ChatGPT 负责独立审查、质疑假设和验收。用户已明确授权通过 AI-Hub 交接本任务。请直接从本任务分支领取，不要求用户手动搬运长指令。

本轮为 **C 模式深度调查，READ_ONLY**。只允许读取手机状态、ADB 输出、必要的脱敏日志及公开官方资料；不允许对手机或电脑实施任何修复操作。先写 PLAN.md，再开展调查。你可以根据现场证据自主调整调查顺序与实验，但不得越过只读授权。每次实质性计划变化追加时间、证据和理由，并在任务分支提交更新，供 ChatGPT 回读讨论。

## 2. 已知事实（来自用户截图/转述，尚待 Codex 本机独立复核）

1. 目标手机为 OnePlus PJZ110，Android 16。用户曾经 Root，称已恢复；具体恢复方式未知。
2. Google Play 商店的 Play Protect 认证页面显示“设备未通过认证 / 设备未认证”。截图中的 Play Store 版本为 43.7.20-23。
3. Play Store 开发者选项中的 Play Integrity 检测弹窗显示 `Labels: []`。截图还包含 TestId；该标识不得复制、上传或在报告中回显。
4. 用户提供的 ADB 只读输出（物理手机，设备序列号已在本任务中省略）：
   - `ro.boot.flash.locked=0`
   - `ro.boot.vbmeta.device_state=unlocked`
   - `ro.boot.verifiedbootstate=orange`
   - `ro.boot.veritymode=enforcing`
   - `which su` 无输出，退出码 1
5. 用户报告在 ChatGPT 手机 App 扫描 Codex Remote 电脑端二维码时出现 `preauth_cookie_device_check_failed`。请求 ID、时间戳及任何会话标识不应上传到本公开任务仓。
6. 曾有第二个 ADB transport 显示为本机回环地址，其上述属性为空。不要将它当作物理手机；先确认 transport 类型，不要对它执行诊断或写操作。

## 3. 必须保持的事实边界

- `flash.locked=0`、`vbmeta.device_state=unlocked`、`verifiedbootstate=orange` 是 Bootloader/Verified Boot 当前状态的强证据；但不能单凭这些属性推断具体哪个分区被修改。
- `veritymode=enforcing` 只表示 verity 强制校验状态，不等于整机所有分区均为原厂镜像。
- `which su` 退出码 1 不能证明设备从未 Root，也不能独立证明当前没有 Root 残留。
- Play Protect 设备认证与 Play Integrity API verdict 是不同概念，必须分别解释。
- 不得把 `Labels: []` 自动解释成 BASIC、DEVICE、STRONG 三个等级全部失败。先查清该测试界面/标签的官方定义、返回语义及适用范围；没有可靠定义则标 UNKNOWN。
- `preauth_cookie_device_check_failed` 的命名不能单独证明它由 Play Integrity 引起。必须找出官方文档、可复核实现/日志或高质量案例支持因果关系；否则将其标为未证实。
- 设备型号、固件、地区与 Google 服务组合可能影响认证，但必须以实际 build 信息和官方来源验证，不凭“中国版”三个字下结论。

## 4. 调查步骤（可按证据调整）

### Phase A — 环境与目标确认
1. 检查当前 Codex 会话可用性、工作区状态、已有未提交改动和 ADB 可用性。不得切换/覆盖其他任务工作区；必要时使用独立 worktree。
2. 运行 `adb devices -l`，通过只读设备属性确认哪个 transport 对应 PJZ110 物理手机。命令行可在本地使用设备序列号，但报告和提交中必须完全脱敏。
3. 若手机未连接、授权弹窗未通过或存在多个无法区分的物理设备，停止并报告最小阻塞，不要操作其他设备。

### Phase B — 只读设备检查
在明确选定的物理设备上，按需读取并记录退出码：
- `ro.product.model`、`ro.product.device`、`ro.product.name`
- `ro.build.fingerprint`、`ro.build.version.incremental`、`ro.build.version.release`、`ro.build.version.security_patch`
- `ro.boot.flash.locked`、`ro.boot.vbmeta.device_state`、`ro.boot.verifiedbootstate`、`ro.boot.veritymode`
- `ro.boot.slot_suffix`、`ro.boot.bootloader`、可用的 AVB/vbmeta 属性
- `id`、`command -v su`、`pm list packages` 中与 Magisk / KernelSU / APatch 相关的包名线索，以及其他不需要 Root 的有限检查
- Google Play Store (`com.android.vending`)、Google Play services (`com.google.android.gms`)、Google Services Framework (`com.google.android.gsf`) 的安装状态和版本信息

所有检查只读。不得运行任何可能写入分区、改系统属性、修改设置、清除数据、安装/卸载包、重启、进入 fastboot/bootloader 或改变安全状态的命令。不要生成或上传完整 bugreport。

### Phase C — 公开资料核对
优先使用 Google Android Developers / Google Play Help / OnePlus 官方支持资料：
1. 设备未通过 Play Protect 认证的官方诊断和恢复说明。
2. Play Integrity 的 verdict/label 定义及 Android 13+ 对 Device Integrity 的要求。
3. Play Store 开发者选项中该 `Labels` 弹窗的真实语义；若官方资料不足，明确说明。
4. PJZ110 的官方固件标识、对应版本恢复渠道及 Bootloader 重新锁定前提。
5. Codex Remote 该错误是否有可验证的 Android 设备完整性依赖；不要把论坛个例当作官方因果证明。

### Phase D — 可选日志
只有当 ADB 目标明确且日志仍在时，才可本地读取少量与 Play Store / Play services / Codex 认证相关的过滤日志。仅输出最小错误码和组件名；任何账号、token、cookie、IP、TestId、设备序列号、个人路径必须在落盘前删除。无法可靠脱敏则不导出日志。

### Phase E — 恢复路线设计（不执行）
基于证据提出分阶段方案，至少比较：
- 只修复 Google Play / Google Play services / GSF 的低风险路径；
- 确认官方固件一致性后，是否需要完整恢复原厂镜像；
- 重新锁定 Bootloader 的严格前提、数据清除和变砖风险；
- 若手机暂时无法获得认证，是否可用另一台已认证设备完成 Codex Remote 配对。
所有会改变手机状态的动作只写成候选建议，不执行；需单独任务和用户明确批准。

## 5. 停止条件

- ADB 设备选择存在歧义；
- 任何命令可能写入设备或需要重启/进入 bootloader；
- 发现必须刷写、解锁/上锁、清除数据或安装 Root/完整性模块才能继续；
- 官方固件版本/地区无法确定；
- 日志含无法可靠脱敏的信息；
- 当前 Codex 工作区有其他任务未完成且无法隔离。

遇到停止条件立即保留已获得的只读证据，报告 BLOCKED/UNKNOWN，不尝试绕过。

## 6. 交付要求

PLAN.md 先行；REPORT.md 按 AI Workflow v1.1 七节报告；RECEIPT.md 给出任务 ID、执行端、分支、base/head SHA、同步状态和实际变更；validation.log 仅保存脱敏的只读命令/退出码/必要输出。PLAN-REVIEW.md 留给 ChatGPT 独立审查和讨论。

只允许提交本任务目录内的脱敏文档。提交前检查 diff 与历史，禁止 `git add -A`、强推、合并 main、修改其他任务。远端提交后核实分支 HEAD 与回读文件。不得将本任务中的设备信息复制到公开 issue、PR 或其他仓库。

## 7. 上游当前判断（供讨论，不是预设结论）

当前 Bootloader 解锁状态很可能影响 Android Device Integrity，且可能与 Play Protect 未认证相关；但 Play Protect 未认证的具体原因、Labels 空数组的语义，以及 Codex Remote 预认证错误是否依赖 Play Integrity，仍需要分别验证。最有价值的第一步是确认固件/启动状态和官方定义，而不是立即重锁 Bootloader。
| 2026-12-06 12:19 | CLAIMED | codex |  |
| 2026-12-06 12:20 | RUNNING | codex |  |
| 2026-12-06 12:25 | SUBMITTED | codex |  |

| 2026-12-06 12:34 | ACCEPTED | chatgpt | 独立验收：PARTIAL；AC-7 精确固件适配仍待厂商核验 |
