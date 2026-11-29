# EVIDENCE-INDEX — MC-MAID-20261129-01（第 2 轮，脱敏索引）

> 原始日志、真实路径、详细坐标只存本机证据目录，不入公开仓。下表为脱敏索引；代称 `MC_*` 仅在本机解析。

| 编号 | 证据 | 形态 | 位置 | 关键摘录（脱敏） |
|---|---|---|---|---|
| E-01 | 故障现场 FML 日志（2026-11-29 22:45 启动） | 原文本地留存 | 本地证据目录 `latest-故障现场-20261129-2245.log` | `--gameDir, MC_INSTANCE`；`Found mod file … [locator: {mods folder locator at MC_INSTANCE/mods}]`；`touhou_little_maid … [MISSING]`×3、`cloth_config … [MISSING]`×1 |
| E-02 | 故障崩溃报告 `crash-2026-11-29_22.45.44-fml.txt` | 原文本地留存 | 本地证据目录 | 4 个 Mod loading issue，与截图一致 |
| E-03 | BAT 与 args.txt 字节级核验 | 哈希与结构入 REPORT | 本机 `MC_LAUNCH_BAT` / `MC_INSTANCE/args.txt` | BAT SHA-256 `BC01E13B…48B8D5`；args.txt SHA-256 `B2A1795D…E3DF3D`；`--gameDir` 正确 |
| E-04 | 备份完整性 | SHA-256 入本地报告 | 本机两处备份 | 初始备份 22 条目可读；主存档备份 347 条目可读；原主存档 0 写入 |
| E-05 | 依赖 JAR 恢复记录 | 哈希入 REPORT §2 | `MC_INSTANCE/mods/` | touhoulittlemaid `101CEF1F…84D2A7A`；cloth-config `65E722E0…B4F3C0D4`；源/目标一致 |
| E-06 | 修复验证 FML 日志（2026-11-30 00:44 启动） | 原文本地留存 | 本地证据目录 `latest-修复验证-20261130-0044.log` | 两 JAR `Found mod file`（locator=`MC_INSTANCE/mods`）；Mod 列表含 `touhou_little_maid` 1.5.3、`cloth_config` 15.0.140；4 错误=0；`Game took 23.415 seconds to start` |
| E-07 | build_pack.py 修复 Diff | Diff 文本本地留存 | 本地证据目录 `build_pack-修复Diff.txt` | rmtree 移除 + 双斜杠替换，共两处 |
| E-08 | 临时目录双次运行测试 | 输出本地留存 | 本地证据目录 `build_pack_test\` | exit 0×2；资产存活；白名单复制；双斜杠替换全中 |
| E-09 | 数据包只读核验 | 结论入 REPORT §4 | `MC_TARGET_SAVE/datapacks/blueprints` | pack_format 48；load→restore:onload；#done 守卫；items 94 条 |
| E-10 | 目标世界时间戳核对 | 结论入 REPORT §4 | `MC_TARGET_SAVE` | 全部 region/entities/level 文件停留在创建时刻，无重建写入 |
| E-11 | 实例映射与启动入口核查（UX-STATE-CHECK 轮） | 结论入 `UX-STATE-CHECK-REPORT.md` §2 | 本机 4 个实例 | 4 实例 mods 计数 78/31/78/218；两个 NeoForge BAT 结构一致；args.txt `--gameDir` 与日志首行一一对应 |
| E-12 | 源 Mod 全量清单（REVIEW-03 §4 整改） | 仓内 CSV | 本任务目录 `source-mod-manifest.csv` | 78 行，每行含源 JAR 名/modId/版本/类别/迁移状态/目标版本/测试级别 |
| E-13 | 资源包 mcmeta 兼容性 | 结论入 UX-STATE-CHECK-REPORT §4 | 本机 TEST 三套 ZIP | CozyUI 本体 format 15/支持 1–64；ysnEX min 15/支持 15–999；L10nMods 支持 1–64，均兼容 1.21.1 |
| E-14 | 资源包是否实际加载（决定性） | 结论入 UX-STATE-CHECK-REPORT §4 | 本机 TEST 日志（latest.log 与历史 gz） | `Reloading ResourceManager` 仅 `vanilla, mod_resources, mod/...`；`file/` 判定 False；`CozyUI` 0 命中 → 从未加载 |
| E-15 | 光影生效证据 | 结论入 UX-STATE-CHECK-REPORT §4 | 本机 TEST 日志 + `config/iris.properties` | `Using shaderpack: BSL_v10.1.8.zip`（01:40:09、01:58:15 两次）；`enableShaders=true` |
| E-16 | 世界归属核查 | 结论入 UX-STATE-CHECK-REPORT §4 | 本机 TEST `saves` | `UX测试世界` 01:55:41 最后保存，仅存在于 TEST；TARGET/SRC 未变 |
| E-17 | 资源包首次真实加载（复验轮） | 结论入 `UX-RESOURCEPACK-RETEST-REPORT.md` §1/§4 | 本机 TEST `options.txt` + `logs/latest.log` | options `resourcePacks:["vanilla","mod_resources","file/CozyUI+_v1.10.zip"]`；02:37:45 重载链含该包；无加载错误 |
| E-18 | 复验前后配置哈希 | 结论入复验报告 §2 | 本机 `BACKUP/ux-test-20261130-pre-retest/` | options 前 `04A6D0D9…F2C6F280` → 后 `25B6368D…FED78BD`；iris 与 4 个 quickskin 配置备份哈希已记录 |
| E-19 | 资源包未启用的原因（操作层） | 结论入复验报告 §5 | 本机会话观测 | 虚拟点击经 IPC 后间隔超游戏 250ms 双击阈值，双击/拖拽均未触发转移；最终由用户在场应用 |
| E-20 | 相机截图证据缺口 | 复验报告 §3 UXR-9 | 本机会话 | 主题变化为屏幕观测，未持久化截图；仅作辅助依据 |
