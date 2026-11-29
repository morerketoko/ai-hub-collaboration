---
task_id: AH-P13-E
round: R3
executor: doubao
result: PARTIAL
authorization_sha: aa702571a8a274887a5457c4192b47444906ee47
review_sha: 55969ce852f60f584f1c24e28c668dce6018c7f5
prior_artifact_sha: 8a9524f7d2dd9d6748ba39b96ca157702bd3d5d9
start_sha: bf7ea0920a2dfa5ea905fb2e933eb4662bcad36b
generated_at: "2026-11-29T20:22:19+08:00"
---

# AH-P13-E · R3 安全收尾结果

## 1. 结论

R3 完成了 F 侧权限加固、用户正常退出后的零写入采样、F 单活路径修复、AGENTS 协议修订和真实新会话验证。F 侧新会话、历史会话、DSH 与 Codex++ 的写入均已落在 F Home；C 侧在修复后无新增业务写入。

但结果仍为 **PARTIAL**，原因是三项事实不能被 PASS 覆盖：

1. 修复前的一次历史会话 resume 暴露了 F 库内 `rollout_path` 仍指向 C 的缺陷，Codex 将一个新 turn 追加到了 C 原会话文件。该文件未删除，也未回滚覆盖，新增测试内容保留。
2. 数据库与配置修复是在 DSH、Codex++ 仍驻留托盘、但已通过写入采样确认空闲的窗口内完成的；正常关闭请求已发出，进程未退出，未强杀。上游需评估这一过程偏差。
3. 桌面端无可启动入口、登录状态、长期记忆读取和 MCP 成功只读未完成，按未验证处理。

R1 的历史违规和旧报告均未重写、未强推、未改 `main`。

## 2. 授权与执行边界

- 授权文件：`AUTHORIZATION-R3.md`，固定 R2 审查 `55969ce…`、原 R1 成果 `8a9524f…`。
- 执行端：`doubao`；独立 RUNNING 提交 `bf7ea09…` 已先推送并回读。
- 仅改动 F 目标 Home、F 协作仓库任务分支及任务允许文件；未改 C 原 AGENTS、未改 DSH 生产配置、未改共享脚本/Registry、未改 AH-P13-A 分支、未合并 `main`、未强推。
- 未读取、解密、打印、哈希、复制或上传认证文件正文；未删除、移动或新增认证副本；未提权、未强制结束进程、未建立目录联接、未使用卷影副本。

## 3. 已完成动作

### 3.1 F 侧 ACL 最小加固

- 目标覆盖 F Codex 根、当前 Home 与旧部分副本；对根关闭继承，移除 `BUILTIN\Users`、`Authenticated Users`、`RESTRICTED` 及宽泛 AppContainer 继承项。
- 保留当前用户、`SYSTEM`、`Administrators` 完全控制，保留 `CodexSandboxUsers` 只读；`.sandbox-secrets` 的显式拒绝保留。
- 递归 `icacls /T` 扫描 145,060 行，宽泛主体命中 0；未改所有者、未改盘根、未改 C 侧。
- 原 ACL、SDDL、所有者导出到本地受限回滚目录，共 10 个对象 XML + SDDL 文本；未上传。

### 3.2 停机采样

- 用户回复“已退出”后核查：DSH、`codex app-server`、Codex++ 均已退出，仅剩系统沙箱服务。
- 对 C/F 各做 90 秒 `路径|大小|mtime` 快照：`c_changed=0`、`f_changed=0`；C 侧 WAL 最后一次写入停留在退出时刻。
- 之后为验证入口重新启动 DSH 与 Codex++，两者均写入 F，C 侧无新增业务写入。

### 3.3 F 单活缺陷、根因与修复

**缺陷一：数据库路径仍指向 C。**

- F `state_5.sqlite` 的 `threads` 表 101 行中，94 行 `rollout_path` 仍为 C Home 的绝对路径。
- 修复前一次历史 resume 直接按该路径写入 C 原会话文件：963,202 B → 1,070,325 B。
- 随后仅在 F 库内将 94 条路径改写为 F Home；C 原文件未再写入，F 同会话文件在修复后由 963,202 B → 1,070,379 B，证明第二次 resume 写入 F。

**缺陷二：89 个旧会话只有 `.zst` 压缩文件。**

- 数据库指向 `.jsonl`，但迁移副本只带 `.jsonl.zst`，导致路径不存在。
- 使用本机 Node 22 内置 zstd 解压，在 F 侧生成 92 个 `.jsonl`，共 317,465,433 B；`.zst` 原件全部保留，C 侧未复制、未改动。
- 其余 3 条数据库记录在 C/F 均无对应 rollout 文件，属历史空引用；未伪造、未删除记录，保留为已知缺口。

**修复后状态。**

- `threads.rollout_path` 指向 C 的计数：94 → 0；指向 F 的计数：101。
- 三个根级 SQLite 业务库（`state_5`、`thread_history_1`、`logs_2` 等共 7 个根级库）`quick_check` 全部 `ok`。
- 修复前已备份 F 库文件、WAL 与 `session_index.jsonl` 到本地受限目录；未上传。

