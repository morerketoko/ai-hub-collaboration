# MC-MAID-20261129-01 — 统一执行令（整合版）

> 本文件是本任务的**单一执行入口**，整合原 `TASK.md`、`ADDENDUM-01.md`、`ADDENDUM-02.md` 与用户最新反馈。请按本文件执行，不要要求用户分别转述或逐条确认。原始文件保留作历史记录。
>
> 任务分支：`task/MC-MAID-20261129-01`
> 仓库：`morerketoko/ai-hub-collaboration`
> 原始固定基线：`9b8e134437830f4cb56cee3d58e6fb940869e7c4`
> 本统一执行令发布前分支 HEAD：`4e569a577dce071cbac6698fa0b45b5adad0f801`
> 模式：**C（深度调查 + 隔离验证 + 有界实施）**
> 授权：**SCOPED_WRITE**
> 同步：**CHECKPOINT，仅本任务分支和脱敏任务文件**

## 0. 当前首要目标

先修复/定位整合包启动时的缺失依赖问题，恢复稳定启动；**只有启动验收通过后**，才继续旧存档四套建筑与 94 个容器内容的重建。不要跳过启动故障直接做世界重建。

用户最新确认：出现截图错误时，用户是**双击目标 BAT 启动**，不是从 Minecraft Launcher 版本列表启动。因此首要调查具体 BAT、响应文件和实际 gameDir，不再把“用户选错 Launcher profile”当作首要假设。

## 1. 当前截图的确定事实

FML 窗口报告 4 个依赖错误：

1. `solmaid` 要求 `touhou_little_maid >= 1.4.6`，当前被识别为未安装；
2. `maidbeacon` 要求 `touhou_little_maid >= 1.4.6`，当前被识别为未安装；
3. `maidsoulkitchen` 要求 `touhou_little_maid >= 1.1.13`，当前被识别为未安装；
4. `betterf3` 要求 `cloth_config >= 15.0.0`，当前被识别为未安装。

截图只能证明**这一次启动中 FML 未识别两个依赖 Mod ID**；不能单凭截图推断 JAR 不存在或需要重新下载。

## 2. 已有背景与历史证据（必须区分历史与当前）

用户提供的 2026-11-29 上游报告称：

- 目标实例：`F:\Minecraft\instances\maid-trinkets`
- Minecraft 1.21.1 + NeoForge 21.1.267，报告称 47 个 JAR；
- 之前有过主菜单启动记录，日志出现 `Sound engine started`、`Model loading time: 3494 ms`，此前依赖错误计数为 0；
- 蓝图与数据包已准备，但世界尚未实际进入、未证明函数已执行；
- 目标实例的 assets、libraries、versions 使用 junction 复用共享资源；
- `args.txt` 是 GBK 编码，来自朋友实例参数文件。

上传的 DSH 会话包中还能复核：

- 历史 `build_pack.py` 创建目标实例时，先将整个 `DST` 目录递归删除：`shutil.rmtree(DST, ignore_errors=True)`，而 `DST` 指向整个 `maid-trinkets` 实例根目录。
- 该脚本生成 args 时只替换了正斜杠路径（`SRC.replace("\\\\", "/")` 后替换）；历史上曾出现反斜杠形式的旧 gameDir 未被替换、游戏扫描朋友实例 mods 的问题。
- DSH 后来手动修正过 args.txt 中正斜杠和反斜杠两种形式，并在某次历史启动中记录了女仆本体加载成功。
- 历史 Mod 清单曾包含 `touhoulittlemaid-1.5.3-neoforge+mc1.21.1.jar` 和 `cloth-config-15.0.140-neoforge.jar`；初次构建脚本输出 42 个 JAR，之后又补充蓝图依赖和补丁。历史存在不等于当前目标目录仍存在，也不等于本次运行读取了它们。

**因此：不得直接补下载，不得重建实例，不得运行当前旧版 build_pack.py。先现场核实。**

## 3. 本地环境与文件定位

已知目标路径：

