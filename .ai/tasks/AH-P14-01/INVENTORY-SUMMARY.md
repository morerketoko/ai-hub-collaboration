---
task_id: AH-P14-01
status: SUBMITTED
result: PASS
scope: READ_ONLY 盘点（未迁移、未清理）
generated_at: 2026-11-30T02:20:00+08:00
host: Windows（主机名与用户名已脱敏）
---

# AH-P14-01 C 盘占用盘点摘要（脱敏）

本文件只含脱敏路径别名与统计量。精确绝对路径、完整文件名清单与命令原始输出保存于本机
`F:\AI-Hub\reports\AH-P14-01-local-inventory.md`，不进入公共仓库。

## 0. 结论速览

1. 四类产品均已安装，无 `NOT INSTALLED` 项：Codex（CLI + Desktop 双通道）、Codex++ 2.9.0、豆包桌面端 2.37.18、DSH 0.2.2-rc.3。
2. Codex 活动 Home 确认为 `F:\Codex\home`（`CODEX_HOME` 指向、`logs_2.sqlite` 实时写入）；`%USERPROFILE%\.codex` 是 R3 保留的 C 原备份；`F:\Codex\backups\20261128-150125-AH-P13-A\home` 是 AH-P13-A 失败的第一轮部分副本。
3. C 盘上属这四类产品的实测占用合计 **≈12,393.8 MiB（约 12.10 GiB）**，占 C 盘已用 225.88 GB 的 **约 5.4%**。其中豆包 `User Data` 6,831.2 MiB 是单点最大项，Codex 桌面 MSIX 三件套（主包 + 运行时 + 包数据）合计 3,546.7 MiB 是第二大头。
4. DSH 在 C 盘**没有实体占用**：`%USERPROFILE%\.dsh` 是指向 `F:\DSH\home` 的目录联接（Junction）。
5. 本轮全部命令为只读；前后快照证明 C 侧五处盘点目标（文件数、体积、最后写入时间）未因本轮动作发生变化，唯一变动来自仍在运行的应用自身（活动 Home 与 DSH Home 持续写入）。
6. 迁移方案与分组见 `.ai/reports/AH-P14-01.md`；本轮**未执行**任何安装、卸载、环境变量改写、联接创建、Move 或清理。

## 1. 主机与磁盘水位

| 盘符 | 已用 GB | 可用 GB | 备注 |
|---|---:|---:|---|
| C | 225.88 | 11.60 | 盘点对象所在盘，水位紧张 |
| D | 1103.44 | 767.09 | 有充裕空间 |
| E | 212.80 | 80.17 | 豆包安装目录所在盘 |
| F | 348.16 | 253.11 | Codex Home / DSH Home / Codex++ 所在盘 |
| G | 528.85 | 1326.62 | 空间最充裕 |

时间基准：`2026-11-30 02:11 +08:00`。全盘扫描未执行（禁止项）。

## 2. 产品身份（AC-1）

