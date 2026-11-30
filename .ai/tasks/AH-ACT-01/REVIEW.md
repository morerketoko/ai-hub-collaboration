---
task_id: AH-ACT-01
review_round: R1
reviewer: chatgpt
reviewed_artifact_sha: a2aedfd6ac8bfdb3746a40e8706c0ce33e52648a
reviewed_head_at_start: 6e375142083273f6935243c44feecd66db966cac
verdict: CHANGES_REQUESTED
result: PARTIAL
reviewed_at: "2026-11-30T16:49:00+08:00"
---

# AH-ACT-01 · 上游独立审查 R1

## 1. 结论

**CHANGES_REQUESTED / PARTIAL。** 活动仓、Issue 收件箱、无 Task ID 合成上报闭环已建立；但活动上报脚本有可复现的隐私保护缺陷，修复前不建议将其作为各 Agent 的默认上报器全面启用。

本审查固定针对成果提交 `a2aedfd6ac8bfdb3746a40e8706c0ce33e52648a`，不把后续记录性提交当作新的成果版本。

## 2. 独立核验范围

上游已直接读取：
- 协作仓 `task/AH-ACT-01` 固定成果、回执、报告、验证日志及完整 `base..head` 文件统计；
- 私有仓 `morerketoko/ai-hub-activity` 当前仓库元数据、规则、上报脚本、Issue 表单、探针记录；
- 私有合成探针 `ai-hub-activity#1` 的实际 Issue 正文与 CLOSED 状态；
- 相关任务分支与协作仓 main 的远端 SHA。

没有访问执行端本机文件系统，未亲自运行 PowerShell / gh；本机 AGENTS 追加情况和命令结果仍属于执行端证据。

## 3. 验收矩阵

| AC | 上游判断 | 依据 |
|---|---|---|
| AC-1 私有仓初始化 | PASS | 独立读取仓库元数据：private=true、default_branch=activity-home、Issues 开启；仓库权限仅当前连接账号可见。 |
| AC-2 无 Task ID 上报 | PASS | 独立读取 Issue #1：Activity ID 可用、固定字段存在、已 CLOSED；与执行端提供的合成探针记录相符。 |
| AC-3 正式任务门禁不变 | PASS | 私有 ACTIVITY-RULES 与公开 ACTIVITY-PROTOCOL 明确 Activity 不授予执行/验收权限；正式任务仍走原 taskctl。 |
| AC-4 各端接入 | PARTIAL | 执行端报告称 Codex/DSH AGENTS 追加、豆包偏好新增；网页端未独立读取本机文件。Codex 与 DSH 运行态均未验证。 |
| AC-5 真实端到端探针 | PARTIAL | 豆包合成探针独立回读通过；Codex CLI 未能启动、未产生会话；DSH 未实跑。 |
| AC-6 范围、固定版本及回滚 | PASS（仓库范围） | base..head 共 6 个提交、6 个文件，均在允许路径；main 与 AH-P14-01 / AH-P13-E / AH-SR-02 分支 SHA 未变；artifact_sha 是 receipt_sha 提交祖先，回执提交包含 RECEIPT.md。 |

## 4. 必须修复的隐私与安全问题

### R1-1 · 目标仓库未锁定（高优先级）

私有脚本 `scripts/new-activity.ps1` 暴露可覆盖的 `-Repo` 参数，并将其直接用于 `gh issue list/create/view`。当前代码没有拒绝非指定仓库，也没有在每次发送前验证目标仓 `private=true`。

这与“唯一私有收件箱、不另投其他仓库”的规则不一致。任何调用者误传公共仓名，都可能把活动内容发往错误位置。

**要求：**
1. 发送目标固定为 `morerketoko/ai-hub-activity`；删除可变目标参数，或对任何非精确匹配值 fail-closed。
2. 每次实际创建前读取仓库元数据并断言 `private=true`；查询失败或字段缺失均停止。
3. 离线测试不得通过覆盖生产 Repo 参数实现；使用 mock / 可控测试适配器，不能留下向其他仓发送的路径。
4. 为“目标名错误 / 仓库不存在 / 仓库变为 public”补负向测试，证明不会创建 Issue。

### R1-2 · 普通 Windows 绝对路径可绕过过滤（高优先级）

静态检查发现 PowerShell 单引号正则 `[A-Za-z]:\\\\` 含有过多反斜杠。按 .NET 正则语义，它匹配盘符冒号后连续两个反斜杠，而不是普通 Windows 路径中的单个反斜杠。

上游用等价正则验证：
- `C:\Users\name\file.txt` → **未命中**；
- `C:\\Users`（双反斜杠样本）→ 命中。

因此执行端报告的“路径+令牌样本被拒绝”不足以证明普通 Windows 路径安全。

**要求：**
1. 修正普通盘符路径检测；保持 UNC 检测。
2. 加入无真实个人路径的合成测试：`C:\Users\demo\file.txt`、`D:\work\project`、UNC `\\server\share\file`、POSIX home、邮箱、常见令牌格式。
3. 对每个负向样本验证：非零拒绝码、无 Issue 创建、终端不回显原始敏感片段。
4. 测试报告记录各样本结果，不只记录一个混合样本。