- Minecraft 根目录：`F:\Minecraft`
- 目标实例：`F:\Minecraft\instances\maid-trinkets`
- 工具：`F:\Minecraft\tools`
- 蓝图：`F:\Minecraft\blueprints`
- 目标世界：`F:\Minecraft\instances\maid-trinkets\saves\自动化基地`
- 数据包：`F:\Minecraft\instances\maid-trinkets\saves\自动化基地\datapacks\blueprints`
- 启动入口预期为：`F:\Minecraft\instances\maid-trinkets\启动-女仆饰品版.bat`
- 响应文件：`F:\Minecraft\instances\maid-trinkets\args.txt`
- 构建脚本：`F:\Minecraft\tools\build_pack.py`
- 蓝图导出脚本：`F:\Minecraft\tools\mc_blueprint.py`
- 存档数据包生成脚本：`F:\Minecraft\tools\make_save_pack.py`
- 官方 Vanilla 1.21.1 服务端：`F:\Minecraft\tools\srv1211\server.jar`（**不是 NeoForge 模组服务端**）

备份位置（必须只读核对，不能覆盖）：

- 目标世界初始备份：`F:\Minecraft\instances\maid-trinkets\saves\_初始备份_自动化基地.zip`
- 原主存档备份：`F:\Minecraft\backups\主存档1_原版备份_20261127.zip`

如果实际路径与以上不同，先只读定位并报告，不扫描整盘、不跨项目寻找。

## 4. 阶段一：P0 保护与现场只读盘点

开始任何写操作前：

1. 确认目标实例、目标世界、原存档和两份备份均存在；记录大小、时间戳、SHA-256，并确认备份 ZIP 可读取。
2. 确认原 1.21.11 Fabric 主存档没有被修改；本任务始终只读。
3. 检查目标实例目录树、junction 指向、当前 Mod JAR 数量和文件清单；不删除、不移动、不覆盖任何文件。
4. 读取当前 `build_pack.py` 全文，确认是否仍有删除整个 DST 的逻辑，以及 args 替换逻辑是否同时覆盖 Windows 反斜杠与正斜杠。
5. **禁止运行当前旧版 `build_pack.py`**。先备份脚本本身，再最小修改并审查 Diff。修复目标：脚本不得删除实例根目录；只允许创建目录和按明确白名单复制/更新确切的 JAR/生成文件。重复运行不得删除 saves、logs、config、备份或其他非构建产物。先在临时测试目录验证，不得用真实实例作为破坏性测试对象。

如果发现目标实例、世界或备份已缺失/损坏，立即停止写操作并报告。

## 5. 阶段二：启动依赖错误根因调查（最高优先级）

### 5.1 确认实际 BAT 与响应文件

1. 确认用户双击的 BAT 完整路径；检查其内容与工作目录设置。不要仅凭文件名假定入口正确。
2. 检查 BAT 是否有 `cd /d "%~dp0"`，以及 `javaw.exe` 路径、`@args.txt` 是否相对当前 BAT 目录解析。
3. 读取目标 `args.txt` 原始字节、编码、SHA-256；不要直接用默认 UTF-8 读写 GBK 文件。
4. 正确解析 `--gameDir` 及其后一个参数值。必须明确指向 `F:\Minecraft\instances\maid-trinkets`，不能指向 `朋友1.21.1`。
5. 同时检查 `-DlibraryDirectory`、classpath、natives、version 路径。共享 libraries / versions 指向既有 junction 可以接受；游戏数据目录、mods 目录不能错指朋友实例。
6. 记录 BAT 完整路径、工作目录、响应文件绝对路径和 SHA-256。注意 Java 命令行可能只显示 `@args.txt` 而不展开参数，不能只依赖进程命令行判断。

### 5.2 获取本次启动证据

1. 记录当前时间与现有 `latest.log` 时间戳；由用户双击同一个目标 BAT 进行一次受控复现（若当前游戏已开，不要杀掉或重启其他 Java 实例）。
2. 读取这次启动新生成的 `logs\latest.log`、对应 crash report 和 FML 报错，确认日志时间戳确实属于本次启动。
3. 从 FML 日志中提取每个已发现 Mod 的实际 JAR 路径 / ModFile 路径，确认它扫描的是目标实例 `mods`，不是朋友实例。
4. 不能仅以 `Sound engine started`、主菜单出现或某个字符串存在作为依赖加载成功证据。

### 5.3 检查两个缺失依赖 JAR

只有确认实际读取路径后，再检查目标 `mods`：

- `touhoulittlemaid-1.5.3-neoforge+mc1.21.1.jar`
- `cloth-config-15.0.140-neoforge.jar`