| 产品/组件 | 身份判定 | 版本 | 安装类型 | 安装位置 | 进程映像 |
|---|---|---|---|---|---|
| Codex CLI | 独立 CLI 二进制（无版本资源，版本取自 AH-P13-A 清单） | `0.171.0-alpha.13.2`（构建目录 `05cc0fd428644ef6`） | 用户态目录投放，无独立卸载项 | `%LOCALAPPDATA%\OpenAI\Codex\bin\<build>\` | `codex.exe app-server`（PID 66544，启动 2026-11-29 20:14:25，父进程为 DSH） |
| Codex Desktop | MSIX / Microsoft Store 包 | `26.1120.6357.0` | Store 签名（SignatureKind=Store），非框架、可卸载 | `%PROGRAMFILES%\WindowsApps\OpenAI.Codex_<版本>_<架构>__<发布者哈希>` | 未运行 |
| Codex Primary Runtime | MSIX 框架依赖（SignatureKind=Developer，IsFramework=True） | `26.1123.915.0` | 随桌面端的框架包 | `%PROGRAMFILES%\WindowsApps\OpenAI.CodexPrimaryRuntime.<版本>_<架构>__<发布者哈希>` | 未运行 |
| Codex++ | Electron 桌面应用 | `2.9.0`（Company=bigpizzav3） | 用户态安装，含 `uninstall.exe`，HKCU 卸载项 | `F:\Codex++` | `codex-plus-plus.exe`（PID 10528，启动 11-29 22:33:59，父进程 uTools） |
| 豆包桌面端 | 用户态安装（HKCU 卸载项，未写 InstallLocation），Chromium 内核 | `2.37.18`；主程序文件版本 `147.0.7727.149` | 自带 `uninstall.exe`，开始菜单快捷方式指向安装目录 | `E:\Doubao`（`app\` 子目录放主体） | `Doubao.exe` 21 个进程，最早 2026-11-28 15:46:09；另有其内置 sandbox 运行时 node 子进程 |
| DSH | 桌面应用 | `0.2.2-rc.3`（文件版本 0.2.2.0） | 用户态安装，HKCU 卸载项 | `F:\DSH\Desktop` | `DeepSeek Harness.exe` 7 个进程 |

补充：另有 `codex-windows-sandbox-service`（PID 54760，Path 不可读）在运行，属 Codex 侧沙箱服务组件，二进制位置未能确认 → 记为 UNKNOWN。

## 3. Codex Home 三态判定（AC-2）

| 角色 | 脱敏路径 | 判据 |
|---|---|---|
| **活动 Home** | `F:\Codex\home` | 用户级 `CODEX_HOME=F:\Codex\home`（Machine 级为空）；`logs_2.sqlite` 在 01:46:55 与 02:05:15 两次采样均在写入；`.codex-global-state.sqlite` 最后写入 11-29 20:30:12；体积大于 C 侧且含 R3 之后新增内容 |
| **C 原备份** | `%USERPROFILE%\.codex` | R3 保留的回滚材料；`sessions` 68 文件、最新写入 11-29 20:17:28 后不再增长；今日仅 2 个文件被改动（见 §7 异常 7.2）；`CODEX_HOME` 未指向它 |
| **旧 F 部分副本** | `F:\Codex\backups\20261128-150125-AH-P13-A\home` | AH-P13-A 第一轮 Robocopy 的部分结果（退出码 9），无 `sessions` 子目录，最后写入 11-28 14:56:44，与活动 Home 不同构 |

- 三者互不重叠，字节数互不包含（均按 `/XJ` 不跟随联接统计）。
- R3 基线提示"修复前有一次 resume 往 C 原会话追加测试 turn，该文件必须保留"：本轮仅确认 C 侧 `sessions` 仍存在（68 文件 / 43.5 MiB）且**未读取会话正文**，未做进一步内容判定。
- 未发现 C 与 F 之间存在 `.codex` 级别联接；`%USERPROFILE%\.codex` 的 LinkType 为空。

## 4. C 盘目录清单（AC-3）

统计口径：`Get-ChildItem -Recurse` 汇总字节数；三处关键目录另用 `robocopy /L /XJ` 复核为不含联接的真实字节。MiB = 1024²。

| 脱敏路径 | 产品归属 | 类别（TASK §3） | 文件数 | 字节数 | MiB | 最后写入 | 活动 | 可再生成 | 可能含用户数据 |
|---|---|---|---:|---:|---:|---|---|---|---|
| `%USERPROFILE%\.codex` | Codex | 会话数据库/历史/记忆 + 备份/旧副本 | 10,026 | 1,215,262,651 | 1,159.0 | 2026-11-30 01:32 | 基本休眠 | 部分（`.tmp`、缓存） | 会话、记忆、配置、插件、备份 |
| `%LOCALAPPDATA%\OpenAI\Codex` | Codex CLI | Runtime/CLI/应用二进制 | 3,206 | — | 853.8 | 2026-11-26 19:52 | 二进制被 DSH 拉起使用 | 否（需安装器） | 无 |
| `%LOCALAPPDATA%\Packages\OpenAI.Codex_<包标识>` | Codex Desktop | 应用数据（LocalCache 为主） | 16,123 | — | 713.0 | 2026-11-29 20:30 | 休眠（应用未运行） | 部分（LocalCache 712.1） | 应用本地状态 |
| `%PROGRAMFILES%\WindowsApps\OpenAI.Codex_<版本>` | Codex Desktop | 安装程序/应用二进制 | 2,907 | — | 1,743.7 | — | 未运行 | 否 | 无 |
| `%PROGRAMFILES%\WindowsApps\OpenAI.CodexPrimaryRuntime.<版本>` | Codex Desktop 依赖 | 安装程序/应用二进制（框架） | 17,569 | — | 1,090.0 | — | 未运行 | 否 | 无 |
| `%USERPROFILE%\.cache\codex-runtimes` | Codex CLI | 可再生成缓存 | 203 | — | 1.7 | 2026-11-29 | 休眠 | 是 | 无 |
| `%APPDATA%\Codex++` | Codex++ | 非敏感配置 + 扩展数据 | 34 | — | 1.4 | 2026-11-29 22:34 | 应用在运行，目录未写入 | 否 | 扩展配置、用户脚本 |
| `%LOCALAPPDATA%\Doubao\User Data` | 豆包 | 应用数据（Chromium 用户数据）+ 缓存 + 日志 | 76,560 | 7,163,103,622 | 6,831.2 | 2026-11-30 06:19（异常，见 §7） | **活动**（21 进程） | 部分（Cache/Code Cache） | 登录状态、会话、扩展、本地存储 |
| `%APPDATA%\doubao` | 豆包 | 非敏感配置 | 2 | — | ≈0.0 | — | 休眠 | 否 | 配置 |
| `%LOCALAPPDATA%\ByteDance` | 豆包 | 非敏感配置 | 2 | — | ≈0.0 | — | 休眠 | 否 | 配置 |
| `%USERPROFILE%\Documents\Codex` | Codex | 项目工作区 | 77 | — | 0.9 | 2026-09-05 | 休眠 | 否 | 项目文稿 |
| `%USERPROFILE%\.agents` | 通用（Codex 侧） | 非敏感配置/技能 | 361 | — | 2.8 | — | 休眠 | 否 | 技能与规则 |

非 C 盘的同族目录（供对照，不计入 C 占用）：

| 脱敏路径 | 产品归属 | 文件数 | 字节数 | MiB | 最后写入 |
|---|---|---:|---:|---:|---|
| `F:\Codex\home` | Codex（活动 Home） | 10,021 | 1,527,847,247 | 1,457.1 | 2026-11-30 02:05 |
| `F:\Codex\backups\20261128-150125-AH-P13-A\home` | Codex（旧 F 副本） | 9,929 | — | 845.9 | 2026-11-28 14:56 |
| `F:\Codex\cache` | Codex（空目录） | 0 | 0 | 0.0 | — |
| `F:\Codex\manifests` | Codex（本地清单） | 1 | 4,122 | 0.0 | 2026-11-28 15:16 |
| `F:\Codex++` | Codex++（安装目录） | 2 | — | 129.6 | — |
| `F:\DSH\home` | DSH（活动 Home） | 48,140 | — | 2,471.5 | 2026-11-30 02:05 |
| `F:\DSH`（含 Desktop/models/agents） | DSH（整体） | 56,362 | — | 3,791.5 | 2026-11-30 02:05 |
| `E:\Doubao` | 豆包（安装目录） | 4,425 | — | 1,786.7 | 2026-11-30 00:43 |

### 4.1 `%USERPROFILE%\.codex` 内部构成（C 原备份）

| 子项 | 文件数 | MiB | 备注 |
|---|---:|---:|---|
| `plugins` | 2,128 | 501.4 | 内含自指联接 `plugins\cache\openai-bundled\chrome\latest` → 同级 `26.1120.50957`（51 文件 / 1.1 MiB），统计按 `/XJ` 不跟随 |
| `.tmp` | 6,186 | 261.0 | 含 `codex-plus-plugin-market\index-full-v2.json`（15,523,092 B，今日 01:32 被重写） |
| `sqlite` | 8 | 99.7 | 历史库目录（未打开、未跑校验） |
| `sessions` | 68 | 43.5 | 最新写入 11-29 20:17（含 R3 修复前 resume 追加的测试 turn 文件） |
| `archived_sessions` | 29 | 29.3 | — |
| `.sandbox-bin` | 1 | 7.8 | — |
| `backups_state` | 61 | 7.6 | — |
| `skills` | 474 | 7.2 | — |
| `vendor_imports` | 803 | 5.8 | — |
| `cache` / `attachments` / `model-catalogs` | 4 / 75 / 2 | 2.6 / 1.6 / 0.7 | — |
| 根级数据库与清单 | — | 约 195 | `logs_2.sqlite` 69,189,632 B；`thread_history_1.sqlite` 123,396,096 B；`state_5.sqlite` 638,976 B；`.codex-global-state.sqlite` 221,184 B；其余小库合计 < 1 MiB |

### 4.2 豆包 `User Data` 内部构成（C 侧最大单点）

| 子项 | 文件数 | MiB | 性质判断 |
|---|---:|---:|---|
| `sdk_storage` | 274 | 2,350.3 | 其中 `log` 36 文件 / 2,249.0 MiB 为可清理日志；其余为 SDK 存储 |
| `sandbox_runtime` | 48,714 | 1,671.8 | 内置沙箱运行时（含 node 等），非用户数据，但其 node 进程正被运行中的豆包使用 |
| `Default` | 25,024 | 1,569.1 | Chromium 用户配置（详见下表） |
| `update` | 2 | 804.8 | 待安装更新包 `…-5th-package` 843,891,689 B，mtime 2026-11-26 03:59 |
| `gecko_cache` | 344 | 210.4 | 可再生成缓存 |
| `aha` | 1,068 | 143.0 | 可再生成缓存/日志 |
| `BulitinExtensions` | 858 | 37.5 | 内置扩展 |
| 其余 20+ 子项（`coding`、`GrShaderCache`、`extensions_crx_cache`、`repair`、`update_data`、`client_local_file`、`NetStats` 等） | — | 合计 < 30 | 缓存/配置/更新元数据 |

`Default` 主要子项：`.doubao` 3,836 / 229.3（Agent 侧技能与工作区，含 `agent_mode\workspace`）；`sandbox_envs_dir` 3,241 / 285.3；`Cache` 1,332 / 279.4；`Code Cache` 13,678 / 270.1；`connector_runtime` 282 / 254.9；`Service Worker` 284 / 69.5；`WebStorage` 314 / 56.2；`IndexedDB` 187 / 36.5；`DoubaoStorage` 17 / 28.0；`Local Storage` 14 / 17.9；`Extensions` 139 / 10.7；`agent_infra` 1,418 / 6.2。

### 4.3 按产品汇总（C 盘）

| 产品 | 构成 | MiB 合计 | GiB | 占 C 已用 |
|---|---|---:|---:|---:|
| Codex | C 原备份 1,159.0 + CLI 运行时 853.8 + Desktop MSIX 1,743.7 + Runtime 1,090.0 + 包数据 713.0 + 运行时缓存 1.7 | 5,561.2 | 5.43 | 2.40% |
| 豆包 | `User Data` 6,831.2 + 两处配置 ≈0.0 | 6,831.2 | 6.67 | 2.95% |
| Codex++ | `%APPDATA%\Codex++` 1.4 | 1.4 | 0.00 | <0.01% |
| DSH | C 上仅一个 Junction，实体在 F | 0.0 | 0.00 | 0.00% |
| **合计** | — | **12,393.8** | **12.10** | **≈5.4%** |

口径说明：以上仅统计 C 盘上"属这四类产品"的目录，不含 `%USERPROFILE%\.agents`（2.8 MiB，通用）与 `Documents\Codex`（0.9 MiB，工作区），二者未计入合计但已单列于 §4。

## 5. 重解析点观测（只读，未创建、未修改）

| 路径 | 类型 | 目标 | 影响 |
|---|---|---|---|
| `%USERPROFILE%\.dsh` | Junction | `F:\DSH\home` | DSH 在 C 盘零实体占用；统计时不得重复计入 F 侧字节 |
| `%USERPROFILE%\.codex\plugins\cache\openai-bundled\chrome\latest` | Junction | 同级 `…\chrome\26.1120.50957` | 位于备份内部，不指向 C 外；`/XJ` 口径下不双计 |
| `F:\Codex\home\plugins\cache\openai-bundled\chrome\latest` | Junction | 同级 `…\chrome\26.1120.50957` | 活动 Home 内部联接 |

`%LOCALAPPDATA%\Doubao\User Data` 及其子目录未发现联接；`Local\doubao` 与 `Local\Doubao` 是同一目录的大小写差异，非联接。

## 6. 版本与身份证据链

| 项 | 证据 |
|---|---|
| Codex CLI 版本 | 该二进制无版本资源（FileVersion/ProductVersion 均为空）；版本号取自 `F:\Codex\manifests\AH-P13-A-local-report.md`（本地清单，11-28），构建目录名 `05cc0fd428644ef6` |
| Codex Desktop | `Get-AppxPackage`：`26.1120.6357.0`、`SignatureKind=Store`、`NonRemovable=False`、`IsFramework=False` |
| Primary Runtime | `Get-AppxPackage`：`26.1123.915.0`、`SignatureKind=Developer`、`IsFramework=True` |
| Codex++ | 卸载项 `Codex++ | 2.9.0`；exe 文件版本与产品版本均 `2.9.0`，Company `bigpizzav3` |
| 豆包 | 卸载项 `豆包 | 2.37.18`；`Doubao.exe` 文件版本 `147.0.7727.149`；`uninstall.exe` 2.37.18 |
| DSH | 卸载项 `DeepSeek Harness | 0.2.2-rc.3`；exe 文件版本 `0.2.2-rc.3` |
| Appx 卷 | `Get-AppxVolume` 仅返回 C 一个卷（`%PROGRAMFILES%\WindowsApps`，IsSystemVolume=True）；`Get-AppxDefaultVolume` 亦为 C → 现状态下无法直接把 Store 包移到 F |

## 7. 异常与未决观测

7.1 **未来时间戳**：豆包 `User Data\Default\.doubao\agent_mode\workspace\.skills\jianying-create\*` 等文件 mtime 为 `2026-11-30 06:19:30`，比采样时钟（02:11）超前约 4 小时 8 分。其余目录无此现象。判定为时间戳异常（可能来自带原 mtime 的归档解包或一次性时钟异常），不代表"未来写入"，不影响体积结论。

7.2 **C 原备份今日被写入两个文件**：`%USERPROFILE%\.codex\.tmp\codex-plus-plugin-market\index-full-v2.json`（15,523,092 B，01:32:28）与 `%USERPROFILE%\.codex\sqlite\logs_2.sqlite-shm`（32,768 B，01:31:58）。两处均与 Codex++（PID 10528，22:33 启动）活动时间吻合，且文件位于 `codex-plus-plugin-market` 命名空间内 → 高度指向 Codex++ 的插件市场仍按 `%USERPROFILE%\.codex` 读写缓存，而非 `CODEX_HOME`。该机制未获官方文档或源码证据 → 记为 UNKNOWN，但足以否定"C 原备份完全不再被写入"的假设。

7.3 **`CODEX_PLUS_STATE_DIR` 不存在**：`HKCU:\Environment` 中无该值名（`GetValueKind` 抛 "The specified registry key does not exist."）。因此 Codex++ 是否支持状态目录覆盖无本地证据 → UNKNOWN。

7.4 **`C:\Users\...\.codex\.tmp` 与 `F:\Codex\home\.tmp` 同为 6,186 文件 / 261.0 MiB**：两者非联接（全深度扫描无重解析点），但内容副本关系明显；差异在索引文件 mtime（C 侧 11-30 01:32，F 侧 11-29 20:15）→ 两份独立副本。

7.5 **豆包自带 node 沙箱进程**：`…\Doubao\User Data\sandbox_runtime\bases\<哈希>\node\node.exe` 正在运行。其可执行文件位于用户数据目录内，说明 `sandbox_runtime` 不是纯缓存，迁移或清理都会直接影响运行中的豆包 Agent 能力。

7.6 **未取得官方文档正文的两项**：Codex 配置文档已迁往 `developers.openai.com`（仓库内 `docs/config.md` 仅剩指路说明），本机网络未取回正文，故 `CODEX_HOME` 的迁移语义只按"本地实测生效"计；豆包桌面端用户数据目录的官方迁移方式未找到任何文档依据 → UNKNOWN。Microsoft Learn 的 `Move-AppxPackage -Package … -Volume …` 文档已取回，可作为 Store/MSIX 包迁移的官方命令依据（前提是目标盘存在 Appx 卷，本机当前不具备）。

## 8. 本轮边界（自检）

- 未安装、卸载、升级或修复安装任何应用；未执行 Windows Apps Move；未写入任何注册表值（仅只读查询用户环境变量与卸载项）；未修改任何环境变量。
- 未创建/删除联接或符号链接；未改动 ACL 或所有权。
- 未复制、移动、重命名、覆盖、删除任何 C/F 现存目录、文件、数据库、缓存、配置或备份。
- 未读取会话正文、未读取数据库表、未对活动库执行 `quick_check`；未读取/哈希/上传任何凭据文件。
- 未全盘扫描；未跟随未知重解析点（遇到的三个联接均已明示其目标）。
- 详细命令与前后态对照见 `.ai/evidence/AH-P14-01-validation.log`。
