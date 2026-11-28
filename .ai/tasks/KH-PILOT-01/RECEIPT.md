---
task_id: KH-PILOT-01
status: SUBMITTED
result: PARTIAL
base_sha: 479e613c607b6038dcb40e4774701bbf0c432923
artifact_sha: cce9b53c022f79bc469b39aa072d3ee19fa915e3
artifact_branch: task/KH-PILOT-01
branch: task/KH-PILOT-01
executor: doubao
submitted_at: "2026-11-28T19:35:00+08:00"
sync:
  local_commit: cce9b53c022f79bc469b39aa072d3ee19fa915e3
  private_artifact_commit: 231217c8a98199056f0d69f6333e9258549c58ee
  remote_push: "public task/KH-PILOT-01 (e0db499..cce9b53) 与 private task/KH-PILOT-01 (231217c) 均已推送并 ls-remote / raw 回读"
workspace_state: clean
---

# KH-PILOT-01 执行回执

## 1. 结论

私有知识包传输链路在真实 GitHub 上跑通：固定 repo/branch/commit/相对路径/字节/SHA256 的发布、领取与逐字节回读均有实测证据，负向拒绝 20/20 通过，合成分支不含原库历史，真实 Vault 与 Knowledge Garden 零写入，反向导入零调用。

自报 **PARTIAL**，三个缺口如实保留：

1. **发布方向**只验证了本地执行端 → 私有仓；ChatGPT 连接器 → 私有仓未验证，需上游发布第二合成挑战（`PILOT-REQUEST.md` R1）。
2. **AC-03 新会话仅凭任务 ID 领取**无法由执行端自行发起，已给出一句话指令与阻塞说明（R2）。
3. **Knowledge Garden** 无合法合成测试接口，只验证隔离 Vault 的笔记工作流。

执行端不自标 ACCEPTED，正式验收由上游独立复核。

## 2. 验收矩阵

| AC | 结果 | 依据 | 缺口 |
|---|---|---|---|
| AC-01 复用协议/Skills，核实身份、版本、权限与批准边界 | PASS | git 2.47.1、gh 已认证、私有仓 private=true/push=true、公开仓 push=true、协议 v1.2、依赖 A/B 均 ACCEPTED、生产 Skill 零修改 | 无 |
| AC-02 合成包私有传输与固定回读 | PASS | orphan 分支 `231217c`，precheck PASS、history-scan clean、push URL 唯一、ls-remote 一致、raw 回读 3/3 = 1248B / `c42207aa…` | 发布者为本地执行端 |
| AC-03 新会话仅凭任务 ID 取包 | BLOCKED | 执行端无法启动真实新会话 | 指令见 R2 |
| AC-04 错仓/公开仓/错哈希/漂移/越界/未知分类/未授权全拒绝 | PASS | 20/20（16 verify + 4 ingest），拒绝路径零写入零推送 | 无 |
| AC-05 合成笔记工作流，不碰真实 Vault、不调反向导入 | PARTIAL | 隔离 Vault 入库 1 篇、幂等 SKIP、冲突 REJECT、回读一致；真实库 4723 篇前后不变 | KG 无合法测试接口 |
| AC-06 远端固定证据、复核入口、真实单包审批申请 | PARTIAL | `PUBLISH-RECORD.json`、`PILOT-REQUEST.md`、脱敏证据已入库 | 真实单包批准未获 |

## 3. 关键结论（可复用）

- **私有包分支必须无原库历史**。以私有仓 main 为祖先的首推会被 `history-scan` 全历史命中并 BLOCK（本次实测命中既有私有文件 493 个）；处置为删除本地未推送分支、改 orphan 根，未放宽门禁、未 force push。
- **信封不得自引用 commit**。固定 commit 与包哈希由协作仓 `PUBLISH-RECORD.json` 外部绑定，领取方不采信包自报权限。
- **幂等必须比包哈希**。入库会注入 `pkg_commit`/`pkg_sha256`，比对目标文件自身哈希必然误判冲突（首轮实测踩坑，已改）。

## 4. 证据

| 类型 | 内容 |
|---|---|
| 真实远端 | 私有 `231217c`（orphan，parents=0）三次 raw 回读一致；公开 `cce9b53` ls-remote 核对 |
| 门禁 | precheck 0、history-scan `checked 1 commit(s) -> clean`、push URL `get-url --push --all` 唯一 |
| 测试 | `tools/run-kh-tests.ps1` exit 0，20/20 PASS |
| 脱敏日志 | `.ai/evidence/kh-pilot-01-validation.log`（账号、邮箱、本地真实路径已占位化） |
| 隔离性 | 真实 Vault 前后 `.md` 计数 4723 → 4723；既有 3 项未提交改动未触碰；KG 调度/成绩/卡片零写入 |

## 5. 偏离与风险

1. `taskctl claim` 将 `TASK.md` 重写为 CRLF，产生较大 diff；属既有工具行为，与历史任务一致，未手工回改。
2. 合成试验分支落在声明为"只读导出副本"的私有仓内；判断为不扩大导出范围（orphan、非镜像路径、无真实知识、不改 main 与白名单），口径待上游确认。
3. 公开任务目录记录了合成件的 commit 与哈希（外部绑定的必要条件），不含任何真实内容哈希。

## 6. 撤回方法

```powershell
git -C <private-repo-clone> push origin --delete task/KH-PILOT-01   # 删除私有试验分支
```

公开侧不回滚、不删证据，保留"曾发布什么、哈希是多少"的审计记录；不 force push、不合并 main。