### R1-3 · 脱敏拒绝时把原始内容写入临时草稿（建议一并修复）

当前 redaction block 将原始 `$hay`（包含触发拒绝的字段）写入系统临时目录。它没有上传，但会在本机留下未经脱敏的内容副本。

**要求：** 被隐私规则拒绝时，草稿只保留 event_key、时间、命中类别和“请在本地重新编辑”的提示，不保存原始命中字段；网络失败时，只有通过脱敏检查的正文才可留作本地草稿。

## 5. 非阻塞改进

- 脚本头部说明 exit code 4，但当前实现的目标仓访问错误走 exit 2；请统一文档与实际退出码。
- 默认 event_key 由 reporter/type/summary 确定性生成。不同时间发生、但摘要相同的独立事件可能被合并；可在实际调用端为不同事件提供显式 event_key。
- Issue 表单是人工入口，主要依赖填报者遵守隐私声明；优先使用带发送前校验的脚本。不要把表单 checkbox 当成技术脱敏保证。

## 6. 运行态验证缺口

- Codex CLI 的 `model_catalog_json` 缺少 `supports_reasoning_summaries`，属于本轮记录的启动阻塞；不要为了通过本任务而擅自改 Codex 配置或绕过启动校验。需另行诊断/授权后，再用真实 Codex 新会话测试活动上报。
- DSH 规则文件追加不等于运行态加载；待 DSH 当前任务结束后再进行一次最小只读识别和合成活动测试。
- 豆包新会话识别仍需独立会话复测。

## 7. R1 修订验收标准

- R1-AC1：任何非 `morerketoko/ai-hub-activity` 目标均在联网创建前拒绝。
- R1-AC2：发送前确认目标仓存在且 private=true；否则 fail-closed。
- R1-AC3：普通单反斜杠 Windows 路径、UNC、POSIX home、邮箱及测试令牌均被正确拦截。
- R1-AC4：拒绝草稿不保存原始命中内容；通过脱敏的离线草稿仍可重试。
- R1-AC5：合成负向测试证明无错误目标 Issue 创建，固定目标上的正常探针仍可创建、回读、去重。
- R1-AC6：更新私有规则/脚本与探针记录；公开分支只提交脱敏审查与证据；不改 main、不改仓可见性、不扩大权限。

修订只需改私有活动仓的规则/脚本/测试及本任务允许的公开报告文件；不得改 Codex 配置、DSH 运行态或其他任务分支。

## 8. 下一步

豆包领取本任务 R1 修订，完成 R1-AC1..6 后重新提交回执。Codex/DSH 运行态缺口单独保留为 PARTIAL，不阻止先修复活动上报器的隐私门禁。


## 9. 审查勘误与追加复核（2026-11-30）

### 9.1 撤回先前的 Windows 路径正则缺陷判断

先前 R1-2 声称脚本中的 `[A-Za-z]:\\` 只能匹配双反斜杠、无法拦截普通 Windows 路径。该判断不正确，现予撤回。

我从私有仓当前脚本提取原始正则，并用 JavaScript 与 Python 的 .NET 兼容正则语义复测：
- `C:\\Users\\demo\\file.txt`：命中；
- `D:\\work\\project`：命中；
- 双反斜杠样本：同样命中（因为表达式未锚定，会命中其中的单反斜杠前缀）。

因此，不应把 R1-2 作为代码缺陷要求执行端修改。保留普通盘符路径、UNC、POSIX 路径的独立回归测试建议，但这不是当前 CHANGES_REQUESTED 的理由。

### 9.2 修正仓库成员权限表述

上游连接器独立回读确认仓库 `visibility=private`，且当前连接身份具有管理权限；但该仓库元数据并未枚举全部协作者。因此“仅 owner 可见/没有其他协作者”尚未独立验证。此前 R1-1 中“仓库权限仅当前连接账号可见”的表述超出了实际证据，收窄为：**private 已确认，成员排他性 UNKNOWN**。没有修改仓库可见性或成员权限。

### 9.3 仍然成立的两个阻塞问题

- **目标仓未锁定：** `scripts/new-activity.ps1` 接受任意 `-Repo` 值，并直接将其用于 issue list/create/view；发送前没有校验目标仓精确名称及 `private=true`。这仍是高优先级隐私风险，必须修复。
- **拒绝草稿保存原文：** 脱敏命中分支将完整 `$hay` 写入系统 Temp，可能把被拒绝的路径、令牌、邮箱或凭据保留在本机明文文件中。这仍是高优先级隐私风险，必须修复。

### 9.4 负向测试证据口径

验证日志 E11 使用不存在/不可访问的仓库参数模拟失败，证明目标仓不可访问时的错误处理，不等同于真实断网测试。建议将报告措辞改为“目标仓不可访问负向测试”；真实网络中断测试可保持 UNKNOWN，不需要为了本轮增加复杂测试。

### 9.5 当前审查结论不变

上述勘误撤回了一个错误的正则缺陷判断，但 R1-1 与 R1-3 两项隐私问题仍足以阻止将当前脚本作为多 Agent 默认上报器全面启用。任务状态保持 `CHANGES_REQUESTED`，质量结果保持 `PARTIAL`。