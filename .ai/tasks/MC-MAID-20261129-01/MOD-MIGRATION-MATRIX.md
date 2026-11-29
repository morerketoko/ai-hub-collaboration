# MOD-MIGRATION-MATRIX —— Fabric 1.21.11 → NeoForge 1.21.1 游戏体验迁移矩阵

- 任务 ID / 轮次：MC-MAID-20261129-01 / Fabric 体验迁移轮（基于 HEAD 299ba82 的 FABRIC-EXPERIENCE-MIGRATION.md）
- 日期：2026-11-30（UTC+8）
- 源：Fabric 源实例（1.21.11 / Fabric，78 个启用 Mod，全程只读）
- 目标：NeoForge 目标实例（1.21.1 / NeoForge 21.1.267，女仆+饰品整合包）
- 测试载体：独立 UX 测试实例（1.21.1 / NeoForge，78 个 Mod，独立 mods/config/options/resourcepacks/shaderpacks/saves，共享库仅只读复用）；正式实例与存档未做任何写入
- 方法：逐项清点源实例 → Modrinth/GitHub 官方源核实 1.21.1-NeoForge 构建 → 优先本地复用（参考实例）→ 下载缺失件（记录 SHA-256）→ 独立实例隔离加载与游戏内实测

## 状态图例

| 标记 | 含义 |
|---|---|
| ✅ 实测 | 游戏内实际验证通过（截图/日志证据） |
| ✅ 加载 | 启动加载验证通过（0 FATAL / 0 缺失依赖），功能未逐一进游戏细测 |
| 🔁 替代 | 使用同类功能替代品（非等价，差异已注明） |
| ❌ 无原生 | NeoForge 无原生构建且无满意替代 |
| ⏭️ 不迁移 | 按策略/必要性判断不迁移（注明理由） |

## 1. P0 四项（本机实测通过）

| 项目 | 源（Fabric） | 目标（NeoForge 1.21.1） | 迁移结果与实测 |
|---|---|---|---|
| 光影 | Iris 1.10.8 + Sodium 0.8.15-beta.1 | Iris 1.8.14-beta.1 + Sodium 0.8.13（参考实例本地复用组合） | ✅ 实测：BSL_v10.1.8 加载成功（日志 `Using shaderpack: BSL_v10.1.8.zip`、`Creating pipeline`），游戏内体积云/光照正常、无白屏无编译错误。ComplementaryReimagined_r5.9.3 一并就位可切换。⚠️ Modrinth 稳定版 Iris 1.8.12 与 Sodium 0.8.13 二进制不兼容（NoSuchMethodError: GlShader），实测后弃用（见 §5） |
| 双排快捷栏 | double_hotbar 1.3.4 (fabric) | double_hotbar 1.2.1-mc1.21.1-neoforge（Modrinth 官方） | ✅ 实测：HUD 显示两排快捷栏、行切换箭头正常。注：执行令所引 CurseForge 1.2.3 页面被反爬拦截，Modrinth 该 Mod 仅 1.2.1 支持 1.21.1，功能一致 |
| Quick Skin 皮肤 | Quick Skin Fabric 4.2.0 | Quick Skin NeoForge 5.0.2（Modrinth 官方，依赖 architectury 已有） | ✅ 实测：配置与皮肤库（53 张）迁移后，主菜单出现「更换皮肤」按钮与自定义皮肤预览，游戏内模型为自定义皮肤（非默认）。⚠️ 首次主菜单预览与游戏内皮肤外观不一致（预览轮播所致），返回标题画面后一致；建议用户启动后自行确认当前皮肤选择 |
| CozyUI+ 界面 | CozyUI+_v1.10 + ysnCE_v1.3.1 | CozyUI+_v1.10 + **ysnEX v1.0a**（GitHub 官方，SHA-256 校验一致） | ✅ 实测：主菜单自定义全景与按钮、背包深色主题生效。ysnCE v1.3.1 为 min_format 75（1.21.11+ 专属）不适配 1.21.1，改用官方跨版本 ysnEX v1.0a（明列 1.21.1+NeoForge 测试记录），叠加顺序为 CozyUI+ 在下、ysnEX 在上 |

附加迁移：L10nMods-zhCN.zip（✅ 中文提示生效）、options.txt 个人设置（语言 zh_cn / GUI 缩放 / 渲染距离 16 / 模拟距离 12 / 全部键位，276 个键覆盖合并）、iris.properties（shaderPack=BSL、enableShaders=true）。

