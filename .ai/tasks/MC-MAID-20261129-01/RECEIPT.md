# RECEIPT — MC-MAID-20261129-01（第 2 轮）

- 任务：`MC-MAID-20261129-01` | 分支：`task/MC-MAID-20261129-01` | 依据：统一执行令固定 `1c14e1f`
- 执行端：豆包（Windows 本机） | 时间：2026-11-30 00:35–01:10（UTC+8）
- 模式 / 授权 / 同步：C / `SCOPED_WRITE` / `CHECKPOINT`（仅本任务分支、仅本任务目录脱敏文件）

## 执行结果（一句话）

启动依赖故障根因=两个依赖 JAR 真实缺失于目标 mods（FML 扫描路径与 gameDir 本身正确）；已用本机完好副本恢复（零下载），重启验证四错误消失、两 Mod ID 被 FML 实际识别，启动验收通过；`build_pack.py` 递归删除逻辑已移除并测试通过；世界重建按执行令未开始。

## 验收矩阵（详见 REPORT.md §3）

| AC-1 | AC-2 | AC-3 | AC-4 | AC-5 | AC-6 | AC-7 | AC-8 | AC-9 | AC-10 |
|---|---|---|---|---|---|---|---|---|---|
| PASS | PASS | PASS | PARTIAL | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN | PASS | PASS |

总体：**PARTIAL**（启动恢复 PASS；世界重建待隔离验证阶段）

## 脱敏证据索引（详见 EVIDENCE-INDEX.md）

- 故障日志/崩溃报告/修复验证日志原文：仅存本地证据目录，不入仓
- 脚本 Diff、备份哈希、JAR 哈希：已摘录入 REPORT §2
- 本机真实路径以 `MC_*` 代称替代，仅在本机解析

## 待上游决策

1. 根级 `.ai/STATE.md` / `.ai/REPORT.md` 是否提升更新（本轮授权仅限本任务目录）
2. "47 JAR"历史口径是否需补齐可选 Mod
3. touhoulittlemaid 双副本取舍（已选朋友实例副本）
4. 下一轮隔离验证方案确认

## 回滚

删除 `MC_INSTANCE/mods/` 中恢复的 2 个 JAR；`build_pack.py` 由 `.bak-20261130` 还原。详见 REPORT §6。
