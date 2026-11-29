# 上游独立审查 — MC-MAID-20261129-01（Fabric 体验迁移轮）

- 审查日期：2026-11-30（Asia/Shanghai）
- 审查对象：Fabric 体验迁移轮 REPORT、STATE、MOD-MIGRATION-MATRIX、build_pack 修复 Diff、EVIDENCE-INDEX 与 GitHub Diff
- 执行依据：`FABRIC-EXPERIENCE-MIGRATION.md`，固定前序 HEAD `299ba8267bf279d43174071152721322558069f9`
- 被审查 HEAD：`428b2dc920e37d508e4b42fb08dc1e1f24d075dd`
- 审查方式：直接读取 GitHub 远端文件、commit 和 compare；另交叉检查用户上传的 DSH 会话导出中历史 Fabric ResourceManager 记录。未访问用户本机 UX 测试实例或本地截图目录。

## 1. 总体结论

**总体状态：PARTIAL。体验迁移轮的 P0 功能在隔离 UX 测试实例上按执行端报告已全部通过；尚未迁入正式目标实例，也没有证据表明世界重建阶段已经推进。**

这轮有实际价值：豆包建立了独立 UX 测试实例，声称最终 78 个顶层 Mod JAR 可启动，并在游戏内测试 BSL 光影、Double Hotbar、Quick Skin 和 CozyUI+。正式目标实例的 mods/config/options、存档及备份本轮未写入，这是正确的隔离策略。

但不能将本轮理解为“正式整合包已具备全部旧 Fabric 功能”。P0 测试发生在独立 TEST 实例；P1/P2 多数仅做加载验证；Complementary 光影未切换实测；Quick Skin 的 53 张皮肤逐张映射未核对；CozyUI 的箱子及女仆专用 GUI 兼容性未验证。世界重建 AC-5 至 AC-8 仍 UNKNOWN。

## 2. GitHub 与范围审查

- 任务分支：`task/MC-MAID-20261129-01`
- 被审查 HEAD：`428b2dc920e37d508e4b42fb08dc1e1f24d075dd`
- 对照体验迁移执行令基线 `299ba8267bf279d43174071152721322558069f9`：ahead 1、behind 0。
- 本次 commit 修改/新增 5 个文件，其中 4 个位于任务目录：
  - `.ai/tasks/MC-MAID-20261129-01/MOD-MIGRATION-MATRIX.md`
  - `.ai/tasks/MC-MAID-20261129-01/REPORT.md`
  - `.ai/tasks/MC-MAID-20261129-01/STATE.md`
  - `.ai/tasks/MC-MAID-20261129-01/EVIDENCE-UX/build_pack-fix-diff.txt`
- 另新增 `.ai/reports/MC-MAID-20261129-01-round2-REPORT.md`，**超出原执行令仅允许写入 `.ai/tasks/MC-MAID-20261129-01/` 的路径范围**。文件内容为脱敏报告，当前未发现敏感数据泄露；这是低风险范围偏离，但后续不得继续向任务目录以外写入。本审查不擅自删除该文件。
- 未发现本 commit 修改 main、强推或更改仓库可见性。

## 3. 体验迁移验收矩阵

| ID | 项目 | 执行端报告 | 上游审查 |
|---|---|---|---|
| UX-1 | 源/目标 Mod 清单与映射 | 78 个源 Mod，逐项矩阵 | **PARTIAL**：矩阵未展示完整 78 项源清单，且存在遗漏/分类矛盾，见 §4 |
| UX-2 | Iris/Sodium 与原光影 | BSL 游戏内实测；Complementary 已复制但未切换 | **PARTIAL**：BSL 报告通过；Complementary UNKNOWN；Iris 使用 beta 组合 |
| UX-3 | Double Hotbar | 游戏内两排 HUD 与切换箭头实测 | **PASS（执行端报告）/ 上游证据 PARTIAL**：截图留本地，GitHub 无可回读截图 |
| UX-4 | Quick Skin | 主菜单入口、自定义皮肤游戏内显示；53 张皮肤复制 | **PARTIAL**：当前皮肤功能报告通过，但 53 张皮肤逐项映射和披风映射未核对 |
| UX-5 | CozyUI+ / 中文 | 主菜单、背包深色主题、中文提示实测 | **PARTIAL**：箱子 GUI、女仆 GUI、双排栏遮挡未逐项验证 |
| UX-6 | P1/P2 功能迁移 | 78 Mod 全批启动加载；少量功能抽查 | **PARTIAL**：加载不等于功能通过；Axiom 非等价替代，部分 Mod 无原生版 |
| UX-7 | 数据保护 | TEST 独立，TARGET/源 Fabric/存档/备份零写入 | **PARTIAL（执行端报告）**：远端有声明，无本机哈希原始证据可供上游独立复核 |
| UX-8 | 版本、来源、回滚和证据 | 矩阵、版本链接、SHA 前缀、回滚方案 | **PARTIAL**：有用信息齐全，但 UX 测试的 E-11 起证据索引缺失，截图/日志只留本机 |

### P0 结论

- BSL + Iris/Sodium：执行端报告游戏内正常渲染；当前组合为 Iris `1.8.14-beta.1` + Sodium `0.8.13` + Sodium Extra `0.9.5`。这是实测组合，但 Iris 为 beta，不应无说明地标成稳定版本。
- Double Hotbar：执行端报告两排快捷栏及切换功能通过。
- Quick Skin：执行端报告自定义皮肤可显示，53 张本地皮肤资产已复制；activeSkinHash 与文件名映射未知，不能称 53 张全部逐一验收。
- CozyUI+：执行端报告主菜单和背包主题通过。原 ysnCE v1.3.1 因 min_format 75 不适配 1.21.1，改用 ysnEX v1.0a；该替代方案不是原叠层原样迁移。