## 2. 全量 Mod 迁移矩阵（源 78 个启用 Mod 逐一对照）

### P1 操作与 HUD

| 源 Mod | 迁移结果 | 目标版本 / 替代 | 实测 |
|---|---|---|---|
| InventoryProfilesNext 2.2.6 + libIPN 6.6.3 | ✅ 原生 | IPN 2.2.5 + libIPN 6.6.3（NeoForge） | ✅ 加载；背包界面排序按钮可见 |
| shulkerboxtooltip 5.2.16 | ✅ 原生 | 5.1.9+1.21.1 (NeoForge) | ✅ 加载 |
| ShoulderSurfing 5.3.1 | ✅ 原生 | ShoulderSurfing-NeoForge 1.21.1-5.3.1（同版本） | ✅ 加载 |
| zoomify 2.15.2 | 🔁 替代 | Just Zoom 3.1.0 (NeoForge) | ✅ 加载；差异：无 Zoomify 预设档位/平滑配置 |
| double_hotbar 1.3.4 | ✅ 原生 | 1.2.1 (NeoForge)，见 P0 | ✅ 实测 |
| BetterF3 17.0.0 | ✅ 原生 | 11.0.3（目标已有） | ✅ 加载 |
| amecs-bundle 1.6.3 | 🔁 替代 | Controlling 19.0.7 (NeoForge) | ✅ 加载；差异：AMECS 的组合键修饰（如 Ctrl+X）不支持，仅键位搜索/冲突检测 |
| IMBlocker 6.2.2 | ✅ 原生 | IMBlocker 5.6.2.1 (NeoForge，参考实例复用) | ✅ 加载 |
| Quick Skin 4.2.0 | ✅ 原生 | 5.0.2，见 P0 | ✅ 实测 |

### P1 内容与帮助

| 源 Mod | 迁移结果 | 目标版本 / 替代 | 实测 |
|---|---|---|---|
| jei 27.54.0.116 | ✅ 原生 | jei-1.21.1-neoforge 19.76.1.481 | ✅ 实测：物品列表（74 页）可见 |
| waystones 21.11.9 | ✅ 原生 | 21.1.47 (NeoForge) | ✅ 加载 |
| travelersbackpack 10.11.12 | ✅ 原生 | 10.1.41 (NeoForge) | ✅ 加载 |
| artifacts 14.0.3 | ✅ 原生 | 13.2.5 (NeoForge) | ✅ 加载 |
| weaponmaster_ydm 4.4.4 | ✅ 原生 | 4.2.7 (NeoForge) | ✅ 加载 |
| grind-enchantments 4.1.0 | ✅ 原生 | 4.0.1 (NeoForge) | ✅ 加载 |
| TaxFreeLevels 1.4.24 | ✅ 原生 | 1.4.27 (NeoForge) | ✅ 加载 |
| EnchantmentLevelBreak 1.6 | ✅ 原生 | 1.6 (NeoForge，同版本) | ✅ 加载 |
| simple_ender_backpack 1.1.0 | ✅ 原生 | 1.0.1 (NeoForge) | ✅ 加载 |
| freecam 1.5.1 | ✅ 原生 | 1.3.0 (NeoForge，参考实例复用) | ✅ 加载 |
| mcw-bridges 3.1.2 | ✅ 原生 | 3.1.2 (NeoForge，同版本) | ✅ 加载 |
| mcw-furniture 3.4.2 | ✅ 原生 | 3.4.1 (NeoForge) | ✅ 加载 |
| rechiseled 1.2.6 | ✅ 原生 | 1.2.6 (NeoForge，同版本) | ✅ 加载 |
| effortlessbuilding 4.3 | ✅ 原生 | 4.2 (NeoForge) | ✅ 实测：进入世界出现功能提示条 |

### P1 建筑与规划

| 源 Mod | 迁移结果 | 目标版本 / 替代 | 实测 |
|---|---|---|---|
| Axiom 6.1.5 | 🔁 双替代（非等价） | WorldEdit 7.3.8（命令/选区）+ Forgematica 0.4.3 + MaFgLib 0.4.3（原理图投影） | ✅ 加载。差异：Axiom 的可视化笔刷/实体编辑无对应；Forgematica 读 Litematic 系原理图，与 Axiom 的 .axiom 格式不通用，源「原理图」目录如为 .axiom 需另行转换 |

