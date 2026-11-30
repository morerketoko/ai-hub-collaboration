---
task_id: AH-CODEX-BOOT-01
status: SUBMITTED
result: PARTIAL
base_sha: 0c803610e3194ab359fa7877750206950064fba0
artifact_sha: 15cd2d3341d6efa50f337ddc43c6538618b7cc14
branch: task/AH-CODEX-BOOT-01
executor: doubao
submitted_at: 2026-11-30T22:32:00+08:00
sync:
  local_commit: true
  remote_push: "receipt commit pushed after this file; ls-remote readback recorded in final handoff"
workspace_state: "clean；仅任务白名单范围文件；未改共享脚本、他端任务与 main"
---
<!-- 本文件不写 receipt_sha（回执无法包含自己所在提交）；receipt_sha 由 TASK.md 外部记录。 -->

# AH-CODEX-BOOT-01 执行回执（R1）

## 1. 结论

一句话：故障仍在，根因是 Codex++ 生成的模型目录缺 `supports_reasoning_summaries`，已备份原件并做单字段最小插入修复，真实入口零费用验证 `debug models` exit 0、`doctor` config ✓ loaded；真实新会话启动待用户正常使用后确认。

## 2. 验收矩阵

| 编号 | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-1 | 识别真实入口/版本/实际 Home/目录生效来源，并区分故障层级 | PASS | E01（`codex-cli 0.142.0`、独立 Home、`model_catalog_json` 指向 Codex++ 生成的 relay 目录）、E02（生成器归属字符串证据）；判定为特定入口+特定目录故障，CLI 本体可用 |
| AC-2 | 最小复现 + 字段/schema/版本匹配证据 | PASS | E03（`debug models` exit 1，`missing field 'supports_reasoning_summaries' at line 72 column 5`）、E04（0.142.0 元数据结构体内该字段为必需 bool；官方第三方接入文档对非 OpenAI 模型写 `false`；本目录 5/5 为 `default_reasoning_summary=none`） |
| AC-3 | 仅对确认目录做可逆最小调整，先备份 + 隔离验证，保持 Home/认证/会话/路由/沙箱 | PASS | E05（临时 CODEX_HOME + 副本补字段 → exit 0；`true` 亦 exit 0，证明是字段缺失而非取值错误）、E06（备份 sha256 `6A179424…`、插入 5 处、新 sha256 `E917DBF5…`）；未改 config/认证/会话库/沙箱/MCP/二进制 |
| AC-4 | 零付费、无实际模型调用的真实入口验证；真实新会话可另补 | PARTIAL | E07（真实入口 `debug models` exit 0 / 5 模型；`doctor --summary` config ✓、auth ✓、reachability ✓、state ✓）；真实新会话启动与首轮响应为 UNKNOWN（未付费调用） |
| AC-5 | 只提脱敏证据 + 固定 SHA + 回滚说明 + 未覆盖项；不改主分支、不扩权 | PASS | E08 回滚命令；E09 未覆盖项；报告与日志已脱敏（绝对路径、账号、配置原文、会话正文均未入库）；仅推任务分支 |

统计：PASS 4 / PARTIAL 1 / FAIL 0 / BLOCKED 0 / UNKNOWN 0（单列 UNKNOWN 项：真实新会话启动）。

## 3. 改动清单

| 路径 | 动作 | 原因 |
|---|---|---|
| `.ai/reports/AH-CODEX-BOOT-01.md` | create | 脱敏执行报告（七节 + 移交说明） |
| `.ai/evidence/AH-CODEX-BOOT-01-validation.log` | create | E01–E09 实测证据与回滚命令 |
| `.ai/tasks/AH-CODEX-BOOT-01/TASK.md` | update | 状态机由 taskctl 写回（claim/start/submit），并追加诊断/修复 NOTE 行 |
| `.ai/tasks/index.json` | update | 由 taskctl index 重新生成 |
| `.ai/tasks/AH-CODEX-BOOT-01/RECEIPT.md` | create | 本回执 |

仓库外改动（已在报告与证据中登记，不入库）：

- 模型目录 `<CODEX_HOME>/model-catalogs/relay-<relay-id>.json`：新增 5 行 `"supports_reasoning_summaries": false,`；原件备份为同目录 `*.bak-ah-codex-boot-01`。
- 临时隔离目录 `%TEMP%\codex-boot-check-<hhmmss>`：仅含 `config.toml` 与两份目录副本，可随时删除。

## 4. 证据

| 类型 | 内容 |
|---|---|
| 真实运行（本轮） | 入口 `--version` exit 0；修复前 `debug models` exit 1；隔离侧 `debug models` exit 0（`false`/`true` 两种取值）；修复后真实入口 `debug models` exit 0、5 模型；`doctor --summary` config/auth/reachability/state 全 ✓ |
| 静态检查 | 目录 JSON 结构 `{models:[…]}` 5 条；生成器二进制字符串证据（只读）；CLI 二进制字段相邻串与配置键串（只读） |
| 外部参照 | 阿里云 Model Studio / Kimi / BytePlus ModelArk 的 Codex 第三方模型接入文档：catalog 示例对非 OpenAI 模型统一写 `"supports_reasoning_summaries": false` |
| 未执行 | 任何模型调用与计费请求；认证材料/会话正文读取；进程强杀；第三方二进制修改 |

## 5. 成果与 SHA

- 成果提交 `artifact_sha`：`15cd2d3341d6efa50f337ddc43c6538618b7cc14`
- 回执提交 `receipt_sha`：见 `TASK.md`（不在本文件内记录）
- 分支：`task/AH-CODEX-BOOT-01`
- 固定链接：`https://github.com/morerketoko/ai-hub-collaboration/blob/15cd2d3341d6efa50f337ddc43c6538618b7cc14/.ai/reports/AH-CODEX-BOOT-01.md`

## 6. 未完成（not_done）

| 项 | 原因 | 归类 |
|---|---|---|
| 真实新会话启动与首轮响应 | 零付费不可证（任务书允许 PARTIAL，用户正常使用后补验） | 待用户验证 |
| `false`/`true` 在真实会话中的行为差异 | 需付费调用才能观测 | 证据边界 |
| Codex++ 生成器本体修复 | 任务书禁止改第三方二进制 | 需上游另立任务 |
| 同目录 `codex-plus-gateway.json` 同缺陷 | 当前未被 config 引用，本轮未改（超范围） | 待上游决策 |
| `model = "gpt-5.6-sol"` 与目录 slug 不一致的影响 | 未实测元数据回退行为 | UNKNOWN |

## 7. 待上游决策（open_questions）

1. 是否要求 Codex++ 侧在其生成的 catalog 中补该字段（否则每次重新生成都会复发）？
2. 活跃模型别名 `gpt-5.6-sol` 不在目录 5 个 slug 内：应由生成器补条目，还是把配置别名改成目录内 slug？
3. `codex-plus-gateway.json` 是否需要同批补齐字段（一旦被引用即复现同类失败）。
4. 写入时 Codex++ 仍在运行（未强杀、未要求关闭无关应用）：若上游要求"生成器进程退出后再改"，需复核一次本修复是否被覆写。

## 8. 同步状态

- 本地提交：是（成果提交在前，回执提交在后，三 SHA 分离）。
- 远端推送：仅 `task/AH-CODEX-BOOT-01`；未推 main、未合并、未强推、未删分支、未改仓库可见性。
- 公开仓不含真实绝对路径、账号、凭据、配置或目录原文、会话正文。
