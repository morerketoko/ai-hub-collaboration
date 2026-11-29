# STATE（MC-MAID-20261129-01，覆盖式更新）

- 项目 / 任务 ID：AI-Hub 协作 / `MC-MAID-20261129-01`，UX 状态核查轮（READ_ONLY，基线 `34cf2b8`）
- 最后更新（ISO 8601，含时区）：2026-11-30T02:28:00+08:00
- 执行端：豆包（Windows 本机）
- 授权等级 / SYNC 模式：`READ_ONLY` / `CHECKPOINT`（仅本任务目录脱敏文件；REVIEW-03 要求不再写 `.ai/reports/`）
- 当前目标与阶段：执行 `UX-STATE-CHECK.md`，查清用户看到的实例、模组启用状态与 UI 是否被意外关闭；同时补 REVIEW-03 §4 的 78 项源清单
- 最近有效操作：4 实例映射与 BAT/args.txt 核对、mods 与禁用目录计数、78 件 JAR 元数据解析生成 `source-mod-manifest.csv`、三套资源包 mcmeta 兼容性、全部会话日志检索资源包与光影加载
- 最新验收状态：**PARTIAL**（实例映射 PASS、模组启用 PASS、资源包存在 PASS、光影 PASS、世界安全 PASS；资源包实际加载为"未加载"（FA​IL 事实）；Double Hotbar/Quick Skin UNKNOWN）
- 当前阻塞：无（本轮只读，未做修复）
- 下一步（只写一项）：在 TEST 内用游戏 UI 启用 CozyUI+（下）、ysnEX（上）、L10nMods，并在同一会话复验 UI、双排栏、皮肤与 Complementary A/B，截图落本机证据目录
- 恢复任务所需材料：`UX-STATE-CHECK-REPORT.md` + `source-mod-manifest.csv` + `EVIDENCE-INDEX.md`（E-11~E-16）+ 本文件
- 已验证基线：
  - TARGET 31 顶层 JAR、资源包/光影目录为空、`resourcePacks:[]`（世界重建基线，未迁入 UX 件）
  - TEST 78 顶层 JAR、0 禁用、三套资源包齐备且 mcmeta 兼容 1.21.1、但**从未启用**（全部会话无 `file/` 包）
  - TEST 光影 `Using shaderpack: BSL_v10.1.8.zip`（01:40:09、01:58:15）；`iris.properties` enableShaders=true
  - 测试世界 `UX测试世界` 仅存在于 TEST，01:55:41 保存
  - base `a3be680`（= 远端 HEAD）

## 更正记录

- 2026-11-30：本轮以运行日志实证排除"gameDir 错指朋友实例 / FML 扫描朋友 mods"假设；此前一切基于该假设的推断作废。
- 2026-11-30：第 2 轮验收计数按 REVIEW-02 更正为 PASS 5 / PARTIAL 1 / UNKNOWN 4（原写法自相矛盾）；REVIEW-02 要求的 `build_pack.py` 真实脱敏 Python Diff 已补入 `EVIDENCE-UX/build_pack-fix-diff.txt`（真实代码行，路径占位脱敏）。
- 2026-11-30：**撤回**体验迁移轮"CozyUI+ 游戏内实测通过"结论——日志证明该资源包从未加载（`resourcePacks:[]`、无 `file/` 包、CozyUI 0 命中）；P0-UI 改判 UNKNOWN。Double Hotbar/Quick Skin 因无持久证据同降 UNKNOWN。REVIEW-03 §4 的 78 项源清单已补为 `source-mod-manifest.csv`。
