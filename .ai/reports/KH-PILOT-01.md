# KH-PILOT-01 执行报告 · Knowledge Handoff 私有知识包传输隔离验证

- 任务：`KH-PILOT-01`（issuer `chatgpt` / executor `doubao`，CHECKPOINT）
- 分支：`task/KH-PILOT-01`，base `479e613c607b6038dcb40e4774701bbf0c432923`
- 执行端结果：**PARTIAL**（三 SHA 与逐项证据见下，正式验收由上游判定，执行端不自标 ACCEPTED）
- 反向导入：**零调用**，仍冻结

## 1. 结论摘要

私有包"一次发布、按 ID 领取、按固定 commit 逐字节校验"的链路在真实 GitHub 上跑通，并建立了可复跑的门禁判定器（20/20 用例通过）。三个方向仍缺证据：

1. **发布方向**只验证了本地执行端（豆包）→ 私有仓；ChatGPT 连接器 → 私有仓**未验证**。
2. **新会话仅凭任务 ID 领取**无法由执行端自行发起，属外部动作，指令已给。
3. **Knowledge Garden** 无合法合成测试接口，只验证了隔离 Vault 的笔记工作流。

## 2. 环境与复用

真实环境：git 2.47.1.windows.2、gh 已认证（账号脱敏）、PowerShell 7.6.4。复用 `taskctl v1.2`、`checkpoint-sync v1.1`、`precheck`、`history-scan`，未修改任何生产 Skill、适配层或配置；新增仅为任务目录内最小隔离实现 `tools/kh-handoff.ps1`（判定器）与 `tools/run-kh-tests.ps1`（驱动）。

## 3. 执行结果

### 3.1 发布与固定回读

私有仓 `private=true`、`push=true`；试验分支 `task/KH-PILOT-01` 为 **orphan 根提交**（parents=0），固定 commit `231217c8a98199056f0d69f6333e9258549c58ee`，仅含 `pilot/kh-pilot-01/` 三文件。precheck PASS、history-scan clean、push URL 唯一且与授权一致、`ls-remote` 回读等于本地 HEAD。

回读：按固定 commit 取 raw 内容，3/3 次均为 1248 字节、SHA256 `c42207aafbcd4aa50dc53b84592e9e22f4f669960a39587761356cc2c0bb163d`，与信封一致；重复拉取零副作用。

### 3.2 一次真实阻断（已按任务 §2 停止，未放宽）

最初以私有仓 `main` 为祖先推送试验分支，`history-scan` 逐条 BLOCK 命中既有私有文件（493 个），`RESULT: BLOCKED`。处置：删除本地未推送分支（远端无残留），改为无原库历史的 orphan 分支，门禁保持原样、未 force push。

由此确立架构判断：**私有包分支必须无原库历史**，否则首推的全历史扫描必然拦截。

### 3.3 负向拒绝

20 例矩阵全部符合预期（16 verify + 4 ingest），覆盖错仓、公开可见性、缺权限、非法/错误 commit、哈希不符、分支漂移、路径穿越、绝对路径、镜像真实目录、未知分类、过期、任务不匹配、远端不可达、信封缺失、同名异内容、非 SYNTHETIC 入库、幂等重复。拒绝路径零写入、零推送；负向例不触网，与真实远端验证区分。

### 3.4 合成笔记工作流

在隔离 Vault `<sandbox-vault>` 入库 1 篇 SYNTHETIC 笔记，注入 `pkg_commit`/`pkg_sha256`/`classification`/`status=待验证`，正文区分原始观点/AI 分析/待验证；重复执行 `SKIP|E_IDEMPOTENT`，同名异内容 `REJECT|E_CONFLICT`。真实 Vault 前后 `.md` 计数均 4723，既有 3 项改动未触碰。

## 4. 验收矩阵

| 项 | 判定 | 依据 | 缺口 |
|---|---|---|---|
| AC-01 复用协议/Skills，核实身份版本权限边界 | PASS | 证据 01–08 | 无 |
| AC-02 合成包私有传输与固定哈希回读 | PASS | 证据 10–22 | 发布者为本地执行端，上游方向另测 |
| AC-03 新会话仅凭任务 ID 取包 | BLOCKED | 执行端无法自行启动真实新会话 | 一句话指令见 PILOT-REQUEST R2 |
| AC-04 错仓/公开仓/错哈希/漂移/越界/未知分类/未授权全拒绝 | PASS | 20/20 用例 | 无 |
| AC-05 合成笔记工作流，不碰真实 Vault、不调反向导入 | PARTIAL | 证据 40–48 | Knowledge Garden 无合法测试接口 |
| AC-06 远端固定证据、复核入口、真实单包审批申请 | PARTIAL | PUBLISH-RECORD.json、PILOT-REQUEST.md | 真实单包批准未获，上游复核未做 |

## 5. 证据索引

- `.ai/tasks/KH-PILOT-01/PUBLISH-RECORD.json`：外部绑定（repo/branch/commit/path/bytes/sha256/有效期/幂等键）
- `.ai/tasks/KH-PILOT-01/HANDOFF-DESIGN.md`：复用清单、公开/私有边界、数据契约、发布/领取门禁、幂等、失败与撤回
- `.ai/tasks/KH-PILOT-01/PILOT-REQUEST.md`：第二合成挑战、新会话指令、真实单包前置条件与所需口径
- `.ai/evidence/kh-pilot-01-validation.log`：脱敏命令类别、退出码、20 例矩阵
- `tools/kh-handoff.ps1`、`tools/run-kh-tests.ps1`：可复跑判定器与驱动

## 6. 偏离与风险

1. `taskctl claim` 会把 `TASK.md` 全量重写为 CRLF，产生大 diff；属既有工具行为，与历史任务一致，已在领取提交中如实保留。
2. 合成试验分支放在声明为"只读导出副本"的私有仓内，本次判断为不扩大导出范围（独立 orphan 分支、非镜像路径、无真实知识、不改 main 与白名单），该解释待上游确认。
3. 公开面记录了合成件的 commit 与哈希（外部绑定所需），不含任何真实内容哈希。
4. 真实 Vault 存在 3 项非本任务产生的改动，按要求未清理、未提交。

## 7. 待上游决策

1. 是否接受该私有仓的 orphan 合成分支作为试点位置；不接受则指定独立私有通道。
2. 是否要求把合成件哈希也移入私有侧（当前在公开任务目录）。
3. 真实单包审批材料清单是否即 PILOT-REQUEST R3 的 1–5 项。