### P2 便利与性能

| 源 Mod | 迁移结果 | 目标版本 / 替代 | 实测 |
|---|---|---|---|
| sodium-extra 0.9.6-beta.1 | ✅ 原生（降版本） | 0.9.5 (NeoForge) | ✅ 加载；0.9.6-beta.2 要求 Sodium 0.8.14-beta.3，为保持已验证组合降为 0.9.5（mods.toml 精确匹配 0.8.13） |
| lambdynamiclights 4.9.1 | ✅ 原生 | 4.8.11 (NeoForge) | ✅ 加载 |
| lithium 0.21.4 | ✅ 原生 | 0.15.4 (NeoForge，参考实例复用) | ✅ 加载 |
| moreculling 1.6.2 | ✅ 原生 | 1.0.11 (NeoForge) | ✅ 加载 |
| entityculling 1.12.1 | ✅ 原生 | 1.12.2 (NeoForge) | ✅ 加载 |
| dynamic-fps 3.11.6 | ✅ 原生 | 3.11.4 (NeoForge) | ✅ 加载 |
| BadOptimizations 2.4.1 | ✅ 原生 | 2.4.1 (NeoForge，同版本) | ✅ 加载 |
| c2me 0.4.0-alpha | ⏭️ 不迁移 | 无 NeoForge 原生；线程改造类非必要（执行令明示） | — |
| threadtweak 0.1.8 | ⏭️ 不迁移 | 同上 | — |
| ScalableLux 0.3.0-alpha | ⏭️ 不迁移 | 光照改造非必要 | — |
| NoChatReports 2.18.3 | ✅ 原生 | 2.9.1 (NeoForge) | ✅ 加载 |
| notenoughcrashes 4.4.9 | ✅ 原生 | 4.4.9 (NeoForge，同版本) | ✅ 加载 |
| spark 1.10.170 | ✅ 原生 | 1.10.124 (NeoForge) | ✅ 加载 |
| open-parties-and-claims 0.33.0 | ✅ 原生 | 0.33.0 (NeoForge，同版本) | ✅ 加载 |

### P2 其他 / 工具

| 源 Mod | 迁移结果 | 理由/替代 | 实测 |
|---|---|---|---|
| e4mc 6.2.3 | ⏭️ 不迁移 | 联机打洞工具；按安全策略不自动开放公网或启动隧道 | — |
| minecraft-ai-build-assistant 1.0.1 | ❌ 无原生 | 自定义/小众件，无公开 NeoForge 构建；未找到可信来源 | — |
| nice-admin-tools 1.0 | ❌ 无原生 | 同上 | — |
| subsidy 1.0.1 | ❌ 无原生 | 同上 | — |
| mcllm 1.3.0 | ❌ 无原生 | Fabric LLM 接入工具，NeoForge 无构建 | — |
| mcpfabric 0.10.0 | ⏭️ 不迁移 | Fabric 开发辅助，游戏端无需求 | — |
| modmenu 17.0.1 | ⏭️ 不迁移 | Fabric 模组菜单；NeoForge 由各 Mod 自带配置界面 + Controlling 覆盖 | — |

### 前置与库（Fabric 专属件 → NeoForge 等价/无需）

| 源件 | 处理 |
|---|---|
| fabric-api / fabric-language-kotlin | NeoForge 不需要；Kotlin 语言提供者换 kotlinforforge 5.13.0（新增，见 §6） |
| ForgeConfigAPIPort | NeoForge 原生配置体系，无需 |
| architectury 19.0.1 / balm 21.11.9.1 / cloth-config 21.11.153 / geckolib 5.4.6 / PuzzlesLib / supermartijn642×2 / fusion 1.3.16 | ✅ 目标实例已有对应 NeoForge 版（architectury 13.0.12 / balm 21.0.67 / cloth-config 15.0.140 / geckolib 4.9.4 / puzzleslib 21.1.66 / configlib 1.1.8+corelib 1.1.26b / fusion 1.3.16） |
| modonomicon 1.121.0 | ✅ 原生 1.123.1 (NeoForge，参考实例复用；icys-better-horses 依赖) |
| icys-better-horses 2.1.8 | ✅ 原生 2.1.8 (NeoForge，同版本) |

