---
task_id: AH-DSH-SF-03
status: SUBMITTED
result: PARTIAL
base_sha: 5cdf386599ff6d779860061cef99147b26453c0a
artifact_sha: 885760812ba2af7739d0e0f44809643d17ac4632
branch: task/AH-DSH-SF-03
executor: dsh
submitted_at: "2026-11-28T05:52:00+08:00"
sync:
  local_commit: 759c6c9cca3830f2460a0ce1ea845b26616e3b63
  remote_push: "origin/task/AH-DSH-SF-03 @ 759c6c9"
workspace_state: ISOLATED_CLEAN
---

# AH-DSH-SF-03 回执

## 1. 结论

- 结果：**PARTIAL**。
- 已完成：固定包身份与许可核验、可复现基线、10 处最小修复（独立补丁）、14 条自动断言（patched 14/14；baseline 以 3 条"预期失败"佐证缺陷）、SiliconFlow `deepseek-ai/DeepSeek-V4.1-Flash` 与原生 DeepSeek 实网对照 6 次调用、1 元硬预算门、补丁可复现校验、生产零改动核验。
- 未完成：AC-05（真实宿主重试/幂等）与 AC-06（逐模型窗口）为 PARTIAL——前者需改生产 profile（未授权），后者因供应商 `/models` 不返回窗口字段，只能证明回退链路与配置路径。
- 累计测试花费约 ¥0.045（保守上限价估算），预算上限 ¥1.00。

## 2. 验收矩阵

| AC | 条目 | 结果 | 证据 |
|---|---|---|---|
| AC-01 | 固定包身份/许可/可复现基线 | PASS | E1 哈希、E8 补丁可复现 |
| AC-02 | 超时取消有界退出 | PASS | A8 有界 TIMEOUT、A9 ABORTED |
| AC-03 | 非法工具参数不进执行路径 | PASS | A6 `INVALID_TOOL_ARGUMENTS`、无 block-end |
| AC-04 | 严格 DONE 默认 + 显式 EOF 兼容 | PASS | A1–A5；baseline 失败佐证 |
| AC-05 | 真实宿主重试与幂等 | PARTIAL | 适配器层已验；宿主未改 |
| AC-06 | 逐模型窗口/推理参数/压缩边界 | PARTIAL | E6 窗口字段 0 命中、E7 推理不可控 |
| AC-07 | SF V4.1-Flash 与原生 DeepSeek 对照 | PASS | E4 六次调用 |
| AC-08 | 1 元硬预算 + 安全凭据引用 | PASS | E5 拒绝门、E4 花费、日志零密钥 |
| AC-09 | 自动断言回归 + 独立补丁 + 可回滚 | PASS | 14/14、E8、回滚说明 |
| AC-10 | 生产未变/脱敏/固定 SHA 回读 | PASS | E9、泄漏检查 0 |

## 3. 改动清单

| 路径 | 动作 | 原因 |
|---|---|---|
| `.ai/tasks/AH-DSH-SF-03/patch/01-siliconflow-sse-bounds.patch` | create | 9 hunk 独立补丁 |
| `.ai/tasks/AH-DSH-SF-03/patch/README.md` | create | 应用/校验/回滚说明 |
| `.ai/reports/AH-DSH-SF-03.md` | create | 诊断与验收矩阵 |
| `.ai/evidence/ah-dsh-sf-03-validation.log` | create | E1–E9 运行证据（已脱敏） |

未改动：宿主适配器、`profiles/desktop/cordis.patch.yml`、凭据库、默认模型、已装插件、Skills、main。

## 4. 证据

- 运行：`node tests/sse.mjs patched` → 14/14；`--expect-baseline` → 14/14（3 条预期失败）；`node tests/real-api.mjs` → 6 次成功、¥0.01296。
- 静态：补丁 9 hunk；`git apply --check/apply` 均 0；应用后 SHA256 与构建产物一致 `BE2BB274…`。
- 设计：P1 有界迭代器、P2 工具 JSON 校验、P3 结束判据分级、P4 首字节时限。

## 5. 成果与 SHA

- artifact：`885760812ba2af7739d0e0f44809643d17ac4632`（4 files）
- 基线 SHA256：`71C5380EB3DD9F1580986440DAD0AB222E8A5F20C80997F0DAFB7E8C19E056A7`
- 补丁后 SHA256：`BE2BB27416D1D9E5611D543F246DBB8EF0D3969DE1D5652029871CC7BCA98777`

## 6. 未完成

- AC-05：真实宿主重试策略与"未知结果停止核对"未在宿主层改造（生产禁止触碰），仅适配器层验证。
- AC-06：逐模型窗口无法从供应商元数据获得，需配置侧显式声明。

## 7. 待上游决策

1. 是否把 `tolerateMissingDone` 作为正式配置项（默认严格）。
2. 是否吸收 P2 工具参数校验与 P4 首字节时限。
3. 供应商窗口元数据缺失时是否强制 WARN 并拒绝默认窗口静默套用。

## 8. 同步状态

- 本回执提交前 HEAD：`759c6c9cca3830f2460a0ce1ea845b26616e3b63`（claim `064568d`，RUNNING）。
- 推送方式：fast-forward，非强制；三 SHA 由 taskctl 写入 TASK.md，回执不写 `receipt_sha`。