逐项确认文件存在、大小非零、ZIP CRC/内容可读；读取 JAR 内 `META-INF/neoforge.mods.toml` 或 `META-INF/mods.toml`，确认 Mod ID 分别为：

- `touhou_little_maid`
- `cloth_config`

同时检查依赖这两个 Mod 的四个 Mod 元数据及版本要求。检查是否存在重复 JAR、损坏 JAR、错误版本、文件被放在 `mods-disabled` 或其他目录等情况。

判定路线：

- **JAR 不存在**：先检查是否在别处已有正确文件；确实缺失才下载对应版本，并记录来源、文件大小、SHA-256。
- **JAR 存在且元数据正确，但 FML 未识别**：继续查实际 gameDir、ModFile 路径、加载器日志和 JAR 扫描过程；禁止重复下载或盲目替换。
- **实际扫描路径错误**：最小修复 BAT/args.txt，并保留修复前副本与 Diff。
- **JAR 损坏/元数据不符**：先留存证据，再只替换该确切文件，不重建整个实例。

修复后重新启动一次，验收 FML 不再报告上述 4 个缺失依赖，并确认相关 Mod ID 均被加载。

## 6. 阶段三：恢复启动后，继续世界重建

启动问题通过后，才继续原目标。

### 6.1 数据包与蓝图只读核验

目标世界已有四套蓝图：

- bonefarm：9×8×10，105 个非空气方块；
- chickens：19×7×13，194 个非空气方块；
- piglin（下界）：17×8×9，420 个非空气方块；
- sugarcane：29×22×21，7,775 个非空气方块。

蓝图包含模组命名空间 `toms_storage`、`spikyspikes`、`ironchest`，相关 Mod 不得缺失，否则可能静默跳过方块。

数据包预期结构：

- `data/minecraft/tags/function/load.json` 调用 `restore:onload`；
- `restore:onload` 设置完成标记、forceload 所需区域，并延迟 100 ticks；
- `restore:build` 依次执行 sugarcane、bonefarm、chickens、下界 piglin、items，最后解除 forceload 并设置完成标记；
- `restore:reset` 仅用于受控重试；
- `restore:items` 有 94 条容器物品还原命令。

核对所有函数文件、命名空间、函数引用、维度、坐标、forceload 区域、pack_format、load tag、延迟和 done 守卫。不要直接重复运行函数。

### 6.2 隔离验证

1. 在新的时间戳测试目录创建目标世界副本，先校验复制完整性。
2. 量化四套蓝图包围盒与新世界原生地形的冲突，输出各 bbox 原生地形占比、冲突数量和关键坐标；本地报告可保留详细坐标，公开 GitHub 不上传。
3. 优先评估 NeoForge 21.1.267 专用服务端路线。注意 `srv1211\server.jar` 是官方 Vanilla 服务端，不能把它当成已安装 NeoForge 的模组服务端。
4. 若本机已有 NeoForge 服务端安装材料，先在隔离副本验证 Mod 侧兼容性与 datapack 解析，再执行函数并检查结果。需要新下载、安装关键依赖、改动现有客户端或扩大权限时先停止并报告。
5. 若服务端路线不适用，评估一次正常客户端进入隔离世界的方案；不再反复尝试无证据的自动关闭/启动。
6. 对照蓝图核验四套结构实际方块、模组方块、方块实体和维度位置。
7. 逐一核验 94 个容器：物品 ID、数量和兼容组件。1.21.11 独有组件若无法被 1.21.1 接受，必须记录具体容器/物品/错误，AC-物品项标 PARTIAL，不得静默忽略。

### 6.3 应用到正式目标世界

只有隔离副本验证通过、地形冲突已评估、物品兼容损失已明确后，才可：

1. 为正式目标世界另建时间戳备份并校验；
2. 在正式目标世界执行已验证流程；
3. 检查四套建筑与 94 个容器；
4. 由用户通过目标 BAT 启动客户端，真实进入世界做最终验证。

没有真实客户端进入证据时，客户端验收标 UNKNOWN；服务端验证不能冒充客户端验证。

## 7. 本轮暂不做的事情

