# DSH 适配说明

本目录记录 DeepSeek Harness（DSH）作为 AI-Hub 执行端时的接入方式与注意事项。协议正文以 `docs/collab/COLLAB_PROTOCOL_v1.2.md` 为准，这里只记 DSH 侧差异。

## 1. 接入形态

- 协作常驻规则写进 DSH 全局指令（DSH Home 根目录 `AGENTS.md`），只保留触发条件、行为规则与协议入口。
- 任务收发使用共享 `adapters/shared/taskctl.ps1`；暂存区门禁用 DSH 原生 skill `github-checkpoint-sync` 的 `precheck.ps1`；待推送历史扫描用 `adapters/doubao/history-scan.ps1`。
- 不新增长期任务轮询、后台服务或独立领取 Skill。

## 2. 已知差异

| 差异 | 说明 | 处理 |
| --- | --- | --- |
| PowerShell 版本 | DSH 所在主机只有 Windows PowerShell 5.1 | `taskctl.ps1` 若为 UTF-8 无 BOM，需转成带 BOM 的临时副本执行；多值参数用 `-Command` + 数组 |
| 脚本入口 | `-File` 形态会截断多值 `-AllowPath` | 统一改走数组形态 |
| 退出码 | 脚本内 `exit N` 经 `-Command` 可能退化为 1 | 用 `-File` 执行或直接捕获 `$LASTEXITCODE` |
| 领取同步口径 | `-SyncVerified` 比对本地 remote-tracking ref | 领取前必须 `fetch`，并以 `ls-remote` 的真实 SHA 回读为准 |

## 3. 交付检查单

1. 只改 TASK.md 的 `allowed_scope`。
2. 推送前：白名单 → `precheck` 退出码 0 → `history-scan` 退出码 0 → push URL 唯一且等于授权 URL → fetch URL == push URL → 目标分支非 main。
3. 顺序：成果提交 → 回执提交 → TASK.md 与 `index.json` 更新 → 推送 → `ls-remote` 回读。
4. 回执内不写 `receipt_sha`；三 SHA 与最终观测值写进 TASK.md。
5. 未授权、门禁失败或远端不可达时保留本地成果并如实报告，不伪造远程交付。