### 目标实例保留（源实例无对应，不属迁移范围）

touhou_little_maid 1.5.3、maidbeacon、maidsoulkitchen、solmaid、curios、patchouli、ironchest 16.0.7、toms_storage 2.4.2、SpikySpikes 21.1.2、trashcans、JadeAddons、Jade 15.10.6、mezz_config、modernfix 等——女仆/饰品核心与既有整合包内容，原样保留。

## 3. 资源包 / 光影 / 个人设置

| 类别 | 源 | 处理 | 实测 |
|---|---|---|---|
| 资源包 | CozyUI+_v1.10.zip | 直接复用 | ✅ 实测 |
| 资源包 | CozyUI+_ysnCE_v1.3.1.zip | ❌ min_format 75 不适配 1.21.1；换官方 ysnEX v1.0a（跨版本，SHA-256 与 GitHub release 标注一致） | ✅ 实测 |
| 资源包 | L10nMods-zhCN.zip | 直接复用（pack_format 15） | ✅ 实测 |
| 光影 | BSL_v10.1.8.zip | 直接复用 | ✅ 实测 |
| 光影 | ComplementaryReimagined_r5.9.3.zip | 直接复用 | ✅ 加载（未切换实测） |
| 设置 | options.txt | 合并：lang=zh_cn、guiScale、renderDistance=16、simulationDistance=12、资源包顺序（vanilla→CozyUI+→ysnEX→L10nMods，去除 itemswapper:default）、全部 key_ 键位（276 键） | ✅ 实测 |
| 设置 | iris.properties | 直接复用（shaderPack=BSL_v10.1.8.zip） | ✅ 实测 |
| 皮肤 | quickskin-*.json / quickskin-skins（53 张）/ skins（53 张）/ nicknames | 全量本地复制（含账号映射，仅本机保留不入仓） | ✅ 实测（功能生效；activeSkinHash 与本地文件名非直接对应，属 Quick Skin 5.x 内部缓存机制，建议用户 GUI 复核） |

## 4. 隔离实测记录（UX 测试实例）

1. 首次启动：65 Mod 批量装配后 FML 报 4 项缺失（kotlinforforge 语言提供者、searchables、konkrete、modonomicon）+ sodium-extra/Sodium 版本约束冲突 → 逐项补齐后全清。
2. 二次启动：Iris 1.8.12 + Sodium 0.8.13 崩溃（NoSuchMethodError: GlShader），换本机参考实例已验证组合（Iris 1.8.14-beta.1 + Sodium 0.8.13）后通过。
3. 最终启动（78 Mod）：0 FATAL、0 缺失依赖、0 新增崩溃；主菜单 86 个模组计数正常。
4. 游戏内实测（新建测试世界「UX测试世界」，创造模式）：光影渲染（BSL 体积云/光照）、双排快捷栏（两排+切换箭头）、Quick Skin（主菜单按钮+自定义皮肤）、CozyUI+（主菜单/背包深色主题）、L10nMods（中文提示）、Xaero 小地图、JEI 物品列表、EffortlessBuilding 提示条全部可见/可用。
5. 实测方式说明：主桌面接管模式（PiP 虚拟桌面启动失败，PIP_REQUIRES_MAIN_SESSION，等待 PiP Helper 连接超时 60000ms），截图证据存本机证据目录，未入仓。

## 5. 关键问题与修复（本轮新增 4 项依赖 + 1 项版本配对）

| # | 问题 | 证据 | 修复 |
|---|---|---|---|
| 1 | libIPN/IPN 需 kotlinforforge ≥5.7 | FATAL: needs language provider kotlinforforge | 参考实例本地复用 kotlinforforge 5.13.0 |
| 2 | Controlling 需 searchables ≥1.0.1 | FATAL: requires searchables | Modrinth 下载 Searchables 1.0.2 |
| 3 | Just Zoom 需 konkrete ≥1.9.0 | FATAL: requires konkrete | Modrinth 下载 konkrete 1.9.9 |
| 4 | icys-better-horses 需 modonomicon ≥1.120.4 | FATAL: requires modonomicon | 参考实例本地复用 1.123.1 |
| 5 | Iris 1.8.12（Modrinth 稳定）× Sodium 0.8.13 二进制不兼容 | NoSuchMethodError: GlShader.<init>(ShaderType, ResourceLocation, String)，渲染 overlay 崩溃 | 换参考实例同机已验证组合 Iris 1.8.14-beta.1 + Sodium 0.8.13；sodium-extra 由 0.9.6-beta.2（需 Sodium 0.8.14-beta.3）降为 0.9.5 |