- 不修改、降级、覆盖、删除原 1.21.11 Fabric 主存档。
- 不覆盖或删除任何既有备份。
- 不删除、重建或整体清空 `maid-trinkets` 实例目录。
- 不盲目重跑 `build_pack.py`，不重新下载已经存在且有效的 Mod。
- 不未经批准更换世界种子、重生成世界、移动/覆盖目标存档。
- 不升级 NeoForge、Java 或关键依赖，不大量增删 Mod。
- 不上传世界存档、region、蓝图原始数据、容器 NBT、私人坐标、完整本地路径、原始日志、Cookie、Token、API Key 到公开 GitHub。
- 不修改仓库 main、不合并、不强推、不改仓库可见性、不创建定时任务。
- 女仆 TTS / GPT-SoVITS / Player2 暂不配置；等世界验收后另行处理。

## 8. 停止条件

出现以下任一情况，停止相应写操作并报告：

- 目标路径/版本与前提不符；
- 原存档或目标世界备份缺失、损坏或无法校验；
- 原始主存档出现写入迹象；
- 目标世界已有无法判断的部分重建结果；
- `--gameDir` 无法明确解析；
- 依赖 JAR 存在且元数据正确，但仍无法确认 FML 实际加载路径；
- 构建脚本仍可能删除实例根目录；
- 地形冲突可能导致核心机器无法工作；
- 物品组件不兼容会造成静默损失；
- 服务端路线需要超出授权的依赖安装/配置/网络权限；
- 需要删除、重生成、覆盖或移动存档；
- 连续两轮没有新增有效证据。

## 9. 验收矩阵

| ID | 验收项 | PASS 条件 |
|---|---|---|
| AC-1 | BAT 与启动路径 | 用户双击的 BAT 已确认；工作目录、响应文件、gameDir 正确指向 maid-trinkets |
| AC-2 | 依赖 Mod 加载 | `touhou_little_maid` 与 `cloth_config` 被 FML 实际识别；四个依赖错误消失；相关 Mod 均加载 |
| AC-3 | 构建脚本安全 | 不再递归删除实例根目录；路径替换覆盖正/反斜杠；临时目录测试通过 |
| AC-4 | 数据包解析 | 1.21.1 能识别 datapack，函数/tag 无解析错误 |
| AC-5 | 建筑重建 | 四套结构在正确维度/位置生成，方块状态、模组方块和方块实体核对一致 |
| AC-6 | 容器还原 | 94 个容器逐一核对；任何组件/物品损失如实列出，不能静默 PASS |
| AC-7 | 地形冲突 | 四套结构地形冲突有量化结果；重大冲突未解决则不得整体 PASS |
| AC-8 | 客户端实测 | 用户通过目标 BAT 成功进入正式目标世界；没有实测证据为 UNKNOWN |
| AC-9 | 数据保护 | 原主存档无写入；原备份未覆盖；正式操作前目标世界备份可读取 |
| AC-10 | 本地交付与报告 | BAT、Mod 清单、版本、junction 依赖、恢复说明及七节报告齐全 |

状态只允许 PASS / PARTIAL / FAIL / BLOCKED / UNKNOWN。未执行或证据不足必须 UNKNOWN。

## 10. 报告与 GitHub 检查点

按 AI Workflow v1.1 七节格式报告：

1. 结论摘要；
2. 实际操作与变更（命令、退出码、文件 Diff）；
3. 验收矩阵（AC-1 至 AC-10）；
4. 调查发现（事实/推断/假设/未知分开）；
5. 偏离、风险与限制；
6. 回滚与产物（真实本地路径只留本地报告）；
7. 待上游决策。

本地报告可包含真实路径、详细坐标和日志。GitHub 仅同步脱敏的 Markdown 报告、状态摘要和文本证据索引。

只在 `task/MC-MAID-20261129-01` 分支工作；允许新增/更新本任务目录中的脱敏文件。提交前检查 git status、remote、branch、base/head、暂存 Diff、precheck、history-scan；只暂存明确白名单文件，不使用 `git add -A`、`-u`、`commit -a` 或 `--only`。推送后用 `git ls-remote` 核对远端 SHA。禁止合并 main、强推或创建 PR。

## 11. 执行节奏

请先回复任务领取确认、当前环境只读盘点结果、首个可区分假设的实验。随后自主执行本文件范围内的低风险工作，不必逐项等待用户批准。

**当前唯一优先事项：先证明用户双击 BAT 后实际加载的是哪个 gameDir、FML 实际扫描哪个 mods 目录，以及两个缺失依赖 JAR 的真实状态。启动验收恢复前，不要执行世界重建。**
