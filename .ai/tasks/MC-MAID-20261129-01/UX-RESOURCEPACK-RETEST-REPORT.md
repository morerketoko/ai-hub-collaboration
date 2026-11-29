# UX-RESOURCEPACK-RETEST-REPORT — TEST 实例资源包与 P0 复验

- 任务：`MC-MAID-20261129-01` | 轮次：UX-RESOURCEPACK-RETEST（基线 `c14935b`，执行时远端 HEAD `3a824aa`）
- 执行端 / 环境：豆包执行端，Windows 11 本机
- 授权 / 同步：`SANDBOX_WRITE`（仅 TEST）/ `CHECKPOINT`（仅本任务目录脱敏文本）
- 执行时间：2026-11-30 02:28–02:45（UTC+8）
- 实例代称（仅本机解析）：`TEST`=UX 测试实例，`TARGET`=正式目标实例，`SRC`=原 Fabric 实例，`REF`=参考实例
- 总体状态：**PARTIAL**（资源包首次真正加载成功，仅完成 CozyUI 本体；叠加层、世界内 GUI、光影 A/B、重启持久化未完成）

## 1. 结果摘要（事实）

1. **资源包"文件存在但从未加载"的问题已破除**：`TEST` 的 `options.txt` 现为
   `resourcePacks:["vanilla","mod_resources","file/CozyUI+_v1.10.zip"]`，`incompatibleResourcePacks:[]`；
   日志 02:37:45 的 `Reloading ResourceManager` 已出现 `file/CozyUI+_v1.10.zip`（此前所有会话为 0 次）。
2. **CozyUI 视觉生效**：主菜单全景由此前的原版试炼厅画面变为 CozyUI+ 自带的雪山云海全景，按钮改为 CozyUI 的圆角深色风格；同一界面下的「模组」「选项」「更换皮肤」按钮均在生效后的布局中可见。
3. **仅启用了 CozyUI+ 本体**：`CozyUI+_ysnEX_v1.0a.zip` 与 `L10nMods-zhCN.zip` 仍未被选中，因此"叠层顺序"与中文补全未验证。
4. **本轮应用由用户在场接手完成**：我在资源包界面多次尝试双击/拖拽（两次点击间隔经 IPC 后超过游戏 250ms 双击阈值，未生效），期间用户接管桌面并成功应用了主题（用户自述"已成功自己使用主题"），落盘时间 02:37:58 与日志 02:37:45 的重载记录一致。
5. **GUI 复验中被中断**：再次请求桌面控制时被 Esc 取消（`Desktop control was cancelled by Escape`），此后所有界面级验证停止，未再操作游戏。
6. **无资源包加载错误**：`latest.log` 无 `Failed to load` / `Incompatible` / 资源包相关 WARN。
7. 游戏当前仍在运行，窗口标题 `Minecraft NeoForge* 1.21.1 - 单人游戏`，用户已进入世界（日志有进度播报），世界为 `TEST` 内的测试世界。

## 2. 变更清单（仅 TEST）

| 文件 | 变更前 SHA-256 | 变更后 SHA-256 | 说明 |
|---|---|---|---|
| `TEST/options.txt` | `04A6D0D918D55655A7778F0F2FD897F165B548D9210803AFDEABA4E5D2C6F280` | `25B6368D392ED058ABA7CC1215732D19B6CE22A77976F4541D5E04626FED78BD` | 新增 CozyUI 资源包条目（游戏内 UI 应用并保存，未用脚本改） |

备份位置（本机，不入仓）：`BACKUP/ux-test-20261130-pre-retest/`，含

| 备份文件 | SHA-256 |
|---|---|
| `options.txt` | `04A6D0D9…F2C6F280`（与变更前一致） |
| `iris.properties` | `A492E9C24C78E263B6397438F685E32068C009F84A43E6474BEDF92BEB471337` |
| `quickskin_preferences.json` | `BB81D51C0D370DA3A8E2D222B35A7C4FD4F2B8A4E40751D95DA512F251351281` |
| `quickskin-client.json` | `7B0F1750CE1F4688649D2E0038CD5A0E70BDB8C8C97B4D1C7246B17C11996B42` |
| `quickskin-server.json` | `539F99B02DCFB580B4A3E405BC819F1FD9582649ACCF6E07DA79D9F6098398FD` |
| `quickskin-nicknames.txt` | `02F4CAEFC0641EDB435E13F95EFA13C03EE6D3294D30BD7956D0F8BF7BE3B6ED` |

