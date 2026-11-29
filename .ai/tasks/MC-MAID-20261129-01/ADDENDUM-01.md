# 现场补充诊断 01：启动依赖缺失与构建脚本保护

- 关联任务：`MC-MAID-20261129-01`
- 来源：用户上传的 DSH 完整会话导出（session.v4.jsonl）及 2026-11-29 启动错误截图
- 性质：上游独立复核；不得把历史日志当作当前机器状态

## 1. 当前截图所示错误

截图中 FML 报告 4 个依赖错误：

- `solmaid` 要求 `touhou_little_maid >= 1.4.6)，当前识别为未安装；
- `maidbeacon` 要求 `touhou_little_maid >= 1.4.6)，当前识别为未安装；
- `maidsoulkitchen` 要求 `touhou_little_maid >= 1.1.13)，当前识别为未安装；
- `betterf3` 要求 `cloth_config >= 15.0.0)，当前识别为未安装。

这只能证明**本次截图对应的启动环境没有识别这两个依赖**，不能证明对应 JAR 一定不存在或下载失败。

## 2. 上传的 DSH 会话记录中可复核的历史事实

1. `build_pack.py` 的原始实现将 `SRC` 仅转换为正斜杠后执行一次 `raw.replace(old, new)`；它没有替换 Windows 反斜杠形式。
2. 初次运行时，日志曾显示 Mod 文件从 `F:\\Minecraft\\instances\\朋友1.21.1\\mods` 加载，证明旧 `--gameDir` 路径问题曾真实发生。
3. 后续 DSH 在命令中显式执行了两次替换：
   - `F:\\Minecraft\\instances\\朋友1.21.1` → `F:\\Minecraft\\instances\\maid-trinkets`
   - `F:/Minecraft/instances/朋友1.21.1` → `F:/Minecraft/instances/maid-trinkets`
   命令输出旧路径剩余数为 0。
4. 同一历史运行的日志检查输出 `spiky=True`、`toms_storage=True`、`ironchest=True`、`touhou=True`、`Sound engine started=True`；随后日志还记录女仆模型加载约 3494 ms。
5. 历史 `mods` 目录清单中确实出现过：
   - `touhoulittlemaid-1.5.3-neoforge+mc1.21.1.jar`
   - `cloth-config-15.0.140-neoforge.jar`
   因而目前不应直接把截图问题归因为这两个 JAR 未下载。
6. 历史记录证明 DSH 曾经手动修正过 `args.txt`，但没有证明构建脚本本身已修复；也没有证明当前截图使用的是那次验证过的启动入口。

## 3. 新发现的 P0 数据保护问题

当前 `F:\\Minecraft\\tools\\build_pack.py` 历史版本包含：

```python
if os.path.isdir(DST):
    shutil.rmtree(DST, ignore_errors=True)
```

其中 `DST` 指向整个 `maid-trinkets` 实例根目录。该脚本若在世界和配置建立后再次运行，会删除目标实例中的 saves、mods、logs、config、备份等内容。

**立即要求：不得再次运行当前版本的 `build_pack.py`。** 先只读确认当前文件是否仍有此逻辑；修复时将构建操作限制在明确的生成文件/Mod 文件范围，严禁递归删除实例根目录。不得为验证修复而重建或清空现有实例。

## 4. 本轮执行要求（优先级高于常规 Mod 补齐）

### P0 — 保护现有实例
- 暂停运行任何会删除 `maid-trinkets` 根目录的构建脚本。
- 只读核对目标世界、已有备份、实例文件夹存在性；不要覆盖或清理。
- 修复构建脚本时只做最小范围编辑；先备份脚本本身，并对比 Diff。

### P1 — 确认本次启动实际使用的 gameDir
- 读取当前 `启动-女仆饰品版.bat` 和 `args.txt`。
- 正确解析 `--gameDir` 参数及其后一个参数值；它必须是目标实例 `maid-trinkets`，不能是 `朋友1.21.1`。
- 检查 `-DlibraryDirectory`、模块路径、natives 等路径；允许共享库目录指向既有 junction，但不能把游戏数据目录指回朋友实例。
- 用 `Get-CimInstance Win32_Process` 记录实际 `javaw.exe` 命令行和进程启动时间。
- 由用户通过目标实例的 `启动-女仆饰品版.bat` 启动一次，或在当前可复现条件下使用该入口；不得通过不明启动器配置替代。
- 读取这次启动新生成的 `latest.log`，确认时间戳与本次启动匹配；若仍有 FML 错误，读取对应 crash report 的 `Mod file:` 路径。
- 记录实际读取的 mods 路径。不能仅用 `Sound engine started` 或日志中出现字符串作为完整 Mod 加载证据。

### P2 — 只在路径正确后检查 JAR
- 检查目标目录中 `touhoulittlemaid-1.5.3-neoforge+mc1.21.1.jar` 与 `cloth-config-15.0.140-neoforge.jar` 是否存在、大小非零、ZIP CRC 可读。
- 从 `META-INF/neoforge.mods.toml` / `META-INF/mods.toml` 读取真实 modId 和依赖声明，确认分别提供 `touhou_little_maid` 与 `cloth_config`。
- 若文件存在且元数据正确，不要重复下载；继续调查加载路径/启动入口。
- 只有证明文件缺失、损坏或版本不匹配后，才补齐对应 JAR，并记录来源、版本、哈希。

## 5. 停止条件

- 如果目标实例目录或目标世界疑似被删除、覆盖或损坏，立即停止写操作并报告。
- 如果 `--gameDir` 解析结果仍不确定，不要启动重建任务。
- 如果正确目标路径下的 JAR 完整、元数据正确但仍无法识别，停止盲目替换依赖，交上游进一步分析。
- 不要在本轮执行存档重建；先恢复稳定、可重复验证的 Mod 加载。

## 6. 验收补充

- AC-1 增补：`--gameDir` 明确指向 `maid-trinkets`，并由本次启动证据证明。
- AC-2 增补：本次启动成功识别 `touhou_little_maid`、`cloth_config`，以及依赖它们的 `solmaid`、`maidbeacon`、`maidsoulkitchen`、`betterf3`；不存在对应 FML missing dependency。
- AC-9 增补：`build_pack.py` 不再具有删除整个实例根目录的行为；重复执行构建步骤不会删除 saves、logs、config、备份或其他非构建产物。
- 以上项目未取得本次运行证据前不得标 PASS。

