# UPSTREAM RESEARCH — UI / HUD 与原理图放置模组

日期：2026-11-30（Asia/Shanghai）
目标环境：Minecraft 1.21.1 / NeoForge 21.1.267
用途：为 TEST 实例下一轮诊断提供外部版本证据；外部资料不代替本机实测。

## 1. Axiom 与可替代方案

### Axiom 本体
- 官方 Modrinth 1.21.1 构建存在，但平台标记为 Fabric，不提供 NeoForge 构建。
- 官方页面：https://modrinth.com/mod/axiom
- 1.21.1 版本页面：https://modrinth.com/mod/axiom/version/wgJEj8EH
- 因当前目标必须保留 NeoForge 21.1.267，不应把 Fabric Axiom JAR 直接放进该实例。

### Forgematica（优先测试：原理图预览 / Easy Place / 创造模式粘贴）
- 项目说明：Litematica 的非官方 NeoForge/Forge 移植，客户端模组。
- MC 1.21.1 NeoForge 发布：`0.4.3+mc1.21.1`，Modrinth version ID `PFUOWUDF`。
- 必需依赖：`MaFgLib 0.4.3+mc1.21.1`。
- Modrinth 版本：https://modrinth.com/mod/forgematica/version/PFUOWUDF
- MaFgLib 版本：https://modrinth.com/mod/mafglib/version/0.4.3%2Bmc1.21.1
- 官方源码仓库：https://github.com/CagayakeGirls/litematica-neoforge
- 项目说明包含客户端原理图投影及创造模式粘贴等能力；与 Axiom 不等价。
- Forgematica 使用 Litematica 生态原理图格式（例如 .litematic）；Axiom 的 .axiom 格式不可直接视为兼容。

### Forgematica 的已知风险（必须在 TEST 验证）
- Issue #163（2026-11-07）报告 `0.4.3+mc1.21.1` 在多个整合包启动阶段崩溃；报告者称回退到前一版本可启动，另有一位用户反馈相同。问题仍 open，尚不能证明所有整合包都会受影响：https://github.com/ThinkingStudios/Litematica-Forge/issues/163
- Issue #152 报告 1.21.1 NeoForge 的 Easy Place 对方向敏感方块放置方向不正确；仍 open。一个用户反馈将 `easyPlaceProtocolVersion=V3` 与 ServuxForged 0.4.2 搭配后改善，但该配置是不同服务器环境，不应直接照搬为本机结论：https://github.com/ThinkingStudios/Litematica-Forge/issues/152
- Issue #151 报告楼梯只能放置为一个朝向：https://github.com/ThinkingStudios/Litematica-Forge/issues/151
- Issue #149 报告 0.4.2 在加载 schematic 时出现 `IllegalAccessError`；后续社区 patch 针对 0.4.2 / NeoForge 21.1.235。不要未经验证地降级到 0.4.2：https://github.com/ThinkingStudios/Litematica-Forge/issues/149
- Issue #11 曾公告 1.21+ Forgematica 存在安全问题并要求升级至修复版；不要为绕过启动问题而盲目安装旧版：https://github.com/CagayakeGirls/litematica-neoforge/issues/11

### WorldEdit（优先测试：创造模式直接粘贴 .schem）
- 官方 WorldEdit 7.3.8 有 MC 1.21–1.21.1 NeoForge/Fabric 构建。
- CurseForge 文件页：https://www.curseforge.com/minecraft/mc-mods/worldedit/files/5808296
- 可在单人集成服务端使用；支持 schematic 载入、选区、复制粘贴和撤销。
- 常见流程：`//schem load <name>` → `//paste -a` → 不满意时 `//undo`。
- 它不是 Axiom 式客户端实时编辑器：没有同等的完整蓝图幽灵投影/笔刷编辑体验；但适合在创造模式直接粘贴完整结构。

## 2. Double Hotbar 与截图

