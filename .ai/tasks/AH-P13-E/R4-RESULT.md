---
task_id: AH-P13-E
round: R4
executor: doubao
result: PARTIAL
review_sha: 535250ea30887c77fadbef0c9b329c360ad4f1bd
start_sha: 93119df28c8a20d6dbe857c96a3eec80a0298152
generated_at: "2026-11-29T20:45:00+08:00"
---

# AH-P13-E · R4 只读复核与 Codex++ 主题备份诊断

## 1. 结论

R4 只做只读核查，未修改 F 配置、权限、数据库、备份或 Codex++ 数据，未读取凭据正文或会话正文。

- F 仍是当前活跃 Codex Home，C 侧自 R3 审计结束后无业务文件写入。
- F 权限保持 R3 加固结果：无 `Users`、`Authenticated Users`、`RESTRICTED`、`Everyone` 命中；`CodexSandboxUsers` 仅只读；secrets 显式拒绝保留。
- F 数据库 102 条线程的 `rollout_path` 全部指向 F，0 条指向 C；仍有 3 条历史空引用，未清理。
- Codex++ 的 `Dream Skin theme backup belongs to a different config.toml` 已定位到 Codex++ 2.9.0 内置 Dream Skin 模块（`dream_skin.rs`），属于主题备份与 `config.toml` 身份绑定的保护性拒绝。
- 该错误与迁移后的 Home/配置路径变化高度相关，但未达到 100% 证实：当前 C/F Home、Codex++ 数据目录均未找到 `dream-skin-base-theme-backup.json`，无法读取备份内记录的旧配置身份做逐字比对。

因此 R4 为 **PARTIAL**：核查完成，故障机制明确，但根因的最终证实与修复仍需一次受控的 Codex++ 主题重应用或备份文件定位。

## 2. 当前 Home 与写入面

| 项 | 观测 |
|---|---|
| 用户级 `CODEX_HOME` | F Codex Home（脱敏 `F-CODEX-HOME`） |
| 机器级 `CODEX_HOME` | 未设置 |
| 当前 Codex 进程 | DSH 所属 `codex` 子进程仍在运行；Codex++ 已退出 |
| F 近期写入 | `logs_2.sqlite` 等持续更新，属 DSH 运行日志 |
| C 自 20:22 起业务写入 | 0；会话、SQLite、WAL、锁文件均无新增 |
| C 审计副作用 | 本轮未打开 C 数据库，无新增 `-shm` 触碰 |

C 仍保留为回滚备份，未删除、未覆盖、未回灌。R3 已记录的 C 原会话一次追加仍保留，未在本轮撤销。

## 3. F 权限复核

- F Codex 根：`AreAccessRulesProtected=True`，所有者未变。
- 当前用户、`SYSTEM`、`Administrators` 保留完全控制；`CodexSandboxUsers` 为只读。
- 递归 `icacls /T` 扫描 144,553 行，`BUILTIN\Users`、`Authenticated Users`、`RESTRICTED`、`Everyone` 命中 0。
- `.sandbox-secrets` 对 `CodexSandboxUsers` 的显式拒绝保留。
- `auth.json` 仅继承当前用户、`SYSTEM`、`Administrators` 完全控制与 `CodexSandboxUsers` 只读，无宽泛主体；未读取正文、未改 ACL。
- 未发现需要立即回滚的权限放宽；未做任何 ACL 修改。

## 4. 数据库路径复核

- `state_5.sqlite` 线程总数 102。
- `rollout_path` 指向 C Home：0。
- `rollout_path` 指向 F Home：102。
- 3 条历史记录仍无对应 rollout 文件（与 R3 相同），保留为空引用，未删除、未伪造。
- 未执行写事务、未 VACUUM、未重建索引。

## 5. Codex++ 主题备份错误诊断

### 5.1 错误来源

- Codex++ 版本：2.9.0。
- 在 Codex++ 二进制中定位到原始字符串：
  - `Dream Skin theme backup belongs to a different config.toml`
  - `unsupported Dream Skin backup schema`
  - `serialized Dream Skin backup value is missing`
  - `dream-skin-base-theme-backup.json`
  - `[desktop] must be a regular TOML table`
