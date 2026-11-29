# STATE（MC-MAID-20261129-01，覆盖式更新）

- 项目 / 任务 ID：AI-Hub 协作 / `MC-MAID-20261129-01`，Fabric 体验迁移轮（基于固定 HEAD `299ba82`）
- 最后更新（ISO 8601，含时区）：2026-11-30T02:15:00+08:00
- 执行端：豆包（Windows 本机）
- 授权等级 / SYNC 模式：`SCOPED_WRITE` / `CHECKPOINT`（仅本任务分支、仅本任务目录脱敏文件）
- 当前目标与阶段：按 `FABRIC-EXPERIENCE-MIGRATION.md` 恢复 Fabric 整合包游戏体验（P0：光影/双排快捷栏/Quick Skin/CozyUI+），完整比对并实装实测，交付 `MOD-MIGRATION-MATRIX.md`
- 最近有效操作：UX 测试实例（78 Mod）三轮启动迭代修复依赖 → 游戏内实测 P0 四项全部通过 → 迁移矩阵交付 → 补 REVIEW-02 要求的 `build_pack.py` 真实脱敏 Diff 证据
- 最新验收状态：**PARTIAL**（PASS：P0 四项实测 + P1/P2 全批加载验证 + 迁移矩阵交付 + REVIEW-02 两项整改；PARTIAL：Axiom 为非等价双替代、itemswapper 等 4 件无原生构建；UNKNOWN：世界重建 AC-5~AC-8 未动，属 NEXT-ROUND-03 范围）
- 当前阻塞：无技术阻塞
- 下一步（只写一项）：世界重建第 3 轮验收通过后，把测试实例已验证的 P0/P1 件在游戏关闭状态下备份+小范围迁入正式实例
- 恢复任务所需材料：本文件 + `REPORT.md` + `MOD-MIGRATION-MATRIX.md` + `EVIDENCE-INDEX.md` + `EVIDENCE-UX/`；本机证据目录（含实测截图/日志，不入仓）
- 已验证基线：
  - 源 Fabric 实例清点：78 启用 Mod + 3 资源包 + 2 光影 + 53 皮肤（只读，2026-11-30）
  - UX 测试实例 78 Mod 最终启动：0 FATAL / 0 缺失依赖 / 0 新增崩溃（2026-11-30 01:58 启动日志）
  - 游戏内实测 P0：BSL 光影渲染正常、双排快捷栏显示、Quick Skin 皮肤与「更换皮肤」入口生效、CozyUI+ 主菜单/背包主题生效
  - Iris 配对基线（实测）：Iris 1.8.14-beta.1 + Sodium 0.8.13 + sodium-extra 0.9.5；Modrinth Iris 1.8.12 × Sodium 0.8.13 二进制不兼容已实证排除
  - base `299ba8267bf279d43174071152721322558069f9`（= 远端 HEAD，ls-remote 核对一致）

## 更正记录

- 2026-11-30：本轮以运行日志实证排除"gameDir 错指朋友实例 / FML 扫描朋友 mods"假设；此前一切基于该假设的推断作废。
- 2026-11-30：第 2 轮验收计数按 REVIEW-02 更正为 PASS 5 / PARTIAL 1 / UNKNOWN 4（原写法自相矛盾）；REVIEW-02 要求的 `build_pack.py` 真实脱敏 Python Diff 已补入 `EVIDENCE-UX/build_pack-fix-diff.txt`（真实代码行，路径占位脱敏）。
