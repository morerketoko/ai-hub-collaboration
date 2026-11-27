# KA-DLV-01 执行报告（公开脱敏版）

执行端：doubao｜协议：`COLLAB_PROTOCOL_v1.2`｜`sync_mode: CHECKPOINT`
公开基线：`e63ff185dcf3d8022c97e4a370170a233431ac31`｜私有基线：`bb97a9c7713d8e066850b40d480418e3425183fe`

## 1. 结论

按"先复审、再隔离实现、只交付不启用"执行完毕。私有仓新增 `task/KA-DLV-01`（`9c9a4e07321cab4b3e521e8813b69cd52d06be7d`，远端已回读一致），内含分级策略、增量索引/检索、单篇事件交付、补偿模拟、47 项隔离测试与 5 份设计文档。

- 既有 Atlas 1.0 安全测试复跑：14/14 PASS（`selftest_sync.py` 未修改）。
- 新实现隔离套件：47/47 PASS，exit 0。
- 真实 Vault：只读盘点（20706 文件），源库 HEAD 与 `git status` 前后一致。
- 未注册计划任务、未改生产 Skill、未推原库历史、未合并 main、未改可见性、未强推。
- 结果：**PASS**（AC-04、AC-05 各含 1 项"仅隔离模拟"边界，见 §4）。

## 2. 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-01 | 现有 Skill/脚本/Atlas 1.0/R1 复审，固定版本与实际证据 | PASS | `atlas_sync.py` blob `97046fe…`、`verify_export.py` blob `758b846…`、`selftest_sync.py` blob `2acda7a…`；既有自测 14/14 PASS；静态确认 3 处缺陷（见 §5） |
| AC-02 | 完整目录隐私分级、非敏感白名单、未知默认拒绝 | PASS | 47 项中 8 项（未知目录/日记/状态快照/扩展名降级/路径穿越/未知扩展名/计数覆盖/脱敏投影）全 PASS |
| AC-03 | 正文、链接、标签、属性、资源索引与来源哈希可检索 | PASS | 13 项：索引构建、凭据隔离、标签/属性、双链/反链/未解析、哈希一致、Canvas 结构、附件元数据、旧索引兼容、幂等、按标签/标题检索、verify PASS |
| AC-04 | 视频笔记完成事件自动触发单向交付，独立新会话验证 | PASS（含边界） | 完成事件 → 精确提交 → `LOCAL_ONLY`/`DELIVERED`；未变化 `SKIPPED_UNCHANGED` 零提交；文件未稳定 `PENDING_SYNC` 入队。真实新会话 hook 未启用（§4 U1） |
| AC-05 | 15 分钟补偿隔离验证：单实例、失败补偿、离线恢复、零提交 | PASS（含边界） | 9 项：锁互斥/活锁不按年龄解除/离线 OFFLINE→RECOVERED/源消失退避重试/无变化 NO_CHANGE/日志轮转/拒绝注册生产任务 |
| AC-06 | 源只读、历史与路径门禁、私有仓身份、精确暂存 | PASS | 未授权 push URL 拒绝（`E_PUSH_URL_UNAUTHORIZED`）、禁推 main（`E_BRANCH_FORBIDDEN`）、base..HEAD 全量历史扫描、暂存 blob 扫描、仅白名单路径入 commit |
| AC-07 | 并发、文件变化、删除/重命名、凭据与敏感路径负面测试 | PASS | 凭据笔记 BLOCKED 无提交、规范不达标 BLOCKED、敏感目录拒绝、并发写至少一方拦截、默认保留派生副本/显式才删 |
| AC-08 | 隔离端到端与远端固定 SHA 回读，旧索引与旧交付可读 | PASS | 端到端 `DELIVERED`，`ls-remote` 与本地 SHA 一致，远端 blob 与本地同哈希；`videos.json` 旧条目与新索引快照共存 |
| AC-09 | 生产启用审批清单、回滚、维护方案 | PASS | 私有仓 `docs/ka-dlv/`：审批清单（A1–A7 + 8 项门禁 + 计划任务草案）、回滚方案、检索入口契约、隐私分级提案含 AGENTS diff、hook 最小 diff 提案 |

