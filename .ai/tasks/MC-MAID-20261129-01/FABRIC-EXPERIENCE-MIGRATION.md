# Fabric 使用体验迁移 — MC-MAID-20261129-01 补充执行令

- 执行端：豆包；任务沿用原分支，不另建任务。
- 固定前序 HEAD：`642245ac709f39061424da60b738fdd77693e490`；继承 NEXT-ROUND-03、REVIEW-02 以及原任务的数据保护与同步范围。
- 授权：SCOPED_WRITE；用户明确要求恢复旧 Fabric 实例的体验、复用可兼容模组、对不兼容者寻找同功能替代。
- 目标宿主仍为 Minecraft 1.21.1 / NeoForge 21.1.267 / Java 21；原 1.21.11 Fabric 实例与主存档只读，不做降级。
- 仅同步本任务目录的脱敏文本，严禁上传原始配置、皮肤文件、账号信息、存档、坐标和私人路径。

## 1. 目标与优先级
用户最关心 P0：原有光影、双排快捷栏、皮肤加载与原 UI 主题。其次 P1：快捷键、背包整理、建筑工具、显示/操作便利性与旧包功能。P2：性能和其他玩法增强。
现有 NeoForge 模组、女仆及其附属、Curios/Artifacts、蓝图所需内容均保留；不可用“凑齐47个JAR”替代功能核验。上游复核历史会话日志发现旧 Fabric 包的 ResourceManager 清单，但它并不是今日完整 JAR 清单，包含内嵌模块与资源包；现场以实际文件、元数据和用户功能为准。

## 2. 已找到的历史证据及 P0 候选
| 功能 | 旧实例历史证据 | 目标方案及核验入口 |
|---|---|---|
| 光影 | iris、sodium；历史配置出现 ComplementaryReimagined_r5.9.3.zip 和 BSL_v10.1.8.zip | 先确认目标现有 Iris/Sodium 实际版本及匹配依赖，复用本地原光影 ZIP、对应 .txt 预设；https://www.irisshaders.dev/ ; https://modrinth.com/mod/iris/version/1.8.12%2B1.21.1-neoforge |
| 双快捷栏 | double_hotbar-1.3.4-mc1.21.9-fabric.jar | 非官方移植 Double Hotbar NeoForge 1.2.3（1.21.1）：https://www.curseforge.com/minecraft/mc-mods/double-hotbar-neoforge/files/8519649 ; https://modrinth.com/mod/double-hotbar-neoforge ；备选 Twin Hotbar https://www.curseforge.com/minecraft/mc-mods/twin-hotbar ，只装其一 |
| 本地皮肤/披风 | Quick Skin - Fabric - 1.21.11-4.2.0.jar，modId quickskin | 同项目存在 1.21.1 NeoForge 构建： https://modrinth.com/mod/quick-skin/version/mc1.21.1-v5.0.2-neoforge 。优先选择与旧4.2.0数据格式接近且已发布的稳定构建，核对依赖/变更记录；5.0.2只是已核实的候选，并非强制升级。复制本地皮肤/披风/选中项，先验证迁移格式，不能上传皮肤/凭据。替代 CustomSkinLoader 仅当确有必要，说明本地换肤功能差异 |
| UI 美化 | CozyUI+_v1.10.zip、CozyUI+_ysnCE_v1.3.1.zip，历史 options 资源包从下到上依次本体、ysnCE | https://modrinth.com/resourcepack/cozyui-plus/ ; https://github.com/mc-ysn/ysn_resourcepacks/releases 。旧 ys­nCE 1.3.1 历史支持范围为1.21.11~26.2，不盲用；查1.21.1适配版/旧本体资源格式，保留原主题；检查箱子、物品栏、女仆GUI和双排栏纹理；必要时只用兼容本体，明确差异 |
| 中文 | L10nMods-zhCN.zip | 复用兼容语言条目或生成仅目标Mod适用的语言资源包；不能将旧资源包强制全量覆盖 |

禁止默认采用已知朋友实例白屏历史中的 iterationT 3.2.0 光影；该记录的 shader 编译错误不等于所有光影不可用。先无光影启动，再选用户原实际光影、测试世界渲染与性能。

