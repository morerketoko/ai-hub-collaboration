# AI-Hub

个人多 AI 协作体系的共享资产中心。位置固定：`F:\AI-Hub`。

设计前提：三端（豆包工作 / DSH / Codex）各有原生运行目录，**不合并**；这里只放可迁移、可审核、可复用的长期资产。任何端都可以读这里，但不许把运行态塞进来。

## 快速导航

| 想知道 | 看这里 |
|---|---|
| 三端有什么资产、路径、SHA | `reports\ASSET_MANIFEST.json` |
| 某个技能为什么在/不在 | `reports\SKILLS_COMPATIBILITY.md` + `skills\_registry.json` |
| MCP 怎么接、哪些接不了 | `reports\MCP_COMPATIBILITY.md` + `mcp\servers.json` |
| AI 该记住什么 | `memory\INDEX.md`（只读需要的 1–2 篇） |
| 上下游怎么交接 | `protocols\EXECUTION_PROTOCOL.md` |
| 这个架子为什么这么搭 | `reports\SHARED_ARCHITECTURE.md` |
| 出问题怎么退回去 | `reports\ROLLBACK.md` |
| 本轮到底跑通了什么 | `reports\ACCEPTANCE_TEST_REPORT.md` |
| 给上游的汇报 | `reports\UPSTREAM_REPORT.md` |

## 目录

```
F:\AI-Hub\
├── skills\          主副本：shared(9) / adapted(11) / platform(1 存档)
├── memory\          索引 + 8 分册 + 2 项目页
├── mcp\             服务登记（无凭据）
├── protocols\       交接协议
├── scripts\         清单 / 同步 / 检索 / 入库
├── adapters\        各端环境差异
├── manifests\       哈希、同步备份、漂移记录
├── reports\         9 份交付报告
├── test-workspace\  独立测试库（不碰真实库）
├── backups\
└── logs\
```

## 常用命令

```powershell
# 重建资产清单（只读扫描，安全）
pwsh F:\AI-Hub\scripts\New-AssetManifest.ps1

# 检查主副本与源端是否漂移
pwsh F:\AI-Hub\scripts\Sync-Skills.ps1 -Check

# 预演向豆包分发（不动文件）
pwsh F:\AI-Hub\scripts\Sync-Skills.ps1 -Target doubao

# 库里有没有写过（只读）
pwsh F:\AI-Hub\scripts\Search-Vault.ps1 -Vault E:\ob -Query "关键词"

# 入库一篇（自动查重 + YAML 校验）
pwsh F:\AI-Hub\scripts\New-CompassNote.ps1 -Vault E:\ob -Title "标题" -Category "01 盒子" -BodyFile <md路径> -Tags "标签1","标签2" -Source "https://..."
```

## 三条不可越的线

1. **不写真实库做测试**——测试只用 `test-workspace\vault-test`。
2. **不动身份目录**——不迁移、不复制 `auth.json`、`.credentials.yaml`、会话 sqlite、Cookie。
3. **不覆盖既有资产**——分发只增不改；同名一律跳过，冲突停下报告。

## 状态

Phase 1 已实施（2026-11-28）：21 技能主副本、9 记忆分册、4 脚本、15 项验收（PASS 12 / PARTIAL 1 / BLOCKED 1）。
待用户裁定：`E:\ob` 与 `E:\ob仓库` 谁是主库。