## 3. 交付物（私有仓 `task/KA-DLV-01` @ `9c9a4e0`）

| 路径 | 说明 |
|---|---|
| `scripts/ka_dlv.py` | 子命令 inventory / index / query / deliver / compensate / verify |
| `config/ka-dlv-policy.json` | `default: deny` 分层策略、排除名/glob、扩展名与体积上限 |
| `tests/test_ka_dlv_01.py` | 47 项隔离套件（合成 Vault + 临时仓 + 本地裸远端） |
| `docs/ka-dlv/privacy-classification.md` | 分级提案 + 待确认项 + AGENTS 修订 diff |
| `docs/ka-dlv/retrieval.md` | 单一检索入口与索引契约 |
| `docs/ka-dlv/production-enablement-checklist.md` | 审批清单、启用门禁、计划任务草案、停止条件 |
| `docs/ka-dlv/rollback.md` | 回滚路径、验证命令、留痕要求 |
| `docs/ka-dlv/video-note-hook-proposal.md` | Skill hook 最小 diff（不替换生产 Skill） |

固定链接：`https://github.com/morerketoko/knowledge-atlas/blob/9c9a4e07321cab4b3e521e8813b69cd52d06be7d/scripts/ka_dlv.py`

## 4. 边界与未覆盖

| 项 | 状态 | 说明 |
|---|---|---|
| U1 真实新会话 Skill 完成事件 | PARTIAL | 生产 hook 未启用，按等价调用路径验证；批准 A4 后真机复验 |
| U2 15 分钟计划任务 | 仅模拟 | 单实例/退避/离线/日志轮转均在 `--simulate` 下验证，未注册系统任务 |
| U3 真实全量导出 | 未执行 | 仅只读盘点与分类计数，正文未批量推送 |
| U4 R1 反向导入 | 未启用 | 仅静态复审，不代替上游验收 |
| U5 分类待确认 | 待批 | 详见 proposal §4：根目录 357 篇逐篇画像、第三方摘录、AI 日报、媒体桩 |

## 5. 复审发现的既有缺陷（新实现已规避）

1. `verify_export.py` 的 `--vault` 有默认值，缺省即回落真实库，隔离验证无法保证"必须显式指定合成 Vault"。
2. `atlas_sync.py` 先写派生副本（468–470）再 `privacy_scan`（485），凭据命中仅累加计数（718），**不阻断写入**。
3. 同脚本删除分支在非 dry 时直接 `unlink` 镜像，缺独立审查开关。

新实现对应改为：`--vault` 必填；先扫描后复制，命中即 `quarantined` 且不落盘；删除默认保留，`--apply-deletes` 才移除。

## 6. 真实验证摘要

- 隔离套件：`TOTAL 47  PASS 47  FAIL 0`（exit 0）。
- 既有自测：`RESULT: PASS`（14 项，exit 0）。
- 真实 Vault 只读：`files=20706 fulltext=883 structure=202 metadata=3839 deny=15782`；`HEAD=8c6a1f44…` 前后一致。
- 私有 main `c32194a` 未变动；`delivery/notes-20261128`（`bb97a9c`）未改写。

## 7. 待上游决策

1. 是否批准 A1–A7（分类生效、hook、15 分钟任务、`delivery/knowledge` 长期分支例外、首轮正式导出）。
2. `01 盒子` 根目录逐篇画像由谁执行、以何标准抽检。
3. AC-04 真机验证的验收方式（独立新会话由上游发起或授权执行端在批准后执行）。

## 8. 同步状态

- 私有仓：`task/KA-DLV-01` 已推送并 `ls-remote` 回读一致（`9c9a4e0`），`main` 未动。
- 公开仓：仅本报告、回执、脱敏证据与索引；无私人笔记、真实路径、凭据或原始日志。