## 3. P1/P2 功能迁移清单（历史日志提取；未确认当前缺失）
逐项比对源与目标。现有同功能不重复装；有同名原生1.21.1 NeoForge构建优先；无构建时找功能等价替代并记录差异。所有候选必须逐版本验证官方发布页面/API 的 game_versions、loaders、dependencies，不以项目首页多加载器标签作证。优先复用本机已有正确版本；找不到才下载可靠发布源，记录文件名、版本、SHA256；不安装 Fabric API/Mod Menu 等只为 Fabric 服务的前置。

| 类别 | 旧包记录/功能 | 候选策略 |
|---|---|---|
| 库存整理 | Inventory Profiles Next、ItemSwapper、ShulkerBoxTooltip、TrashSlot、CraftingTweaks、CarryOn | IPN 存在1.21.1 NeoForge 2.2.2： https://modrinth.com/mod/inventory-profiles-next/version/neoforge-1.21.1-2.2.2 ，核实 libIPN 等；ItemSwapper 查原生，缺失则试同功能物品轮盘/快捷切换，不将双排栏误称等价；ShulkerBoxTooltip 精确过滤，找不到则比较 Jade/JEI 的箱内预览或其他专用模组；其余有则保留 |
| 建筑与规划 | Axiom、Effortless Building、Freecam、minecraft-ai-build-assistant、mcllm、mcpfabric | Effortless Building 4.0 有1.21.1 NeoForge：https://modrinth.com/mod/effortless-building/version/aw593i4T ；Axiom 若无原生版，比较 WorldEdit、Forgematica（需精确验证加载器版本）等实际功能，不称完全等价；AI/MCP工具仅列兼容方案，不导入凭据、不启动外部服务 |
| 视觉和视角 | Shoulder Surfing、Zoomify、LambDynamicLights、Sodium Extra、WeaponMaster YDM | Shoulder Surfing Reloaded 1.21.1 NeoForge 5.3.1：https://modrinth.com/mod/shoulder-surfing-reloaded/version/ESA9aXtk ；其余优先原生，缩放可比较 Just Zoom，动态光可比较 RyoamicLights 或其他原生方案，额外视频选项及武器背负显示按功能寻找；与 Iris/Sodium 一同实测 |
| 操作与HUD | AppleSkin、BetterF3、Jade、JEI、AMECS、IMBlocker | 已有则保留；AMECS 键位组合/冲突管理可比较 Controlling 等但说明差异；中文输入法原生候选验证后采用 |
| 地图与旅行 | Xaero Minimap、Xaero World Map、Waystones、Comforts | 同项目原生版本优先；地图缓存可能记录旧世界不同地形，勿复制为新世界缓存；仅迁移显示设置与适用键位 |
| 储物与饰品 | Artifacts、Tom's Storage、Iron Chests、SpikySpikes、Traveler's Backpack、Simple Ender Backpack | 蓝图所需三个 Mod 必须核实实际存在且方块/物品注册ID匹配；饰品以既有 Curios/Artifacts 为准；背包优先原生，已有 Sophisticated Backpacks 不盲目叠加；物品数据不静默替换注册ID |
| 建筑装饰/玩法 | Macaw's Bridges、Macaw's Furniture、Rechiseled、Grind Enchantments、Tax Free Levels、Enchantment Level Break | 同项目原生优先；内容/规则类按实际用户原功能保留并在迁移前核对对旧物品和世界的影响，不随意加入改地形或改注册表的替代品 |
| 性能 | Lithium、C2ME、Dynamic FPS、ImmediatelyFast、EntityCulling、MoreCulling、BadOptimizations、ThreadTweak、ScalableLux | 按实际硬件、已有 Sodium/ModernFix/FerriteCore 等查原生版本，避免同类优化叠加冲突；C2ME/线程/光照改造非必要，不为数量强装 |
| 其他 | e4mc、No Chat Reports、Not Enough Crashes、spark | 按原实际需求核验原生；联机功能不自动开放公网或启动隧道；诊断 Mod 非必要不阻塞 |

