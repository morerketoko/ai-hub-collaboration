# STATE — MC-MAID-UX-SCHEM-20261130-01

- 项目：女仆+饰品 NeoForge UX / 原理图放置
- 任务 ID：`MC-MAID-UX-SCHEM-20261130-01`
- 最后更新：2026-11-30（Asia/Shanghai）
- 执行端：豆包（Windows 本机）
- 授权：SANDBOX_WRITE（仅 TEST 与临时 TEST 世界）
- SYNC：CHECKPOINT（仅本任务目录脱敏文本）
- 固定基线：`93dfa80527a0d3936e45b7c8fb33e33aa89d6ff2`
- 当前状态：**Phase A + Phase E 只读审计完成**（2026-11-30），`UX-SCHEM-REPORT.md` 与 `EVIDENCE-INDEX.md` 已交付；整体 PARTIAL——游戏内实测（UX-3/4、SC-1…SC-8、BP-1/2/3 物品级确认）待第二阶段 MCP STDIO 接入后取证并回写。
- 本轮核实结果（推翻旧输入）：
  - **资源包三包已全部实际加载**：options.txt 选中 CozyUI+ v1.10 + ysnEX v1.0a + L10nMods-zhCN + TLM legacy；14:41:57 重载日志三 `file/` 齐全；0 缺纹理。旧"仅 CozyUI 选中"结论已过时。
  - 紫色箭头定性：Double Hotbar 预期 UI（非缺失纹理）；**新发现 `key_key.double_hotbar.swap` 未绑定**。
  - Mod 实存并加载：Double Hotbar 1.2.1 / Forgematica 0.4.3 / MaFgLib 0.4.3 / WorldEdit 7.3.8 / TB 10.1.41 / TLM 1.5.3（哈希见证据索引）。
  - 背包：Netherite 档（99/6/6）与用户 6+6 截图吻合；17 种升级实装且配置全开；**B 键三重冲突**（TB + simple_ender_backpack + JEI recipeBack）。
  - 原理图：用户资产为 vanilla `.nbt`×11 + mcfunction 蓝图数据包，无 `.litematic/.schem/.axiom`。
- 当前阻塞：游戏内验证需要启动 TEST 并操作 GUI/命令——按用户指令由第二阶段（MCP STDIO）承担，尽量不用 Computer Use。
- 下一步：领取 `MC-MAID-MCP-20261130-01`，接入 MCP Fabric 后回补本任务的 UNKNOWN/PARTIAL 项（含楼梯/门方向实测、背包 NBT/tooltip 确证），再更新本报告。
- 重要隔离：禁止写入 TARGET、SRC、REF、正式 `自动化基地`、主存档、备份及 restore-test；本轮零写入、零回滚。

- 用户追加：建造需要创造模式整图放置 + 生存模式逐块辅助两种；需要与 Touhou Little Maid 共存，但不默认开发女仆自动建造 AI。
- 用户上传 Traveler's Backpack GUI 截图：左侧目视 6 个空工具槽，右侧 6 个升级槽（5 图标、1 空）；实际等级/升级 ID 待 tooltip/物品数据核实。迁移矩阵记录版本 10.1.41 NeoForge。
- 新增 Phase E 背包只读审计与 SC-6…SC-8、BP-1…BP-5 验收项；禁止修改背包物品/NBT/存档。