**P0 在 TEST 实例的功能性结果可暂时接受为执行端实测通过；正式 TARGET 仍未安装，不得宣称正式整合包已完成体验迁移。**

## 4. 迁移矩阵的完整性问题（需要修订）

执行端报告称源 Fabric 实例有 78 个启用 Mod，并称矩阵逐项对照。但当前矩阵的 P1/P2 源 Mod 表格只有约 45 条显式源 Mod 记录（P0 中有重复项），没有附完整 78 项 manifest，也没有将其余项明确归入“内嵌依赖/前置/不迁移/已由目标提供”。

另与此前上传的 DSH 会话导出中 2026-11-29 源 Fabric ResourceManager 记录交叉比对，至少有以下需要解释的项目：

- `appleskin`、`carryon`、`comforts`、`craftingtweaks`、`immediatelyfast`、`itemswapper`、`jade`、`trender` 等在历史 ResourceManager 清单中出现，但当前迁移矩阵没有清楚的逐项来源/目标/状态映射。
- `ironchest`、`spikyspikes`、`toms_storage`、`icys-better-horses` 在历史 ResourceManager 清单中出现，却被放在“目标实例保留（源实例无对应）”分类；这与历史清单不一致。可能是源快照时间或分类口径不同，必须以本轮实际源目录 manifest 解释，不能直接断定当前文件状态。
- `ItemSwapper` 在执行令中被列为需调查项目，但最终矩阵没有独立行；资源包列表还提及移除 `itemswapper:default`，因此应明确其当前源状态、目标状态及功能差异。
- 需要分清顶层 JAR 数、Mod ID 数、Jar-in-Jar 内嵌 Mod 数及 Fabric API 子模块数。报告中“78 Mod”与游戏日志“86 个模组”可能是不同统计口径，不可混用。

**修订要求**：补充脱敏 `source-mod-manifest.csv` 或等价 Markdown 表，至少包含源文件名（可脱敏路径）、modId、版本、是否启用、类别（功能 Mod/库/内嵌模块）、目标状态、目标版本/替代品、测试级别。所有 78 个源条目都必须有且仅有一条可追溯记录；若 78 是 JAR 数量而非 Mod ID 数量，标题与报告须更正并说明口径。对上述历史清单差异逐项给出解释。

## 5. 对世界重建的依赖与决策

本轮 TEST 实例新增了多个会注册方块、物品或实体的内容 Mod（例如 Macaw's、Rechiseled、Artifacts、Traveler's Backpack、WeaponMaster、Simple Ender Backpack 等），而正式 TARGET 仍保持旧的 31 JAR 基线。

这符合“先隔离测试，不污染世界重建基线”的保护要求；但 94 个容器来自旧 Fabric 世界，可能包含这些新增 Mod 提供的物品。**世界重建的 restore-test 不能只按旧 31 JAR 基线测试后就直接宣布物品完整。**

下一轮必须先从本地 94 条容器数据中提取物品 namespace / item ID 清单，与：
1. 原 1.21.11 源 Mod manifest；
2. 当前 TARGET 31 JAR；
3. 本轮 UX TEST 78 JAR；
做交叉匹配。仅将 94 个容器实际需要的物品提供 Mod 纳入 restore-test 的最终注册表基线，并记录版本/ID 兼容性。不要为了 UX 矩阵中每个 P2 Mod 而一次性全部改动世界重建基线。

正式 TARGET 与原始 Fabric 存档继续保持只读；在世界重建验收完成前不迁入体验 Mod。

## 6. build_pack.py 修复证据

本次公开 `EVIDENCE-UX/build_pack-fix-diff.txt` 已补上真实 Python 代码 Diff，确认：
- 移除了对整个 `DST` 执行 `shutil.rmtree`；
- 改为 `os.makedirs(DST, exist_ok=True)`；
- 路径替换同时尝试正斜杠和反斜杠两种形式。

这是对原两处已知缺陷的有效修复证据。**AC-3 对这两处已知缺陷的修复可接受；但“整个脚本绝无其他破坏性写操作”仍未由上游独立确认**，因为只公开了局部 Diff，临时测试原始输出也只在本机。后续可补充全脚本危险操作静态扫描摘要和两次临时测试的脱敏输出，不需要再次运行真实实例构建。

## 7. 本轮决策

1. **接受 P0 的隔离测试成果作为有效进展**，不要求回滚 UX TEST；BSL、Double Hotbar、Quick Skin、CozyUI+ 均值得保留。
2. 不将测试实例直接复制到正式 TARGET；先完成世界重建，或至少先将 94 个容器所需 item namespace 纳入最终测试注册表。
3. 不把 P1/P2 的“成功加载”描述为“功能实测通过”。矩阵必须保留加载级/游戏内实测/替代/未知的区别。
4. 修订完整源 Mod manifest 与错分类项；补充 E-11 起 UX 测试证据索引（截图与原始日志仍可只留本机，GitHub 只放脱敏文件名、哈希、测试步骤和结果摘录）。
5. 继续执行 `NEXT-ROUND-03.md` 世界隔离验证；不要为了完成所有 P2 迁移而拖延四套建筑与 94 个容器验收。
6. 后续提交仅允许写入 `.ai/tasks/MC-MAID-20261129-01/`，不再新增根级 `.ai/reports/` 文件。

---

**上游审查结论：体验迁移轮 PARTIAL；P0 隔离测试成果认可，正式目标迁入待定；完整 Mod 清单需修订；世界重建仍未验收。**