- 字符串所属模块为 `crates/codex-plus-core/src/dream_skin.rs`，属 Codex++ 内置 Dream Skin 主题功能，不是 Codex CLI、认证或迁移复制错误。

### 5.2 触发机制

该错误是保护性拒绝：Dream Skin 在恢复基础主题前，会校验备份所属的 `config.toml` 身份；当备份记录的身份与当前 `config.toml` 不一致时停止恢复，避免把旧主题写入另一个配置。

迁移把活跃 Home 从 C 切到 F，并改了 6 处路径引用与默认沙箱；`config.toml` 的路径/内容身份随之变化。旧备份仍按 C 时期身份校验，因此报“belongs to a different config.toml”。

### 5.3 支持与反证

支持迁移相关的证据：

- 错误字符串明确指向 `config.toml` 身份，不是主题色值损坏。
- C/F 的 `[desktop]`、`[desktop.appearanceLightChromeTheme]` 及其字体、语义色块逐行相同；主题数据本身没有丢失。
- F `config.toml` 的 `[desktop]` 可被 TOML 解析为普通表，排除 `[desktop] must be a regular TOML table` 这一分支。
- 迁移后配置内有 0 处指向 C `.codex` 的引用，说明不是仍读旧配置路径，而是“备份记录的旧身份”与“当前新身份”不一致。

未能 100% 证实的缺口：

- 在 C Home、F Home、Codex++ Roaming/Local 数据目录、Temp、Documents、Downloads、Desktop 均未找到 `dream-skin-base-theme-backup.json`。
- 未读取 Codex++ 的 LevelDB/私有状态，无法取出备份中保存的旧 `config.toml` 路径或哈希做逐字比对。
- 因此只能确认“机制吻合、迁移路径变化可直接触发”，不能宣称“已看到备份原文并证实其记录的是 C 路径”。

### 5.4 影响范围

- 该错误只影响 Codex++ 的 Dream Skin 主题恢复，不影响 Codex CLI 启动、认证、会话读写或 F Home 的单活。
- 当前 Codex++ 已退出；未为复现该提示反复启动桌面入口。
- 未修改 `config.toml`、未删除或重命名任何主题备份、未改 Codex++ 代码。

## 6. 最小可逆处置建议（未执行，待批准）

1. 先在 Codex++ 界面内打开 Dream Skin 设置，执行“停用/清除当前主题备份”或“重新应用当前主题”，让 Codex++ 按 F `config.toml` 重新生成 `dream-skin-base-theme-backup.json`；不改 Codex 配置正文。
2. 若界面无法进入，先只读定位备份文件；确认后将其重命名为 `.stale-<时间戳>.json` 保留，不删除，再让 Codex++ 重建。Codex++ 自身包含 `.stale-` 备份路径逻辑，说明这是受支持的恢复路径。
3. 操作前备份 F `config.toml` 与 Codex++ 主题数据目录；不备份认证文件，不上传私人主题图。
4. 若重新应用后仍报同一错误，停止并保留备份文件，提交 Codex++ 上游排查，不继续改配置。

## 7. 与迁移遗留的关系

- 已证实：错误来自 Codex++ 内置 Dream Skin 的 `config.toml` 身份保护；迁移后配置路径/内容发生变化是可直接触发该保护的条件。
- 未证实：备份文件当前不在已知目录，无法证明其内部记录的旧身份就是 C Home；也不能排除备份在迁移前已过期或被清理。
- 结论口径：**高度相关，机制已定位；根因未完成逐字证实，修复未执行。**

## 8. 本轮未做

- 未修改 ACL、配置、数据库、注册表、Codex++ 数据或主题备份。
- 未启动 Codex++ 复现、未测试桌面入口、未登录、未读取凭据或会话正文。
- 未清理 3 条历史空引用，未清理 53 份认证观察副本。
- 未做完整停机，未强杀任何进程。

## 9. 后续

- 若用户批准第 6 节方案，可在一次受控 Codex++ 启动中完成主题备份重建，并记录前后文件差异与回滚。
- 若不批准，保持现状：CLI/DSH 写入 F 正常，Codex++ 仅 Dream Skin 主题恢复受限。
- 本报告不自我验收，最终由上游独立判定。
