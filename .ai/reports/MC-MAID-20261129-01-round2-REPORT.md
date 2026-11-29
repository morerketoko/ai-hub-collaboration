# Execution Report — MC-MAID-20261129-01（第 2 轮，脱敏版）

- 任务 ID / 轮次 / 执行时间：`MC-MAID-20261129-01` / 第 2 轮 / 2026-11-30 00:35–01:10（UTC+8）
- 执行端、环境：豆包执行端，Windows 11 本机（Java 21 / NeoForge 21.1.267 / MC 1.21.1 实例）；依据统一执行令固定 `1c14e1f`
- 总体状态：**PARTIAL**（本轮首要目标"恢复启动"已 PASS；世界重建按执行令排在其后，尚未开始）
- 路径代称：`MC_ROOT`=Minecraft 根目录，`MC_INSTANCE`=目标实例，`MC_TOOLS`=工具目录，`MC_LAUNCH_BAT`=目标启动 BAT，`MC_FRIEND_INSTANCE`=朋友实例，`MC_STAGING_INSTANCE`=历史 staging 实例。代称仅在本机解析。

## 1. 结论摘要

**根因**：FML 实际扫描的 mods 目录与 `--gameDir` 均正确指向 `MC_INSTANCE`（运行日志实证），四个依赖错误的真实原因是 `touhoulittlemaid-1.5.3-neoforge+mc1.21.1.jar` 与 `cloth-config-15.0.140-neoforge.jar` **两个依赖 JAR 在目标 mods 目录真实缺失**（现场 29 JAR、mods-disabled 空、FML 报 MISSING 三方一致）。

**修复**：两个 JAR 在本机其他实例内已有完好副本（全量 ZIP CRC 校验通过、元数据正确），直接复制恢复，**未重新下载任何 Mod**。重启验证：四个依赖错误全部消失，`touhou_little_maid` 1.5.3 与 `cloth_config` 15.0.140 被 FML 实际识别并加载，游戏正常到达主菜单，0 新增崩溃报告。

**附带修复**：`MC_TOOLS/build_pack.py` 已移除递归删除实例根目录的 `shutil.rmtree(DST)`，args 路径替换覆盖正/反斜杠两种形式，临时目录双次运行测试通过。

## 2. 实际操作与变更

只读盘点（命令均退出码 0）：关键路径存在性与时间戳、备份 ZIP SHA-256 与可读性（22 / 347 条目）、原主存档时间戳、junction 指向、BAT/args.txt 字节级读取（GBK，SHA-256 已记录）、mods 清单、故障日志与崩溃报告读取、候选 JAR CRC 与元数据核验、目标世界 region 时间戳核对。

写操作（仅 3 处，全部可回滚）：

1. `MC_INSTANCE/mods/` 新增 2 个 JAR（来自 `MC_FRIEND_INSTANCE/mods/`，源/目标 SHA-256 逐一比对一致）：
   - `touhoulittlemaid-1.5.3-neoforge+mc1.21.1.jar`（24,411,272 B，`101CEF1F…84D2A7A`）
   - `cloth-config-15.0.140-neoforge.jar`（1,163,890 B，`65E722E0…B4F3C0D4`）
2. 修复验证启动一次（同一 `MC_LAUNCH_BAT`），验证后游戏窗口优雅关闭；未触碰其他 Java 进程。
3. `MC_TOOLS/build_pack.py`：先备份 `.bak-20261130`，再最小修改（Diff 两处，见下），临时目录双次运行 exit 0。

```diff
-        shutil.rmtree(DST, ignore_errors=True)
+        print("目标已存在，不删除任何文件，仅创建缺失目录并更新白名单 jar：", DST)
+    os.makedirs(DST, exist_ok=True)
...
-    old = SRC.replace("\\", "/")   # 仅正斜杠
+    pairs = [(正斜杠形式), (反斜杠形式)]   # 双斜杠覆盖，断言两者至少命中其一
```

临时测试验证项：预置 saves/config 资产两次运行均存活；仅白名单 JAR 复制；非白名单不复制；args.txt 双斜杠旧路径全部替换。已知无害行为：junction 目标不存在时重跑输出"文件已存在"提示但无破坏。

## 3. 验收矩阵

