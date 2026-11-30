# STATE — MC-MAID-UX-SCHEM-20261130-01

- 项目：女仆+饰品 NeoForge UX / 原理图放置
- 任务 ID：`MC-MAID-UX-SCHEM-20261130-01`
- 最后更新：2026-11-30（Asia/Shanghai）
- 执行端：豆包（Windows 本机）
- 授权：SANDBOX_WRITE（仅 TEST 与临时 TEST 世界）
- SYNC：CHECKPOINT（仅本任务目录脱敏文本）
- 固定基线：`93dfa80527a0d3936e45b7c8fb33e33aa89d6ff2`
- 关联 MCP 交付：`c04e59c17a381d236f39339df9a1fe0140dd9596`

## 当前状态

**R2 一次有界联调已执行完毕（2026-11-30 22:27 起），整体 PARTIAL。**

- 通道：STDIO CLI → mcpfabric 1.0.1（75 工具）→ TEST 实例（桥 127.0.0.1:25599）→ 世界副本 `UX-SCHEM-SANDBOX`。
- 实测通过：进程/实例核对、世界副本隔离（163 文件 30.4 MB，level.dat 哈希一致）、桥接启动日志、权限面（worldWrite/commands/ui 全关）、75 工具发现、进入沙盒世界（creative、未暂停）、女仆实体可见可感知、build_plan 计划生成与朝向告警。
- 阻断：无 `.litematic`/`.schem` 资产、沙盒无建材、`method=set` 与命令通道均被闸门关闭、UI 控制关闭 → SC-1/2/3/4/6/7 保留 UNKNOWN（SC-4 判 BLOCKED）；BP-1/2/3 因沙盒无背包物品转 UNKNOWN。
- 未变：正式实例 TARGET、SRC、原 `UX测试世界`、所有备份与原始蓝图零写入；未改 options / 配置 / JAR。

## 关键事实（R1 核实，R2 复核未变）

- 资源包三包已真实加载（CozyUI+ v1.10 + ysnEX v1.0a + L10nMods-zhCN + TLM legacy），0 缺纹理。
- 紫色箭头 = Double Hotbar 预期 UI；`double_hotbar.swap` 未绑定。
- Mod 实存：Double Hotbar 1.2.1 / Forgematica 0.4.3 / MaFgLib 0.4.3 / WorldEdit 7.3.8 / TB 10.1.41 / TLM 1.5.3 / mcpfabric 1.0.1。
- 背包：Netherite 档（99/6/6）；17 种升级实装、配置全开；B 键三重冲突（TB / simple_ender_backpack / JEI）。
- 原理图资产：vanilla `.nbt` 15 个，`.litematic/.schem/.axiom` 为 0。

## 下一步（等待用户/上游）

1. 用户放一个 3×3 小型 `.litematic` 或 `.schem`，或把木板×7/楼梯×1/门×1 放进沙盒快捷栏 → 执行端补 SC-1/2/3/6/7 世界层验证（不开启 set/命令）。
2. BP-1/2/3 需在正式实例只读读取背包 → 超出本任务禁止项，需上游另行授权。
3. 正式实例部署（两条建造流程）另行决策。
