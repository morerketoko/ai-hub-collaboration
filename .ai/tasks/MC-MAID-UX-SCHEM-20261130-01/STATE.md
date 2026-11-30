# STATE — MC-MAID-UX-SCHEM-20261130-01

- 项目：女仆+饰品 NeoForge UX / 原理图放置
- 任务 ID：`MC-MAID-UX-SCHEM-20261130-01`
- 最后更新：2026-11-30（Asia/Shanghai）
- 执行端：豆包（Windows 本机）
- 授权：SANDBOX_WRITE（仅 TEST 与临时 TEST 世界）
- SYNC：CHECKPOINT（仅本任务目录脱敏文本）
- 固定基线：`93dfa80527a0d3936e45b7c8fb33e33aa89d6ff2`
- 当前状态：已发布任务书，等待执行；尚无本轮现场检查或修改。
- 已知输入：
  - UX 资源包复验报告：TEST 只启用 CozyUI+ 本体；ysnEX 与 L10nMods 未选中。
  - 用户截图显示双排快捷栏与紫色箭头；旧迁移矩阵称切换箭头为 Double Hotbar 的预期 UI，尚需对照确认。
  - 迁移矩阵列出 TEST 含 Double Hotbar 1.2.1、WorldEdit 7.3.8、Forgematica 0.4.3、MaFgLib 0.4.3；本轮须核实实际文件与功能。
  - 外部研究见 `UPSTREAM-RESEARCH.md`。
- 当前阻塞：TEST 是否仍运行未知；游戏运行时禁止改写 JAR/options/config 或复制世界。
- 下一步：DSH 领取 `TASK.md`，先完成只读现场核查；确认游戏关闭后再执行 TEST 内资源包与原理图验证。
- 重要隔离：禁止写入 TARGET、SRC、REF、正式 `自动化基地`、主存档、备份及 restore-test。

- 用户追加：建造需要创造模式整图放置 + 生存模式逐块辅助两种；需要与 Touhou Little Maid 共存，但不默认开发女仆自动建造 AI。
- 用户上传 Traveler's Backpack GUI 截图：左侧目视 6 个空工具槽，右侧 6 个升级槽（5 图标、1 空）；实际等级/升级 ID 待 tooltip/物品数据核实。迁移矩阵记录版本 10.1.41 NeoForge。
- 新增 Phase E 背包只读审计与 SC-6…SC-8、BP-1…BP-5 验收项；禁止修改背包物品/NBT/存档。
