# 回滚手册（ROLLBACK）

本轮所有改动都是**可逆的文件级增量**，没有注册表、服务、端口、依赖变更。

## 1. 总览：本轮改了哪些地方

| # | 位置 | 动作 | 可逆性 |
|---|---|---|---|
| 1 | `F:\AI-Hub\` | 新建目录与文件 | 直接删目录 |
| 2 | 豆包 `.user_skills\` 下 9 个技能目录 | 新增（原 4 个未动） | 按清单删除 9 个目录 |
| 3 | `F:\AI-Hub\test-workspace\vault-test\` | 测试笔记 | 随 AI-Hub 一起删 |
| 4 | `F:\AI-Hub\manifests\sync-backup-doubao-20261128-004308.json` | 回滚凭据 | 保留 |
| 5 | `%USERPROFILE%\.codex\config.toml` 的 `[mcp_servers.enquire]` | 改 `--vault` 与 `--index-file` 指向主库 `E:\ob` | 有备份，改回两行即可 |
| 6 | 豆包 `.user_skills\video-note-exporter` | 删除重装（补 YAML 分隔符） | 删除即可 |

**未改动**：DSH 任何文件、`E:\ob`、`E:\ob仓库`、任何凭据、任何系统配置、任何开机项、Codex 除 enquire 外的配置。
Codex 的配置改动有独立备份：`F:\AI-Hub\backups\codex-config.toml.20261128-004818.bak`（10,781 B，改前原件）。

## 2. 回滚豆包技能（最可能需要的一项）

本轮新增的 9 个：

```
find-skills
frontend-design
github-checkpoint-sync
humanizer-zh
jiaozimianshi-jiaoan
json-canvas
obsidian-bases
obsidian-markdown
video-note-exporter
```

执行：

```powershell
$dest = '%DOUBAO_DATA%\.doubao\agent_mode\workspace\.user_skills'
$added = @('find-skills','frontend-design','github-checkpoint-sync','humanizer-zh',
           'jiaozimianshi-jiaoan','json-canvas','obsidian-bases','obsidian-markdown','video-note-exporter')
foreach ($n in $added) { Remove-Item (Join-Path $dest $n) -Recurse -Force -ErrorAction SilentlyContinue }
Get-ChildItem $dest -Directory | Select-Object -ExpandProperty Name   # 应剩 4 个
```

回滚后需重开会话，技能清单才会刷新。

原 4 个（`ebook-to-obsidian`、`podcast-ielts-critique`、`textbook-annotation`、`video-to-srt`）**始终未被触碰**，无需恢复。

## 3. 回滚技能分发（若日后执行过 `-Apply`）

```powershell
$b = Get-Content 'F:\AI-Hub\manifests\sync-backup-<target>-<stamp>.json' -Raw | ConvertFrom-Json
foreach ($p in $b.added) { Remove-Item $p -Recurse -Force }
```

备份 JSON 里 `added` 是本次真正新增的路径，`skipped` 是被跳过的既有路径——只删 `added`，不要动 `skipped`。

## 3.5 回滚 Codex 的 enquire 指向（若检索又变回旧库）

两种方式，任选其一。

**方式 A：恢复整份配置（最稳）**

```powershell
Copy-Item 'F:\AI-Hub\backups\codex-config.toml.20261128-004818.bak' '%USERPROFILE%\.codex\config.toml' -Force
```
恢复后需重启 Codex 客户端生效。

**方式 B：只改回两行**

```toml
args = ["serve", "--vault", "E:/ob仓库", "--persistent-index", "--index-file", "F:/enquire-mcp/149cc2c6d52e.fts5.db", "--tokenize", "trigram"]
```

注意：旧索引文件 `149cc2c6d52e.fts5.db` 一直保留未删，所以方式 B 无需重建索引。

改完自检：

```powershell
%USERPROFILE%\AppData\Local\Programs\Python\Python312\python.exe -c "import tomllib;d=tomllib.load(open(r'%USERPROFILE%\.codex\config.toml','rb'));print(list(d['mcp_servers'].keys()))"
# 期望 ['node_repl', 'notebooklm', 'enquire', 'chatcut']
```

## 4. 回滚 AI-Hub 整目录

```powershell
# 先确认没有别的任务在用
Remove-Item 'F:\AI-Hub' -Recurse -Force
```

删除前建议先 `Compress-Archive -Path 'F:\AI-Hub' -DestinationPath 'F:\AI-Hub-backup-20261128.zip'` 留档。

## 5. 不需要回滚的部分（有意保留）

- `reports\ASSET_MANIFEST.json`：只读扫描结果，不含敏感内容。
- 技能主副本：即使不启用也不影响任何端，因为分发是显式动作。
- 测试库：独立目录，不在 Obsidian 的库列表里，不会被误打开。

## 6. 如果出现异常，先查这几处

| 症状 | 排查 |
|---|---|
| 豆包会话里看不到新技能 | 未重开会话；或目录层级多套了一层（应为 `...\.user_skills\obsidian-markdown\SKILL.md`） |
| 技能报"找不到脚本" | 检查是否误删了技能内的 `scripts\` 子目录 |
| DSH/Codex 行为异常 | 本轮未改其文件，问题应与此无关；对比 `ASSET_MANIFEST.json` 中的 SHA 确认未被改动 |
| Obsidian 里笔记消失 | 本轮未写真实库；检查同步插件（remotely-save）状态，不要执行任何"恢复"脚本 |
