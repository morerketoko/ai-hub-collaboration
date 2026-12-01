---
task_id: AH-P14-02
kind: inventory-delta
baseline: task/AH-P14-01, artifact ecf4c4dc480b7913801626327ed403cc2bbe0452 (2026-11-30)
mode: READ_ONLY
executor: dsh
measured_at: 2026-12-01（机器本地时钟；详见 validation log 时钟异常注记）
---

# INVENTORY-DELTA — AH-P14-02

对 AH-P14-01 盘点基线做一轮只读复测（仅 metadata + activity，不读文件内容、不改任何状态）。路径以环境变量表示，机器标识不入仓。本机原始输出（含精确绝对路径）留存在本地 `F:\AI-Hub\reports\AH-P14-02-local-collect-A.txt`，不入公共仓库。

## 1. 卷与介质（AC-1 / AC-4）

| 项 | 复测值 | 判读 |
|---|---|---|
| C 卷 | 总量 237.48 GB；空闲 9.71 GB → 复测尾段 10.39 GB | 系统卷；空闲随正常活动波动 |
| F 卷 | NTFS；DriveType=Fixed；总量 645,606,141,952 B；空闲 271,398,080,512 B（≈252.8 GiB） | 960 GB SATA SSD 固定盘（disk 0），非可移动介质 |
| Appx 卷列表 | 仅系统卷 `C:\Program Files\WindowsApps`（IsSystemVolume=True） | **F 未注册为 Appx 卷** |
| 默认 Appx 卷 | 同上（唯一） | Move-AppxPackage 目标必须是已注册卷 → 现状不可直接迁移 |

## 2. 豆包 User Data 增量（AC-1 / AC-3）

基线（AH-P14-01）：全树 7,163,103,622 B / 76,560 files / 6,831.2 MiB。本轮未做整树重测（避免对运行中的活跃数据目录施加 7.6 万文件遍历负载），按区域抽样：

| 区域 | 基线 | 本轮复测 | 相对基线 | 最新 mtime | 分类（AC-3） |
|---|---|---|---|---|---|
| `update` | 804.8 MiB（单包 843,891,689 B，11-26） | 单包 849,999,632 B + update.task 16 B + update_report.json 168 B | +5.8 MiB，包文件被替换 | 2026-11-30 22:34 | regenerable（更新包可重下） |
| `sdk_storage\log` | log 2,249.0 MiB | 254 files / 2,794,036,172 B（2,664.9 MiB）；最大单文件 162,697,917 B | **+415.7 MiB / 约 30h** | 滚动至扫描当日 | regenerable（滚动日志） |
| `Default\Cache` | —（含于 Default 1,569.1 MiB） | 1,435 files / 302,586,463 B | — | 扫描窗口内 | regenerable（浏览器缓存，活跃） |
| `Default\Code Cache` | —（同上） | 13,783 files / 286,193,869 B | — | 扫描窗口内 | regenerable（活跃） |
| `gecko_cache` | 210.4 MiB | .js 257/18.9 MB + 无扩展 5 files/102,221,248 B + .pak 2/97,538,839 B | 大体持平 | 11-24（gecko2.db） | regenerable（偏静态） |
| `aha` | 143.0 MiB | 无扩展 1,205 files/251,926,187 B + .js 43 | 明显增长 | 扫描窗口内（TransportSecurity） | undecidable（运行时/业务态，非纯缓存） |

未抽样区域（Default 其余、sandbox_runtime 等）：维持基线值。基线既有结论持续成立——sandbox_runtime 内 node.exe 直接在 User Data 下运行，该区**不是**纯缓存。

Reparse point 扫描（depth ≤ 3）：0 处。目录结构无 junction/symlink 变化。

## 3. Codex Desktop MSIX 增量（AC-1 / AC-4）

- 包身份复测，与基线一致、无版本变化：
  - `OpenAI.Codex` 26.1120.6357.0（Store 来源，后缀 `_x64__2p2nqsd0c76g0`）
  - `OpenAI.CodexPrimaryRuntime.v26-1123-915-0` 26.1123.915.0（Developer 来源，IsFramework=True，后缀 `_x64__3k8sg7r9htsxt`）
  - 两者均安装于唯一 Appx 卷（C）。
- 字节复测：`%ProgramFiles%\WindowsApps` 受 ACL 保护，非管理员 robocopy /L 探测被拒（validation log #7）；任务 STOP 条件禁止 UAC/提权 → 体积**不更新**，维持基线（main ≈1,743.7 MiB、runtime ≈1,090.0 MiB、package data ≈713.0 MiB），标注为 UNKNOWN（AC-8）。

## 4. 活动性与所有权证据（AC-6 前证 / AC-2）

- Doubao 进程 22 个，最早启动 2026-11-28 01:46（机器本地）——数据目录持续被占用，整目录搬迁需全停窗口。
- 命令行复核（引号感知重提）：仅 1 个进程（PID 55392）带 `--user-data-dir="<LOCALAPPDATA>\Doubao\User Data" /prefetch:4`，其余 21 个无该开关。该开关为 Chromium 标准内部实参、由豆包自身以**默认路径**调用，不构成"用户可配置数据目录"的官方证据。
- 全部 22 个进程映像均指向 E 盘安装目录（基线结论不变），数据却写入 C 盘默认路径。
- C 空闲漂移 9.71 → 10.39 GB，属正常活动，非本轮操作所致。

## 5. 证明 / 推断 / 未定（AC-8）

- PROVEN：唯一 Appx 卷；F=NTFS 固定盘；豆包默认数据路径与活跃度；log 区 ~30h +415.7 MiB 的滚动写入；WindowsApps ACL（非提权不可测）。
- INFERRED：上表 per-area 分类（regenerable / archivable / undecidable）。
- UNKNOWN：MSIX 字节级复测；豆包官方 data-dir 重定向能力（AC-2，见报告 §4）；时钟偏移混用的根因（validation log #11，不影响相对新度结论）。