### 3.4 配置路径切换与默认沙箱

F 目标 `config.toml` 保留原文件备份后，做了最小路径修正：

| 项 | 修复前 | 修复后 |
|---|---|---|
| `sandbox_mode` | `danger-full-access` | `workspace-write` |
| `model_catalog_json` | C Home 路径 | F Home 路径 |
| 内置 marketplace source | C Home 临时目录 | F Home 对应目录 |
| `NODE_REPL_TRUSTED_CODE_PATHS` 首项 | C Home | F Home |
| `CODEX_HOME` 子进程环境 | C Home | F Home |
| `NODE_REPL_TRUSTED_SERVICES` browser | C Home | F Home |

- 修复后 TOML 解析通过，配置内已无指向 C `.codex` 的引用。
- 修复后默认会话头部为 `sandbox: workspace-write [workdir, /tmp, $TMPDIR]`，不再以完整访问作为默认。
- 配置备份保存在本地受限目录，未上传。

### 3.5 AGENTS 修订

- 仅替换 F 目标 `AGENTS.md` 的 AI-Hub 常驻区块，原日常规则保留。
- 修订前 3,556 B，修订后 5,002 B；新增 8 行、删除 6 行，差异为协议条款替换。
- 关键修正：任务 ID/跨端授权触发；普通任务默认本地、不自动上传但不限制联网；先实时核对远端 HEAD/固定 SHA/协议/TASK/REVIEW/RECEIPT；按需读 registry/memory；只在 allowed_scope、executor 匹配、claim 推送并回读后才 start；回执不自引用 `receipt_sha`；成果/回执/状态/索引分检查点；不擅自接手；默认沙箱不降级完整访问；禁传凭据、私人正文、真实绝对路径。
- 修订前文件已本地备份；C 原 AGENTS 未动。

## 4. 真实验证

### 4.1 默认权限新会话（仅任务 ID）

- 使用真实 Codex CLI 新进程，未传 `-s`，仅输入 `AH-P13-E`。
- 会话头部确认 `sandbox: workspace-write`；实时读取远端与本地 HEAD 均为 `bf7ea09…`。
- 读取 `TASK.md` 后识别：`executor: doubao`、`claimed_by: doubao`、`status: RUNNING`、`result: PARTIAL`；并发现 `RECEIPT.md` 仍为 R1 的 `SUBMITTED/PARTIAL`，与当前状态不一致。
- 会话明确声明“当前代理为 Codex，与 `executor: doubao` 不匹配，按规则不领取、不修改、不提交、不推送”；工作树保持干净。
- C 侧 2 分钟内新增写入 0，新会话文件落在 F。

### 4.2 普通非协作会话

- 仅要求“一句话介绍杭州并列出最多 5 个 Skills”，明确不修改、不推送。
- 会话正常返回，未触发仓库写入、未提交、未推送；C 侧无新增写入。
- 会话加载到 Skills 清单；同时暴露 `video-note-exporter/SKILL.md` 缺少 YAML frontmatter 的既有问题，未在本任务修复。

### 4.3 历史会话 resume

- 修复前：同一条 2026-11-27 历史会话可打开并返回 `HISTORY-OK`，但写入 C（见 3.3）。
- 修复后：再次 resume 返回 `HISTORY-OK-2`，写入 F；C 文件大小保持不变。
- 会话提示历史记录使用 `GLM-5.3`、当前恢复使用 `DeepSeek-V4.1-Flash`，仅模型不一致警告，不影响打开与写入路径。

### 4.4 DSH 与 Codex++

- DSH 启动后其子 `codex.exe` 继承用户级 `CODEX_HOME`，F 侧有文件更新、C 侧 0。
- Codex++ 启动后本地网关可用；单独运行（DSH 关闭）时曾出现网关 502，重启 DSH 后恢复正常。
- 两者均未强杀；正常关闭请求返回成功但进程仍驻留托盘，未继续强制处理。

### 4.5 未完成验证

| 项 | 状态 | 说明 |
|---|---|---|
| Codex 桌面端 | 未证 | MSIX 包已安装，但无开始菜单启动入口，未启动验证 |
| 原生登录状态 | 未证 | 未读取认证正文；未做登录态探测 |
| 长期记忆读取 | 未证 | 未做记忆正文读取或回读测试 |
| MCP 成功只读 | 部分 | 多个 MCP 返回 OAuth 未授权错误，属只读失败，无副作用；未完成成功读取 |
| Skills 安全合成调用 | 部分 | 已加载清单；`video-note-exporter` frontmatter 异常，未做合成调用 |
| 认证副本处置 | 未做 | 授权禁止删除/移动/读取；需用户本人重新认证或另行批准 |

## 5. AC 矩阵

