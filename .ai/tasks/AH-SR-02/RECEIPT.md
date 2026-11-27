---
task_id: AH-SR-02
status: SUBMITTED
result: PARTIAL
base_sha: e63ff185dcf3d8022c97e4a370170a233431ac31
artifact_sha: b5a725ac78463d68c1ac39284203489bd70f7936
artifact_repo: morerketoko/ai-hub-collaboration
artifact_branch: task/AH-SR-02
branch: task/AH-SR-02
executor: doubao
submitted_at: 2026-11-28T05:05:00+08:00
sync:
  local_commit: b5a725ac78463d68c1ac39284203489bd70f7936
  remote_push: task/AH-SR-02 pushed and read back
  production_sync: disabled
workspace_state: clean
---

# AH-SR-02 回执

## 1. 结论

完成豆包本端 Skills **只读盘点**与对既有 `ai-hub:skills/_registry.json` 的只读投影：118 项（内置 99 / 用户 13 / 插件 6），69 项本会话披露、49 项已安装未披露；与主副本同名 10 项、同内容 9 项、未发现同名不同内容，13 项 registry-only，1 项待授权。

结果 **PARTIAL**：AC-1～AC-7 在「只读 + 未执行」口径下均落实，但「已验证可运行」「依赖齐备」两类事实未取得，统一汇总依赖未创建的 `AH-SR-01`。

## 2. 交付元数据

| 项 | 值 |
| --- | --- |
| 成果提交 | `b5a725ac78463d68c1ac39284203489bd70f7936`（`task/AH-SR-02`，4 文件） |
| 基线 | `e63ff185dcf3d8022c97e4a370170a233431ac31` |
| 领取提交 | `26fcb7d0fdf1d0ca5a2c48a3b1951a30e48ce901` |
| 清单 | `.ai/tasks/AH-SR-02/skills-inventory.json`（118 条，含哈希与证据锚点） |
| 盘点脚本 | `.ai/tasks/AH-SR-02/build_inventory.py`（只读，可重复） |
| 证据 | `.ai/evidence/AH-SR-02-validation.log`（118 行脱敏锚点） |
| 报告 | `.ai/reports/AH-SR-02.md` |

## 3. 验收对照

| AC | 结论 | 说明 |
| --- | --- | --- |
| AC-1 加载机制与四态 | 满足 | 内置/用户/插件三类入口已核实；可运行、缺依赖记 `UNKNOWN`，不猜测 |
| AC-2 复用不建第二真源 | 满足 | 复用 `_registry.json` 与历史文档；`Sync-Skills.ps1` 未执行；清单为只读投影 |
| AC-3 稳定 ID 字段 | 满足 | 22 字段/条，缺失一律 `UNKNOWN`，含 `hash_sha256` 与 `evidence_ref` |
| AC-4 同名/共享/重复映射 | 满足 | 9 同内容、13 registry-only、1 待授权、5 组能力映射；未覆盖未分发 |
| AC-5 脱敏 | 满足 | 路径替换为 `<private-path>`；扫描 0 命中；无正文/凭据/会话 |
| AC-6 按需入口与 drift | 满足 | 手动重跑 + 哈希比对 + 检索示例；未建定时任务 |
| AC-7 分支与边界 | 满足 | 独立分支、固定 SHA、无新增/安装 Skill、`main` 未动 |

## 4. 降级与未覆盖

1. 验证层级仅 L0（读过 `SKILL.md`），未执行任何技能，不宣称「已验证可运行」。
2. 依赖齐备性未探测，统一记 `UNKNOWN`。
3. `AH-SR-01` 不存在于公开 index，统一汇总标 `pending-dependency`，未采用未审核数据。
4. 主副本 108 项未覆盖：只提差异方案，未修改 `_registry.json`。

## 5. 约束确认

- 未安装、未修改、未分发任何 Skill；未新增技能目录。
- 未启用调度、未启用知识同步或其他生产自动化。
- `main` 未变、未合并、未强推。
- 公开内容仅能力元数据，无私人路径、凭据、私有正文与历史会话。

## 6. 待上游

- 独立验收清单与 AC 对照。
- 若需覆盖本端全量，批准 `_registry.json` 的追加深字段方案后再执行。
