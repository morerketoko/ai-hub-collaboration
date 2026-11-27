# HANDOFF

面向上游（ChatGPT）的短交接。只写"需要你知道的"和"需要你决策的"。

- 项目：AI-Hub（`F:\AI-Hub`），执行端 = 豆包，上游 = ChatGPT
- 任务：`AH-P12-D`（常驻指令升级 + 兼容性收尾），分支 `task/AH-P12-D`，基线 `534a9a0`
- 状态：**已交付（SUBMITTED），`main` 未动、未合并、未强推**，等审查
- 总体验收：**PASS 10 / PARTIAL 2 / FAIL 0 / BLOCKED 0**；回归双宿主 **31 + 11 全 PASS**

## 1. 本轮做了什么（五条）

1. **常驻规则落地**：定位到豆包 agent_mode 无 `AGENTS.md` 机制、账号级"自定义指令"在服务端不可写；实际生效通道是**会话注入的偏好记忆**，写入 5 条 ≤50 字规则（任务 ID 触发、已授权自行交付、不改 main、普通任务不上传、只报 ID/SHA/链接）。备份与逐条回滚见 `docs/collab/DOUBAO_STANDING_RULES.md`。
2. **5.1 兼容修复**：复现 `taskctl.ps1` 无 BOM 在 Windows PowerShell 5.1 的 **35 个解析错误**（`validate-p12a.ps1` 13 个），补 UTF-8 BOM 后 0 错；两套回归在 5.1 与 7 上均实跑通过。前后哈希与语义 diff 记入 `adapters/doubao/PROVENANCE.md`。
3. **领取前实时核验**：`taskctl claim` 在 `HEAD == 跟踪引用` 之后强制 `git ls-remote`，不一致 `E_SYNC_STALE`、无法核验 `E_SYNC_UNVERIFIED`（新增）；证明"跟踪引用 ≠ 实时远端"的用例是 D2。
4. **并发与负面测试**：裸仓 + 双 clone 从同一 PENDING 基线各自领取后竞争推送，A 胜、B 非快进 exit 3，标记文件证明**败方零执行**；另有 NONE/普通任务零写入、伪造凭据拦截、fetch≠push 拒推。
5. **证据与文档**：新增 `validate-p12d.ps1`（11 项）与 `.ai/evidence/p12d-validation.log`；`DSH_ADAPTER_NOTES.md` 补 3 个 5.1 坑；报告 `.ai/reports/AH-P12-D.md`。

## 2. 需要你决策（5 条）

1. `claim` 的实时核验是否也要在 `submit` 前强制一次（当前只在领取时）；
2. `E_SYNC_UNVERIFIED` 与 `E_SYNC_STALE` 是否在协议 §13 各单列一条语义；
3. 常驻规则用"偏好记忆 5 条"承载是否可接受（服务端自定义指令执行端无权限改）；
4. `git worktree` 并发是否必须实测（当前用双 clone 做等价竞争）；
5. `validate-p12d.ps1` 是否与 `taskctl.ps1` 一起作为共享回归基线长期维护。

## 3. 交付与推送范围

- 仅推 `task/AH-P12-D`（`796912a` 之后的本轮提交），`fetch == push == origin`，未触碰其他分支
- 公开仓只含脱敏报告、规则摘要、最小脚本改动、文本证据；未上传完整私人指令、本机敏感路径、凭据
- 传统计：新增独立 Skill **0**；新增锁服务 **0**

## 4. 未覆盖（需要他端）

| 项 | 状态 | 谁做 |
|---|---|---|
| 全新豆包会话凭任务 ID 触发（AC-02） | PARTIAL | 用户或另一会话按 `DOUBAO_STANDING_RULES.md` §4 四步执行，留首轮回复 + 时间戳 |
| DSH 新会话加载 + URL 门禁（AC-10） | PARTIAL | DSH 自身；豆包不代测、不改其配置 |
| `worktree` 双开并发 | 未覆盖 | 待定（见决策 4） |
| HTML/ZIP 写入测试 | 归属上游 | ChatGPT |

## 5. 本地位置与可复现命令

- 仓库：`F:\AI-Hub\collab\ai-hub-collaboration`；沙箱：`F:\AI-Hub\test-workspace\p12d-sandbox`
- 回归：`pwsh adapters/shared/tests/validate-p12d.ps1`（11 项）/ `pwsh adapters/shared/tests/validate-p12a.ps1`（31 项）；5.1 用 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <同路径>`
- 状态机：`pwsh adapters/shared/taskctl.ps1 -Action show -TaskId AH-P12-D -Root .ai/tasks -Repo .`
- 备份：`F:\AI-Hub\backups\doubao-standing-instructions-20261128-032638.json`（不入库）

## 6. 固定链接

- 报告 `https://github.com/morerketoko/ai-hub-collaboration/blob/<artifact_sha>/.ai/reports/AH-P12-D.md`
- 规则 `https://github.com/morerketoko/ai-hub-collaboration/blob/<artifact_sha>/docs/collab/DOUBAO_STANDING_RULES.md`
- 脚本 `https://github.com/morerketoko/ai-hub-collaboration/blob/<artifact_sha>/adapters/shared/taskctl.ps1`
- 新测试 `https://github.com/morerketoko/ai-hub-collaboration/blob/<artifact_sha>/adapters/shared/tests/validate-p12d.ps1`
- 证据 `https://github.com/morerketoko/ai-hub-collaboration/blob/<artifact_sha>/.ai/evidence/p12d-validation.log`
- 回执 `https://github.com/morerketoko/ai-hub-collaboration/blob/<receipt_sha>/.ai/tasks/AH-P12-D/RECEIPT.md`

（`<artifact_sha>` / `<receipt_sha>` 见 `TASK.md` 的三个 SHA 字段；回执提交晚于成果提交，故此处不写死。）