## 4. 执行方法
1. 读取源 Fabric 实例的真实 gameDir，导出顶层启用JAR、禁用JAR、modId、版本、依赖、客户端/服务端属性、资源包/光影及相关配置清单；对照目标当前31 JAR（上轮报告，现场复核）及历史47 JAR报告。分类为已有/同项目可迁/等价替代/部分替代/暂无替代/仅前置无需迁移。记录缺失的用户功能，不只比文件数量。
2. 在独立测试客户端副本中建立 P0 体验基线（共享库仅可读复用，mods/config/options/resourcepacks/shaderpacks独立；游戏关闭后写配置）。保持第三轮 restore-test 的运行配置冻结，避免并发改动正在测试的注册表或覆盖其副本。
3. P0 先安装/复用两类客户端Mod，再迁移本地资源：按白名单复制 shaderpacks、resourcepacks、Quick Skin 本地资源和确实适用的配置；逐键合并 options.txt（键位、语言、GUI比例、资源包顺序等），不覆盖完整 options/config，不复制账号、服务器列表、缓存、令牌、旧世界地图或旧 Fabric saves。
4. 实际进入独立测试世界验证 P0：光影可选且画面非白屏，双快捷栏显示与交换正常且不覆盖UI，皮肤/披风实际显示且重启保留，CozyUI 在库存/菜单/箱子中正常并与女仆GUI不冲突。GUI不可用则提供最少用户验证步骤，标 UNKNOWN，不伪造。
5. P1按客户端小批次安装，先测试键位/库存/视角，再测试建筑与内容类。缺失源功能优先恢复，替代品不完全等价时明确差异；不可用则留清单，不无限查找。新增会注册方块/物品、改变世界生成或玩法规则的Mod先在副本验证，先不写正式存档；世界重建依赖的最终注册表须与验收客户端匹配。不要在运行中的实例覆盖JAR/config，不重跑整体构建，不删除现有Mod。
6. 完成后将已验证的客户端体验增强在游戏关闭时以备份+小范围文件修改方式迁入目标实例；正式世界本轮仍受 NEXT-ROUND-03 保护，不加载/修改正式世界。内容类注册表变化须在第三轮重建验证基线中重新核验后才可应用，避免引入新缺块。必要的网络下载仅限可信公开Mod发布源，禁止改权限或关键加载器版本。保留可回滚的新旧文件清单。
7. 将旧包实际完整清单与逐项映射结果写入本机 Markdown/CSV，并同步脱敏版 MOD-MIGRATION-MATRIX.md（来源、旧Mod/功能、目标版本/下载链接、依赖、状态、替代差异、实际测试结果）。提交体验迁移报告及证据索引；报告中区分顶层JAR与FML内部Mod数量，注明四套建筑/94容器的验证是否受影响。
8. 如第三轮已运行，先保存检查点，不重复世界重建；体验迁移可在独立副本并行准备。确保现有世界迁移任务继续，不用为了所有P2可选项完成而阻塞P0交付。

## 5. 验收
- UX-1：现场源/目标清单及每项功能迁移状态可追溯。
- UX-2：Iris/Sodium及用户原光影可用（游戏画面实测，不只是加载器存在）。
- UX-3：双排快捷栏能显示与交换，按键与原配置尽量一致。
- UX-4：原皮肤/披风资源能选中且可正常显示。
- UX-5：原UI主题/兼容叠层及中文界面实际渲染，资源包顺序正确。
- UX-6：P1缺失功能有同名/替代/不可用结论，实际安装项经测试，已有核心Mod保留。
- UX-7：原Fabric实例、主存档、备份未修改，第三轮隔离副本未被并发污染；正式目标世界仍不写入。
- UX-8：交付清单、回滚方法、精确版本来源、测试证据和剩余差异齐全。
未实测标UNKNOWN，部分功能可用标PARTIAL。公开仓库只放脱敏资料，按原门禁同步本任务分支，不改main、不强推。停止优化条件：P0体验恢复、P1核心便利性具备、世界迁移不被破坏，其余低优先级差异列出即可。