## 6. 本轮下载件清单（文件名 / SHA-256）

| 文件 | 来源 | SHA-256（前 16 位） |
|---|---|---|
| double_hotbar-1.2.1-mc1.21.1-neoforge.jar | Modrinth | ff37361bea0847e4… |
| Quick Skin - NeoForge - 1.21.1-5.0.2.jar | Modrinth | 382174dff8442795… |
| InventoryProfilesNext-neoforge-1.21.1-2.2.5.jar | Modrinth | 05f1b8660f74f543… |
| libIPN-neoforge-1.21.1-6.6.3.jar | Modrinth | 98f061ba69d31764… |
| shulkerboxtooltip-neoforge-5.1.9+1.21.1.jar | Modrinth | 36c6ab0fd4b6e684… |
| justzoom_neoforge_3.1.0_MC_1.21.1.jar | Modrinth | 636885577b2ec47b… |
| sodium-extra-neoforge-0.9.5+mc1.21.1.jar | Modrinth | 37c33efdee16fc51… |
| Controlling-neoforge-1.21.1-19.0.7.jar | Modrinth | 369bbadd4b389884… |
| trashslot-neoforge-1.21.1-21.1.11.jar | Modrinth | 61fdb5de0fc3d36d… |
| grind-enchantments-4.0.1+neoforge-1.21.1.jar | Modrinth | e69e677570df1e65… |
| TaxFreeLevels-1.4.27-neoforge-1.21.1.jar | Modrinth | 32b4f09bf0f10b0b… |
| EnchantmentLevelBreak-1.21-1.21.1-NeoForge-1.6.jar | Modrinth | 16dd20609728619c… |
| simple_ender_backpack-1.0.1+1.21.1.jar | Modrinth | 7be9f8467f6646e7… |
| ShoulderSurfing-NeoForge-1.21.1-5.3.1.jar | Modrinth | d4abd2b8e36e37e4… |
| lambdynamiclights-4.8.11+1.21.1.jar | Modrinth | 913b0358b1031828… |
| worldedit-mod-7.3.8.jar | Modrinth | 5e7752c97876d874… |
| Searchables-neoforge-1.21.1-1.0.2.jar | Modrinth | ca193f0c69033d8f… |
| konkrete_neoforge_1.9.9_MC_1.21.jar | Modrinth | 791c5538751dd301… |
| mafglib-0.4.3+mc1.21.1.jar | Modrinth | d40789ad40e5643a… |
| forgematica-0.4.3+mc1.21.1.jar | Modrinth | 98b00c73cd349a11… |
| CozyUI+_ysnEX_v1.0a.zip | GitHub release | f2bbcf416735b093…（与官方标注全量一致） |

其余 26 件（sodium、iris、waystones、xaero×2、jei、travelersbackpack、artifacts、freecam、mcw×2、rechiseled、IMBlocker、icys-better-horses、weaponmaster_ydm、NoChatReports、notenoughcrashes、spark、effortlessbuilding、kotlinforforge、modonomicon、lithium、moreculling、entityculling、dynamic-fps、BadOptimizations、open-parties-and-claims）为参考实例本地复用，零下载。

## 7. 迁入正式实例的建议（待世界重建验收后执行）

1. 本轮所有安装/配置仅在 UX 测试实例；正式实例 mods/config/options 未动，不影响 NEXT-ROUND-03 世界重建验证与四套建筑/94 容器验收。
2. 迁入时机：世界重建第 3 轮验收通过后、游戏关闭状态下，备份正式实例 mods/config/options 后小范围迁入。
3. 迁入顺序建议：P0（Iris+Sodium+光影包、double_hotbar、Quick Skin+皮肤配置、CozyUI+ 资源包+ysnEX、options.txt 合并）→ P1 操作/HUD → P1 内容 → P2。
4. 注册表新增件（waystones、mcw×2、rechiseled、artifacts、travelersbackpack、icys-better-horses、weaponmaster_ydm、grind-enchantments 等注册方块/物品/实体的 Mod）迁入正式实例后，需与世界重建验收基线对账，避免引入新缺块（执行令 4.5 条）。