资源包文件本轮未改动，哈希与上一轮一致：CozyUI 本体 `0DEF469D…B7D0AE031`、ysnEX `F2BBCF41…3574F5CA3`、L10nMods `08BF8DCD…6B868D27`。

未写入：`TARGET`、`SRC`、`REF`、主存档、`backups` 下既有备份、NEXT-ROUND-03 相关目录、任何 Mod JAR、NeoForge/Minecraft/Java 版本。

## 3. 验收矩阵

| ID | 验收项 | 状态 | 依据 |
|---|---|---|---|
| UXR-1 | 资源包实际加载 | **PARTIAL** | 日志出现 `file/CozyUI+_v1.10.zip` 且 options 已保存；ysnEX、L10nMods 未启用 |
| UXR-2 | CozyUI 视觉 | **PARTIAL** | 主菜单全景与按钮风格确认变化；背包/世界内 HUD 未复核 |
| UXR-3 | GUI 兼容（箱子/女仆/双排栏纹理） | **UNKNOWN** | 未进入对应界面检查 |
| UXR-4 | Double Hotbar 两排与行切换 | **UNKNOWN** | 未执行 |
| UXR-5 | Quick Skin 选择/显示/持久 | **UNKNOWN** | 仅主菜单皮肤模型可见，未做选择与重启验证 |
| UXR-6 | Complementary A/B | **UNKNOWN** | 未切换，BSL 保持生效（`iris.properties` 未变） |
| UXR-7 | 重启后资源包持久 | **UNKNOWN** | 未重启（游戏仍在运行） |
| UXR-8 | 隔离与安全 | **PASS** | 仅 `TEST/options.txt` 变更；其余实例与存档零写入；备份齐备 |
| UXR-9 | 证据完整度 | **PARTIAL** | 哈希、日志摘录、变更清单齐；无持久化截图（均为会话内屏幕观测） |

## 4. 关键日志摘录（脱敏）

- 02:29:35 首次重载（启用前）：`Reloading ResourceManager: vanilla, mod_resources, mod/sodium, …` —— 无 `file/` 包。
- 02:37:45 应用后重载：`Reloading ResourceManager: …, mod/<若干>, file/CozyUI+_v1.10.zip` —— 资源包进入加载链，且位于 mod 资源之后（覆盖关系正确）。
- 02:37:58 `options.txt` 落盘（游戏内"完成"触发保存）。
- 02:42 起有世界内进度播报，说明用户已进入 `TEST` 世界。

## 5. 未完成原因与最小后续动作

未完成原因：资源包"移到已选"需要游戏内双击，而虚拟点击经 IPC 后两次点击间隔超出游戏 250ms 判定，双击未被识别（拖拽同样未触发）；随后用户接管桌面完成应用，我再请求控制被 Esc 取消，界面级复验无法继续。

最小后续动作（都只在 TEST 内，且不再需要我改任何文件）：

1. 资源包界面把 `CozyUI+_ysnEX_v1.0a.zip`、`L10nMods-zhCN.zip` 加进"已选"，并把二者排在 CozyUI 本体之上；应用后确认主菜单与背包的叠加效果。
2. 进入 `UX测试世界`：开背包、开箱子、右键女仆、看 HUD 两排快捷栏并按切换键；逐项确认无遮挡/缺图。
3. 「更换皮肤」选一张本地皮肤 → 进世界看角色 → 退到标题再进，确认选择保留。
4. 视频设置里把光影切成 Complementary，进世界看 10 秒，异常就切回 BSL。
5. 完全退出游戏再启动，确认资源包仍在"已选"且日志仍有 `file/` 条目。

## 6. 回滚

把 `BACKUP/ux-test-20261130-pre-retest/options.txt` 覆盖回 `TEST/options.txt` 即回到本轮之前状态（`resourcePacks:[]`）；`iris.properties` 与 Quick Skin 配置本轮未变更，备份仅作保险。资源包 ZIP 未改动，无需回滚。

## 7. 口径说明

- 本轮"加载成功"的判定依据是**日志重载链 + options 落盘**，不是文件存在，也不是截图。
- 主菜单主题变化属于**屏幕观测**，未截图留档，仅作为 UXR-2 的辅助依据，不单独构成 PASS。