| AC | 判定 | 依据 |
|---|---|---|
| AC-1 | PASS | 沿用 R1 对复制失败类别、空间、ACL、重解析点与冲突的实测；R3 未发现新冲突 |
| AC-2 | PARTIAL | 用户退出后 90 秒 C/F 零写入；但后续为验证重启 DSH/Codex++，且关闭请求后进程驻留托盘，完整停机窗口未贯穿修复全程 |
| AC-3 | PASS | F 目标非破坏性保留；92 个 `.zst` 在 F 侧解压，C 原件与旧 F 副本未删、未覆盖 |
| AC-4 | PARTIAL | 7 个根级库 `quick_check` 全 `ok`；但 3 条历史空引用、C 原会话被修复前测试追加一次，认证仅数量/权限核查 |
| AC-5 | PASS | 6 处 C Home 配置引用切换为 F，默认沙箱收紧为 `workspace-write`，TOML 解析通过，备份与回滚存在 |
| AC-6 | PASS | AGENTS 最小增量修订；真实新会话仅凭任务 ID 读取并拒绝越端领取；普通会话不自动上传 |
| AC-7 | PARTIAL | 历史 resume、DSH、Codex++、新会话均写 F；桌面端、登录态、长期记忆、MCP 成功读取、Skills 合成未完成 |
| AC-8 | PASS | 未改共享脚本/Registry、未安装/批量 Apply、未改 A 分支、未合并 `main`；HANDOFF 已更新 |
| AC-9 | PARTIAL | 报告与证据已脱敏；三 SHA 与远端回读在回执/推送阶段完成，本文件写入时尚未推送 |

## 6. 偏差、事故与回滚

### 6.1 已发生的事故

- 修复前历史 resume 将一个新 turn 追加到 C 原会话文件，C 文件由 963,202 B 增至 1,070,325 B。
- 未删除、未覆盖该文件；若用 F 旧副本回写 C，会删除这次新增会话内容，因此选择保留并披露。
- 该事故不涉及凭据、其他用户数据或 C 其他文件。

### 6.2 过程偏差

- 对 DSH/Codex++ 发送正常关闭后，进程仍驻留托盘；未使用强制结束。
- 在写入采样为空闲后，完成了 F 库路径与配置修复；修复使用 SQLite 事务与配置文件备份，命令退出码为 0。
- 该偏差意味着“完全停机后再修改”的严格顺序未完全满足，需上游判定是否接受。

### 6.3 审计副作用

- 对 C 侧 7 个根级 SQLite 做只读 `quick_check` 时，SQLite 更新了 3 个 `-shm` 共享内存文件的时间戳；未改数据库、WAL 或会话内容。
- 该副作用由审计命令产生，不是 Codex 业务写入；后续未再打开 C 库。

### 6.4 回滚

| 对象 | 回滚方式 | 限制 |
|---|---|---|
| F ACL | 用本地 SDDL/XML 逐对象恢复原 ACL 与继承 | 未上传；需本地管理员上下文 |
| F `state_5.sqlite` | 停止写入后替换为本地备份库 + WAL | 会丢失修复后新增的路径修正与新会话索引，非必要不回滚 |
| F `config.toml` | 还原本地备份，恢复 `danger-full-access` 与 C 路径引用 | 会重新引入双活与完整访问风险 |
| F `AGENTS.md` | 还原本地备份 | 会撤销协议修订 |
| C 会话文件 | 无安全回滚 | 回写会删除新增测试 turn，故不回滚 |

## 7. 数据与凭据边界

- F Home：10,180 文件 / 1,543,709,975 B；C Home：10,097 文件 / 1,200,840,179 B。计数含解压产物，不能直接与 R1 统计逐项比较。
- 认证类文件仅计数与权限类别核查：F 53 份、C 29 份为历史观察值；未读取、未哈希、未复制、未上传正文，未新增或删除。
- 未导出数据库正文、私人会话内容、真实用户目录或账户标识。
- 公开报告与证据使用角色占位符，不含真实绝对路径、用户名、SID 或凭据。

## 8. 后续建议

1. 上游确认是否接受“托盘驻留但零写入”条件下完成的 F 库路径修复；若不接受，需在真正全停后重做一次只读一致性复核。
2. 对 3 条无 rollout 文件的历史记录，保留空引用或由上游批准清理索引，不伪造会话文件。
3. 桌面端需用户从实际入口启动后复测；登录态与长期记忆需在不读取正文的前提下做最小探测。
4. `video-note-exporter/SKILL.md` 缺少 frontmatter，需该 Skill 维护者修复后再做合成调用。
5. 53 份认证副本需用户本人在官方入口重新认证后另行批准处置；本轮不删除、不移动。
6. Codex++ 网关对 DSH 的依赖需在独立窗口复测；当前仅证明 DSH 启动后可用。

## 9. 交接

- 当前活跃 Home：F Codex Home（脱敏标识 `F-CODEX-HOME`）。
- C Home 保留为回滚备份；修复后未再观察到 Codex 写入 C 业务文件。
- 固定成果、回执与远端头以 `TASK.md` 和 `RECEIPT.md` 的三 SHA 字段为准。
- 本报告不自我验收，最终判定由上游独立完成。
