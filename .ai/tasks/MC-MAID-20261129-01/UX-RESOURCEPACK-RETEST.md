# UX-RESOURCEPACK-RETEST — TEST 实例资源包与 P0 功能复验

- 项目/任务：`MC-MAID-20261129-01` 后续轮次
- 执行端：豆包
- 固定基线：`c14935b41dc7b94149bad8c67190a7eaa835a21e`
- 授权：`SANDBOX_WRITE`，仅限现有 UX 测试实例 `TEST`
- 同步：`CHECKPOINT`，只允许提交本任务目录的脱敏文本/证据索引
- 模式：A/B 小范围复验，不扩展成全包重建

## 1. 目标

在 TEST 实例内真正启用 CozyUI+ 本体、ysnEX 叠层和中文资源包，实际复验 UI、Double Hotbar、Quick Skin 与 Complementary 光影。解决“资源包文件存在但从未加载”的问题，并留下可复核证据。

## 2. 已知事实

依据 `UX-STATE-CHECK-REPORT.md`：
- TEST：NeoForge 21.1.267 / MC 1.21.1，78 个顶层 JAR，禁用目录 0。
- TARGET：31 个顶层 JAR，资源包与光影目录为空；不得修改。
- TEST 的 CozyUI+ 本体、ysnEX v1.0a、L10nMods 文件存在，报告称 pack.mcmeta 均兼容 1.21.1。
- TEST 当前 `options.txt` 的 `resourcePacks:[]`；全部已查启动日志无 `file/` 资源包，CozyUI 关键词 0 命中。
- TEST 的 BSL 已实际生效；Complementary 只确认文件存在，尚未切换。
- Double Hotbar 与 Quick Skin 的功能证据不足，需补测。
- 上一轮 CozyUI 已实测通过结论已撤回，不得引用旧截图/摘要作为本轮通过证据。

## 3. 执行范围

允许：
- 在启动 TEST 前备份 TEST 当前 `options.txt` 与相关 UI/Quick Skin/Iris 配置，记录 SHA-256。
- 启动 TEST 客户端，进入游戏设置，通过游戏 UI 选择并启用资源包，按以下优先级由低到高：
  1. CozyUI+_v1.10（底层）
  2. CozyUI+_ysnEX_v1.0a（叠加层）
  3. L10nMods-zhCN（中文资源）
- 通过游戏 UI 应用设置；退出并重启 TEST，检查设置是否持久化。
- 在现有 `UX测试世界`（仅 TEST）检查背包、箱子、女仆 GUI 与双排快捷栏是否正常。
- 测试 Double Hotbar 两排显示与行切换；测试 Quick Skin 自定义皮肤选择、实际角色显示与重启后保留。
- 在 TEST 内切换 BSL 与 Complementary 各做一次渲染 A/B；若 Complementary 有崩溃/白屏/严重性能问题，立即切回已验证 BSL。
- 保存本机截图、日志片段、options 相关字段与文件哈希；向 GitHub 只同步脱敏的测试摘要、文件名/哈希、结果，不上传皮肤或私人设置。
- 如游戏 UI 中资源包标为不兼容或应用后报错，停止继续叠层尝试，记录确切提示与日志。

## 4. 严格禁止

- 不得改动 TARGET、SRC、REF、原始 Fabric 实例、主存档、任何备份。
- 不得改动 NEXT-ROUND-03 restore-test、重建数据包或正式世界。
- 不得移动/删除/替换任何 Mod JAR，不增删 Mod，不升级 NeoForge/Minecraft/Java，不重跑整包构建。
- 不得用脚本直接编辑 `options.txt` 的 resourcePacks 字段；必须由游戏 UI 启用和保存。
- 不得复制 TEST 的 options/config 或 Mod 到 TARGET。
- 不得启动原主存档、迁移世界或执行 datapack。
- 不得把皮肤、账号映射、令牌、私人路径、完整 options.txt、原始日志或私人截图上传仓库。

## 5. 执行步骤

1. 确认 TEST 的启动 BAT 与 args.txt 的 `--gameDir`，再次确认 gameDir 指向 TEST；不确定则停止。
2. 备份 TEST 的 `options.txt`、Quick Skin 配置、`iris.properties`，记录 SHA-256；检查三个资源包 ZIP 存在且哈希与上一轮一致。
3. 启动 TEST；打开选项 → 资源包。启用 CozyUI+ 本体、ysnEX、L10nMods，确认游戏 UI 中显示的优先级正确，应用更改。
4. 先在主菜单检查主题；进入现有 UX测试世界，检查背包、箱子、女仆 GUI、Double Hotbar 显示与切换。
5. 在 Quick Skin 界面选择一个已有本地皮肤，进入世界检查角色外观；退出到标题再进一次，确认选择持续。不要上传或公开皮肤。
6. 记录启用资源包后的 `options.txt` 摘要；关闭并重启 TEST，再检查资源包是否仍在列表且已加载。
7. 查 `latest.log` 中 `Reloading ResourceManager` 是否包含对应 `file/` 包，资源包名称/顺序是否正确；检查有无资源包加载错误。
8. 切换 Complementary，观察主世界渲染；若异常立即恢复 BSL，并记录异常。不要改动 shaderpack 文件。
9. 退出游戏并备份复验后配置，报告变更前后哈希、截图索引和日志摘录。资源包 UI 若通过则标 PASS；只有文件存在不能 PASS。

## 6. 停止条件

- TEST 的 gameDir 不能被明确确认：停止。
- 游戏 UI 无法接管：停止，交付最短人工点击指引，不要退回脚本编辑 options。
- 资源包提示不兼容、崩溃或出现严重渲染问题：回退 TEST 备份/禁用刚启用的包，仅限 TEST。
- 发现任何 TEST 与正式实例/存档共享可写目录：停止。
- 任何步骤需要改动 TEST 以外目录、Mod JAR 或世界重建数据：停止并回报。

## 7. 验收

| ID | 验收项 | PASS 标准 |
|---|---|---|
| UXR-1 | 资源包实际加载 | 日志出现 CozyUI+/ysnEX/L10nMods 对应 `file/` 条目，options 已保存 |
| UXR-2 | CozyUI 视觉 | 主菜单、背包实际显示预期主题 |
| UXR-3 | GUI 兼容 | 箱子、女仆 GUI 与双排栏无明显遮挡/缺图 |
| UXR-4 | Double Hotbar | 两排显示、行切换实际工作 |
| UXR-5 | Quick Skin | 本地皮肤可选、角色实际显示、重启选择持久 |
| UXR-6 | Complementary | A/B 实测；若不兼容可标 PARTIAL，BSL 作为回退通过 |
| UXR-7 | 持久化 | 退出重启 TEST 后资源包仍启用 |
| UXR-8 | 隔离与安全 | 仅 TEST 有变更；TARGET/SRC/REF/主存档/备份/restore-test 无写入 |
| UXR-9 | 证据 | 脱敏报告、哈希、截图索引、日志摘录、回滚说明齐全 |

未执行标 UNKNOWN；只看到文件标记 PASS；启动加载与功能实测分开记录。

## 8. 交付

新增 `UX-RESOURCEPACK-RETEST-REPORT.md`，更新 `STATE.md` 与 `EVIDENCE-INDEX.md`。报告必须明确：本轮实际改动了 TEST 的哪些文件、备份位置与哈希、启动/测试结果、资源包加载证据、UI 截图索引、未通过项、是否回滚。同步前检查敏感信息。不要写入任务目录以外文件，不修改 main、不强推、不合并。
