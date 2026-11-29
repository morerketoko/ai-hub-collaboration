# 上游独立审查 — MC-MAID-20261129-01（UX 状态只读核查）

- 审查日期：2026-11-30（Asia/Shanghai）
- 审查基线：`a3be6800f334aede91a08c6c273b619716331f2d`
- 被审查 HEAD：`c14935b41dc7b94149bad8c67190a7eaa835a21e`
- 审查对象：`UX-STATE-CHECK-REPORT.md`、`REPORT.md` 更正、`STATE.md`、`RECEIPT.md`、`source-mod-manifest.csv`、`EVIDENCE-INDEX.md` 及 base..head Diff
- 独立复核边界：上游直接读取远端 commit、Diff 与脱敏报告/CSV；未直接访问用户 Windows 本机文件系统、原始日志、options.txt、截图。以下现场结论以豆包执行报告中的本机证据为依据，不冒充上游亲自运行。

## 1. 总体结论

**UX 状态核查：PARTIAL；关键根因已定位，未执行修复。**

本轮足以解释用户的反馈：
- TARGET 是世界重建基线：31 个顶层 JAR，资源包/光影目录为空，`resourcePacks:[]`。体验迁移轮没有把 UX 测试成果迁入 TARGET，这是既定隔离策略，不是意外卸载。
- TEST 有 78 个顶层 JAR、没有禁用目录；CozyUI+ 本体、ysnEX 与 L10nMods 文件存在，但 options.txt 为空资源包列表，且所查所有会话日志均无 `file/` 资源包、`CozyUI` 命中为 0。按报告证据，资源包从未被实际加载，并非“后来关闭”。
- BSL 有 `Using shaderpack: BSL_v10.1.8.zip` 日志及 Iris 配置支持，光影实际生效。
- 上一轮“CozyUI+ 主菜单/背包深色主题已游戏内实测通过”的结论被本轮日志证据推翻，必须撤回。
- Double Hotbar 与 Quick Skin：本轮没有可持久复核的截图/日志，尽管相应 JAR 位于 TEST，功能状态仍为 UNKNOWN。

本轮只读检查没有修复资源包状态。当前没有理由修改 TARGET 或任何正式世界。

## 2. GitHub / 范围检查

- 分支：`task/MC-MAID-20261129-01`
- 本轮 commit：`c14935b41dc7b94149bad8c67190a7eaa835a21e`
- 相对基线 `a3be6800f334aede91a08c6c273b619716331f2d`：ahead 1、behind 0。
- Diff 共 6 个文件，均在允许的任务目录：
  - `EVIDENCE-INDEX.md`
  - `RECEIPT.md`
  - `REPORT.md`
  - `STATE.md`
  - `UX-STATE-CHECK-REPORT.md`
  - `source-mod-manifest.csv`
- 没有发现修改 main、强推、越出任务目录或上传皮肤/存档/原始私人日志的迹象。
- 执行端报告称本机实例文件只读、命令退出码均为 0；上游未获得本机哈希清单或原始日志，故数据保护独立核验仍属 PARTIAL。

## 3. 逐项验收

| 验收项 | 状态 | 审查意见 |
|---|---|---|
| 实例映射与日志归属 | PASS（依据执行端证据） | SRC/TARGET/TEST/REF 的 BAT、args.txt、日志映射有明确对照 |
| TARGET/TEST Mod 目录状态 | PASS（依据执行端证据） | TARGET 31 JAR、TEST 78 JAR，禁用目录计数明确 |
| 源 78 项清单 | PASS（文件结构） | CSV 78 数据行，状态分类合计 78 |
| 资源包文件存在性与格式 | PASS（依据执行端证据） | 三套包齐备，pack.mcmeta 声称兼容 1.21.1 |
| CozyUI 实际加载 | FAIL（已确认未加载） | TEST 的 options 为空，日志无 file/ 包，CozyUI 0 命中 |
| BSL 光影实际生效 | PASS（依据执行端证据） | 日志及 iris.properties 相互支持 |
| Double Hotbar | UNKNOWN | JAR 在位，但无持久功能证据 |
| Quick Skin | UNKNOWN | JAR/皮肤配置据报在位，但无持久功能证据 |
| Complementary 光影 | UNKNOWN | 有文件，尚未切换实测 |
| 正式实例/原存档安全 | PARTIAL | 执行端报告零写入；上游未独立访问本机哈希 |
| 资源包修复 | NOT DONE | 本轮授权 READ_ONLY，未尝试修复，符合范围 |

## 4. 78 项迁移清单解释

上游重新解析 CSV 文本结构，确认 78 条数据记录，迁移状态合计：
- 60 已迁移
- 7 未迁移
- 5 按策略不迁移
- 1 非等价替代
- 1 替代
- 1 已替代
- 3 不适用

因此用户所说“没有完全启动所有模组”需要拆成两个问题：
1. TEST 中 78 个顶层 JAR 是否都在 mods 目录且未被禁用：执行端检查结果为是；这不等于所有 78 个源 Mod 都有等价迁移。
2. 原 Fabric 的功能是否完整保留：不是。CSV 明确有 7 个未迁移、5 个策略排除、1 个非等价替代等缺口。部分迁移件也只完成启动加载级验证，不能写成所有功能已通过。

另外，报告的“78 顶层 JAR / 98 Found mod file / 86 FML 注册数”属于不同计数口径。当前 86 的精确拆分仍 UNKNOWN。后续对外统一使用“顶层 JAR 数”与“Mod ID/注册模块数”，不要互换。

## 5. 对先前报告的更正

接受执行端在 `REPORT.md` 中追加的撤回记录：
- CozyUI+ 游戏内通过结论撤回，改为 UNKNOWN（实际加载项为 FAIL/未加载）。
- Double Hotbar / Quick Skin 改为 UNKNOWN。
- BSL 保留 PASS。

上游承认上一轮审查时过度依赖执行端报告摘要，没有检查资源管理器加载日志，因而接受了不成立的 CozyUI 实测结论。后续所有 UI/资源包验收必须以游戏实际加载日志与可复核截图为准，不能只凭文件存在、配置文件写入或执行端摘要。

## 6. 下一步

建议在 TEST 独立副本中授权一次受限的 SANDBOX_WRITE：
1. 备份 TEST 当前 `options.txt`，仅通过游戏 UI 启用 CozyUI+ 本体（底层）、ysnEX（叠层）、L10nMods（中文）。
2. 应用后检查主菜单、背包、箱子、女仆 GUI、Double Hotbar 叠层；退出游戏后重启 TEST，确认设置持久化。
3. 在同一会话留存 Double Hotbar 行切换、Quick Skin 选择/显示证据；Complementary 做一次切换 A/B，BSL 保留为回退方案。
4. 检查日志是否出现对应 `file/` 资源包，以及 options.txt 是否保存启用列表。
5. 只允许修改 TEST 的 options/config 及 TEST 测试世界；禁止修改 TARGET、SRC、REF、主存档、备份、NEXT-ROUND-03 的 restore-test。
6. 不下载或增删 JAR，不改加载器/依赖版本，不把测试成果迁入正式实例。

此修复/复测任务是下一步建议，需单独任务书与 SANDBOX_WRITE 范围；本轮 READ_ONLY 已结束。

**最终审查：PARTIAL。根因已定位，修复未执行。正式 TARGET 继续保持未迁入体验件的世界重建基线；TEST 资源包需在游戏内启用并复测。**