- 现有迁移矩阵记录 TEST 安装 `double_hotbar 1.2.1-mc1.21.1-neoforge`，两排快捷栏与切换箭头曾在独立测试世界出现并被报告为正常。
- CurseForge 当前 1.21.1 NeoForge 发布页列出 `1.2.3`（2026-07-27）；该页描述其提供第二排快捷栏、R 快速交换、按住交换、双击单格交换和动态 HUD 位移：https://www.curseforge.com/minecraft/mc-mods/double-hotbar-neoforge
- 1.2.2 文件页曾注明打开物品栏时存在视觉 glitch；1.2.3 更新说明包括与 Create / Drive by Wire 等兼容性改进。没有证据证明截图中的紫色箭头是 bug。
- 当前用户截图可见两排快捷栏、状态栏、紫色下箭头；没有明显紫黑 missing-texture checkerboard。结合迁移矩阵，箭头很可能是 Double Hotbar 的切换/槽位提示，不得直接删除或判为损坏。需在游戏中比较启用/关闭 Double Hotbar、资源包层叠前后再定性。

## 3. 当前 UX 资源包已知状态

依据 `UX-RESOURCEPACK-RETEST-REPORT.md`（DSH 本机报告）：
- TEST 的 `options.txt` 目前只选择 `file/CozyUI+_v1.10.zip`。
- `ysnEX` 与 `L10nMods-zhCN` 文件存在，但尚未加入已选资源包。
- 因此当前只能证明 CozyUI 本体加载，不能声称完整主题/模组 UI 适配已完成。

## 4. 初步选择

- Axiom 不支持 NeoForge。
- 对本项目最合适的现有组合是：Forgematica 用于原理图投影/Easy Place/创造模式粘贴尝试；WorldEdit 作为 .schem 直接粘贴与撤销的稳定备选。
- 迁移矩阵已记录 TEST 包含 WorldEdit 7.3.8 + Forgematica 0.4.3 + MaFgLib 0.4.3，下一轮应先核验实际 JAR 与运行功能，避免重复安装。
- 不应在没有实测的情况下增加另一套结构导入器，也不应把 Axiom .axiom 文件直接交给 Forgematica。


## 5. Traveler's Backpack 10.1.41（用户截图与功能核验）

- 迁移矩阵记录 TEST 使用 `10.1.41 (NeoForge)`；Modrinth 官方版本页确认 1.21.1、NeoForge、客户端与服务端支持，10.1.41 的本次 release notes 是铁傀儡背包生成概率修复：https://modrinth.com/mod/travelersbackpack/version/1.21.1-10.1.41
- 1.21.1 升级系统包含多个可插入背包 GUI 的功能升级，例如 Tanks、Crafting、Magnet、Pickup、Feeding、Jukebox、Void；其他功能升级还包括 Furnace、Smoker、Blast Furnace、Refill。具体哪些在 10.1.41 当前 build 可用，以该版本 Mod 文档/注册表/游戏内 tooltip 为准。
- 最高等级背包可具有 6 个工具槽与 6 个升级槽；功能升级需要放入升级槽才会启用。工具槽需要放入工具后才有实际可切换内容。
- 用户截图可见左侧 6 个绿色工具槽（目视为空），右侧 6 个升级槽（5 个有图标、1 个空）。这与“最高等级但部分槽未利用”的假设相符；**没有 tooltip 或物品 ID 前，不得识别图标或断言功能已启用**。
- 官方 Modrinth 项目页功能介绍：https://modrinth.com/mod/travelersbackpack
- 功能与升级指南（第三方参考，非版本真相）：https://www.minecraft-guides.com/mod/travelers-backpack/
- 1.21.1 早期升级改动记录：https://modrinth.com/mod/travelersbackpack/version/1.21.1-10.1.4

初步判断：截图更像是升级槽与工具槽尚未充分利用，而不是背包 Mod 本身缺少功能。必须通过 tooltip、物品 ID、配置和按键实测确认；不建议在审计前升级或改动背包物品。
