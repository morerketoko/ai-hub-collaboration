---
task_id: KA-P20-01
status: SUBMITTED
result: PARTIAL
base_sha: c32194a5072c77bd056046ed540360c4094c5b13
artifact_sha: 572f8059e3c5fe3468dbaf274f397c811a06c846
artifact_repo: morerketoko/knowledge-atlas
artifact_branch: task/KA-P20-01
branch: task/KA-P20-01
executor: doubao
submitted_at: 2026-11-28T05:05:00+08:00
sync:
  local_commit: 572f8059e3c5fe3468dbaf274f397c811a06c846
  private_artifact_commit: 9133126ab9a176016f128d5162501d1226b1f12f
  remote_push: task/KA-P20-01 pushed and read back (private repo)
workspace_state: clean
revision: R1
review_ref: .ai/tasks/KA-P20-01/REVIEW.md
---

# KA-P20-01 回执（R1）

## 1. 结论

按 `REVIEW.md`（CHANGES_REQUESTED，5 项 P0 + 1 项 P1）完成修订，仅改动私有仓与原公开任务分支：

- 授权改为**仓外信任锚 + HMAC 签名**，批准绑定 change_id / 目标 / 操作 / 内容哈希 / append 基线 / 有效期；
- 批准**一次性原子预留**，恢复后重放被拒；
- create **no-clobber**，append **降级为人工独占窗口**（不再宣称无人值守自动追加或原子 replace = CAS）；
- 每变更**独立事务**、账本优先、恢复去重、账本损坏 fail-closed、dry-run 不执行写恢复；
- 去掉固定 `--offline`，改为在线 fetch + 私有可见性 + 分支闭环，精确暂存白名单。

自测 **84 项 PASS 84 / FAIL 0（exit 0）**：原 60 项回归全部保留 + 24 项 R1 负面/故障注入。

结果 **PARTIAL**：实现与测试均通过，但两项按审查要求明确标注未完全覆盖/已降级（见 §4），不宣称超过实测。

## 2. 交付元数据

| 项 | 值 |
| --- | --- |
| 私有 R1 实现与文档 | `f04d53b814274113f2bd6dd63b6901a3e58fbeae` |
| 私有 R1 测试标注 | `9133126ab9a176016f128d5162501d1226b1f12f` |
| 私有 `main` 基线 | `c32194a5072c77bd056046ed540360c4094c5b13`（未变动） |
| 公开成果提交 | `572f8059e3c5fe3468dbaf274f397c811a06c846` |
| 自测 | 84 项，PASS 84 / FAIL 0，exit 0 |
| 证据 | `.ai/evidence/ka-p20-01-validation.log`（已脱敏，追加 R1 段） |
| 报告 | `.ai/reports/KA-P20-01.md` §9（R1 映射与固定 SHA） |

## 3. 约束确认

- 真实 Vault：未写入（测试全在合成 Vault + 本地裸仓 + 沙箱克隆）。
- 调度：未注册、未启用任何 Windows 计划任务；`config/ka-sync-task.ps1` 仍只打印命令。
- 分支：私有/公开两侧均只在 `task/KA-P20-01` 修订；两仓 `main` 未合并、未强推。
- 公开仓：仅脱敏报告、证据与回执；无私人笔记、真实路径、凭据。
- 未启用生产同步；未宣称 AH-P12-D 通过。

## 4. 明确降级/未覆盖（对应 PARTIAL）

1. **append 不自动追加**：Obsidian 外部写入无法安全条件更新，改为「默认转待审 + 人工独占窗口 `--allow-append-write` + 写前哈希复查」。窗口内仍有极小检查-写入间隙，未加文件系统级锁。
2. **生产信任锚未落地**：`~/.ka/trust-anchor.json` 需 owner 手工生成，`KA_TRUST_POLICY_SHA` 固定值也需 owner 设定；本机尚未创建生产锚，生产路径未启用。
3. 未做多进程真实并发压测；以原子预留、no-clobber、写前复查覆盖同类风险。

## 5. 待上游

- 独立复跑（Windows）与 R1 复审；如需将 append 恢复为自动路径，需先给出可验证的安全条件更新方案。
- 生产启用（真实写入 / 注册任务 / 合并 main）需 owner 单独批准。