| ID | 实际执行方法 | 状态 | 证据位置/摘录 |
|---|---|---|---|
| AC-1 | BAT/args.txt 字节读取 + 运行日志首行核对 | **PASS** | BAT 含 `cd /d "%~dp0"` + `javaw "@args.txt"`；`--gameDir` 指向 `MC_INSTANCE`（args.txt 与日志双证据） |
| AC-2 | 修复后重启，新日志逐项核对 | **PASS** | `Found mod file` 两 JAR（locator=`MC_INSTANCE/mods`）；Mod 列表含 `touhou_little_maid` 1.5.3 / `cloth_config` 15.0.140；4 错误消失；0 新增崩溃 |
| AC-3 | Diff 审查 + 临时目录双次运行 | **PASS** | rmtree 移除；双斜杠替换；资产存活；白名单复制；exit 0×2 |
| AC-4 | 数据包只读结构核验 | **PARTIAL** | 结构与执行令完全一致（pack_format 48；load→restore:onload；#done 守卫；双维度 forceload；build 顺序正确；items 恰 94 条）；1.21.1 实际解析/执行未测 |
| AC-5 | 未开始（按执行令在启动验收后） | UNKNOWN | — |
| AC-6 | 未开始 | UNKNOWN | — |
| AC-7 | 未开始 | UNKNOWN | — |
| AC-8 | 验证启动到主菜单，未进世界 | **UNKNOWN** | 无正式进入世界证据，不用主菜单冒充 |
| AC-9 | 哈希/时间戳/ZIP 可读性核对 | **PASS** | 原主存档 0 写入；两备份未覆盖、可读、SHA-256 已记录；目标世界文件时间戳未变 |
| AC-10 | 本地报告 + 证据索引 + 本检查点 | **PASS** | 本地完整报告与证据目录已建；本目录含 STATE/REPORT/RECEIPT/EVIDENCE-INDEX |

## 4. 调查发现

**事实**：① FML 扫描 `MC_INSTANCE/mods`、`--gameDir` 正确（本轮日志实证）；② 两个依赖 JAR 真实缺失于目标 mods；③ 本机其他实例内有完好等价副本，CRC/元数据均过；④ 目标世界文件全部停留在创建时刻（2026-11-27 15:54），无部分重建结果；⑤ 数据包结构逐项核验与执行令描述一致。

**推断**：① mods 目录在 2026-11-29 0:07 有增删操作（时间戳），两 JAR 疑在该次操作中被移出，操作者/原因未知；② 历史"47 JAR"与现场 29/31 JAR 的差异疑为 FML mod 总数口径（含 JarJar 内嵌 mod 如 kuma_api、spectrelib、simplebedrockmodel 等），未逐一解包核对；③ 两个 touhoulittlemaid 副本字节不同（差 2,496 B）但条目集一致，应为压缩差异、内容等价。

**已排除**：用户选错 profile（gameDir 实证正确）；FML 扫描朋友实例 mods（locator 全部正确）；JAR 损坏/元数据不符（CRC 与 mods.toml 通过）；需重新下载（本机副本完好，零下载）。

**未知**：2026-11-29 0:07 mods 变更的完整清单；地形冲突量化与 94 容器组件兼容性（待隔离验证）。

## 5. 偏离、风险与限制

1. 受控复现由执行端启动同一 `MC_LAUNCH_BAT` 完成（与双击等价），未等用户手动双击；验证后游戏已关闭。
2. 依赖 JAR 取自 `MC_FRIEND_INSTANCE`（历史构建源）；`MC_STAGING_INSTANCE` 有条目等价但字节不同的副本，未采用。
3. 验证启动产生一次真实游戏运行（仅主菜单，未进世界，无存档写入）。
4. 残留无害 WARN（Create 兼容 mixin、羊角音效、版本检查网络超时）未处理。
5. 根级 `.ai/STATE.md` / `.ai/REPORT.md` 未更新——授权措辞仅限"本任务目录"，按最保守解释执行，见 §7。

## 6. 回滚与产物

- 回滚：删除 `MC_INSTANCE/mods/` 中上述 2 个 JAR（大小/哈希见 §2）即回原状；`MC_TOOLS/build_pack.py` 用 `.bak-20261130` 还原。
- 产物（真实路径仅存本地报告）：本地证据目录含故障日志、修复验证日志、崩溃报告、脚本 Diff、临时测试夹具、完整执行报告；本目录为脱敏检查点文件。

## 7. 待上游决策

1. 根级 `.ai/STATE.md` / `.ai/REPORT.md` 是否提升更新（授权仅限本任务目录，本轮未动）。
2. "47 JAR"历史口径是否需补齐其他可选 Mod（当前 31 JAR 启动 0 缺失依赖错误）。
3. touhoulittlemaid 双副本取舍是否认可（已选 `MC_FRIEND_INSTANCE` 副本）。
4. 下一轮隔离验证方案确认：时间戳世界副本 → 地形冲突量化 → 服务端/客户端路线 → 函数执行与 94 容器逐一核对。
