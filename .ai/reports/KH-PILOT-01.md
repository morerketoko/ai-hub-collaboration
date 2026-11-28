# KH-PILOT-01 执行报告（R1 修订 · 易用优先）

- 任务 `KH-PILOT-01`，issuer `chatgpt`，executor `doubao`，分支 `task/KH-PILOT-01`
- 本轮基准：审查 `REVIEW.md`（R1 + 2026-11-28 易用性优先补充），审查头 `7a5e920`
- 自报结果：**PARTIAL**（执行端不自标 ACCEPTED）

## 1. 本轮做了什么（最短闭环）

把"能不能安全取包"这件事收敛成一个入口、一条命令，其余全部降级为档案：

| 之前 | 现在 |
|---|---|
| 两个可运行脚本，其中入库脚本能写任意 VaultRoot | **唯一交付入口 `tools/kh-read.ps1`**：只读领取，按外部记录核对真实远端字节，不写任何笔记 |
| 校验器接受调用方自报的 commit/哈希 | 校验器降级为**回归夹具**；真实判定只看外部记录 + 真实远端 |
| 入库演示被当作可交付能力 | 移入 `tools/_disabled/`，标注"非交付入口"，本轮不加固也不验收 |
| 测试只比对 ALLOW/REJECT 文本 | 判定 = **决定 + 原因码 + 退出码**三者同时相等，任一 FAIL 驱动退出 1 |

## 2. 一条命令的实际效果

```powershell
pwsh .ai/tasks/KH-PILOT-01/tools/kh-read.ps1 -TaskId KH-PILOT-01
```

真实输出（脱敏）：

```text
record|task=KH-PILOT-01|pkg=SYN-KH-01|class=SYNTHETIC
repo|private=true|pull=true|push=true
payload|pilot/kh-pilot-01/SYNTHETIC-note-a.md|bytes=1248|sha256=c42207aa…0bb163d
envelope|SYN-KH-01|expires=2026-12-05T23:59:59+08:00
ALLOW|OK|read-only fetch verified|dir=<临时目录>
```

要点：只要求 `permissions.pull`（不要求 push）；信封自身的字节数与 SHA256 也对记录核对；固定 commit 不可变，分支头前移只报 `WARN|DRIFT`，分支被删直接 `REJECT|E_REVOKED`。

## 3. 实测证据

### 3.1 门禁回归
`run-kh-tests.ps1`：16 例，`SUMMARY|16|16|0`，驱动退出 0。判定同时比对决定、原因码、退出码。4 个入库用例随入口一并归档到 `_disabled/`，不计入交付。

### 3.2 全新工作副本、仅凭任务 ID
把仓库复制到一个全新目录后执行 `kh-read.ps1`（不带任何参数以外的输入）→ `ALLOW`，输出到系统临时目录，退出 0。这证明"新会话只凭一条指令"在机器层面可复现；**真实新会话仍需用户触发**，故 AC-03 仍为 BLOCKED。

### 3.3 新增负向
- 记录指向不存在分支 → `REJECT|E_REVOKED`（撤回信号）
- 记录 task_id 与请求不符 → `REJECT|E_TASK`

### 3.4 隔离
真实 Vault `.md` 计数 4723 → 4723；两仓 main 未变；Knowledge Garden 零写入；反向导入零调用。

## 4. 验收矩阵（对照 R1 审查判定）

| AC | R1 判定 | 本轮后 | 依据 / 剩余缺口 |
|---|---|---|---|
| AC-01 复用与边界 | PARTIAL | PARTIAL | 入口收敛为 1 个脚本、协议/适配层零修改；本地 Skill 版本盘点仍未做全 |
| AC-02 合成包私有传输与固定回读 | PASS | PASS | 固定 commit `231217c` + 记录绑定 + 字节回读；发布者仍为本地执行端 |
| AC-03 新会话仅凭任务 ID | BLOCKED | BLOCKED | 机器等价验证已做，真实新会话需用户触发（指令见 PILOT-REQUEST 申请 3） |
| AC-04 拒绝口径 | PARTIAL | PARTIAL | 哈希/字节/任务/撤回改为对记录判定；链接与重解析点未测（本轮不启用任意路径写入器） |
| AC-05 合成笔记工作流 | PARTIAL | PARTIAL | 入库入口已禁用并归档；不声称可用，KG 无合法测试接口 |
| AC-06 回执与审批申请 | PARTIAL | PARTIAL | 回执补 v1.2 结构；真实单包审批未获 |

## 5. 唯一实际阻塞

**私有位置授权与上游发布这一件事**：只要批准 `task/<id>` orphan 分支作为合成包位置、并由上游把已固定字节（1183B / `2b539242…1211`）搬到私有仓，第二挑战 + 新会话验证即可闭环。其余都是本地已完成工作，不需要再扩基础设施。

## 6. 未做（如实标注）

上游发布（未执行）、真实新会话（未触发）、真实 Vault 写入（未授权，保持阻塞）、入库端加固（按 R1 推迟，仅在将来启用写入能力时评估）、通用签名框架/复杂审批信封/自动调度/反向导入（推迟）。
