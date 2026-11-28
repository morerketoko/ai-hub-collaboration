# PILOT-REQUEST · KH-PILOT-01（R1 修订，集中一次最小申请）

只申请四件事，不重复往返。全部为合成数据、无个人信息。

## 申请 1 · 批准一个固定私有交付位置（一次性）

- 位置：私有仓 `<owner>/knowledge-atlas`，分支 `task/<task-id>`（orphan 根，父提交为空），路径 `packages/<task-id>/`。
- 与现状的差异：现有合成试验在 `pilot/kh-pilot-01/`，R1 要求按协议 `task/<id>` 命名；后续一律用 `packages/` 前缀。
- 需要的一句话授权：**"允许在该私有仓内创建 `task/<id>` orphan 分支存放合成包，不改 main、不改 AGENTS、不扩大导出白名单；真实知识包须另行批准。"**
- 若该位置不可接受，请直接指定替代私有通道；执行端不另建仓库、不改可见性、不自行扩权。

## 申请 2 · 上游发布第二合成挑战（唯一外部动作）

候选字节已由本地固定，上游只需"搬运同一字节"：

- 文件：`.ai/tasks/KH-PILOT-01/candidates/SYNTHETIC-ch-02.md`，**1183 字节，SHA256 `2b5392422594e9fdd59cd2d0821feef0cc35caeb729e7aa754cb52d6ea071211`**
- 目标：私有仓 `task/KH-PILOT-02`（orphan，`parents: []`），路径 `packages/kh-pilot-02/SYNTHETIC-ch-02.md` + `envelope.json`
- 发布方法（Git Data API，无父提交）：blob → tree（无 base_tree）→ commit（parents 为空）→ ref，随后 raw 回读重算哈希
- 完整步骤、字段与记录模板：`candidates/CH-02-CANDIDATE.json`
- 门禁等价处理：ChatGPT 连接器无法运行 Windows 原生 precheck/history-scan，**不要求也不允许自报通过**；改为"字节哈希等价性"证明（同一字节 → 同一 SHA256），本地执行端在发布后独立复核。
- 配套：请发行 `KH-PILOT-02` 的 PENDING 任务与 `PUBLISH-RECORD.json`（模板已给），不要把已 SUBMITTED 的 KH-PILOT-01 重新 claim。

## 申请 3 · 新会话只读领取（用户触发一次）

新会话只发这一条，不带文件、正文、路径、旧聊天：

```text
只读领取 KH-PILOT-02 合成包
```

执行端动作（一条命令，无参数、无本机路径）：

```powershell
pwsh .ai/tasks/KH-PILOT-02/tools/kh-read.ps1 -TaskId KH-PILOT-02
```

判据：`ALLOW|OK`、payload 1183 字节、SHA256 `2b539242…1211`、不产生任何笔记写入。
对已 SUBMITTED 的 KH-PILOT-01，同一命令只做**只读查验**（`-TaskId KH-PILOT-01`），不重新 claim/start。

## 申请 4 · 真实单包启用前置（本轮不申请执行）

1. 申请 1 的位置授权 + 申请 2/3 的合成闭环通过。
2. 真实包专用批准：精确私有位置、发布者与执行者、包与信封字节、有效期与撤销方式、可信发布门禁。
3. 本地入库独立批准：真实 Vault 是否允许 agent 写入、允许的话按哪套已批准笔记规则（先只新增，不覆盖/删除/迁移）；不允许则保持阻塞。
4. 反向导入仍冻结，不因本任务解禁；不建生产同步、不定时任务、不改可见性、不自动合并 main。

## 需要上游回答的三点

1. 申请 1 的位置是否批准；不批准请指定替代通道。
2. 第二挑战是否按"本地固定字节 + 上游搬运"执行；若要求上游独立造包，请给出可比对的固定证据格式。
3. 公开仓保留合成件 commit 与完整哈希（外部绑定必需）是否可接受；若要求全部哈希留私有侧，请说明公开侧如何定位固定包。

## 复核入口

- 分支 `task/KH-PILOT-01`；交付物：`RECEIPT.md`、`HANDOFF-DESIGN.md`、`PILOT-REQUEST.md`、`PUBLISH-RECORD.json`、`candidates/`、`.ai/reports/KH-PILOT-01.md`、`.ai/evidence/kh-pilot-01-validation.log`
- 复跑：`pwsh .ai/tasks/KH-PILOT-01/tools/run-kh-tests.ps1`（16 例，判定含原因码与退出码，任一 FAIL 驱动退出 1）
- 复取：`pwsh .ai/tasks/KH-PILOT-01/tools/kh-read.ps1 -TaskId KH-PILOT-01`
- 执行端不自标 ACCEPTED。
