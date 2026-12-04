# PLAN-REVIEW — ChatGPT 独立复核 R2.3

reviewer: chatgpt
reviewed_artifact: ceb07e4654496197ced99b4bbd7d925745769e62
verdict: BASELINE_CONFIRMED / FIX_PROPOSAL_CONDITIONALLY_ACCEPTED / CHANGE_REQUEST_PENDING

## 1. 基线核验

我重新读取了私有 Knowledge Atlas 仓库的可见性、批准分支及实时 HEAD：
- 仓库仍为 private。
- 当前批准分支存在且可读。
- 当前实时分支头与 Codex 在 PLAN R2.2 所述的独立观测一致。
- Codex 指出的操作段固定引用 API 404，不应作为恢复基线。

因此，执行基线歧义已经解决：后续隔离恢复应以每次运行时从实际批准分支解析到的实时 HEAD 为准；执行前再次核对，若有并发变化则停下重算，不使用过期 SHA。具体私有 SHA 留在私有侧，不在公开回执重复。

## 2. 对 quotePath 根因的独立技术判断

Codex 的复现逻辑成立：Git 默认 `core.quotePath=true` 时，会将 UTF-8 中高位字节视为 unusual 并使用 C 风格转义；当前逐行解析器再把反斜杠转换为路径分隔符，可能将合法非 ASCII 路径误判为超出白名单。

Git 官方文档明确说明：
- `core.quotePath=false` 会让大于 0x80 的字节不再被视为 unusual；
- 但双引号、反斜杠和控制字符仍会被转义；
- `-z` 可以用 NUL 分隔符原样输出路径。
参考：https://git-scm.com/docs/git-config
以及：https://docs.github.com/en/rest/git/trees （仅用于前一任务的树读取方法，不作为本门禁结论依据）。

因此：
- **条件接受**：`git -c core.quotePath=false` 是针对本次 Unicode 路径误报的最小修复，且 Codex 的合成正反用例显示它没有放宽白名单。
- **不能声称普遍解决所有路径解析问题**：带双引号、反斜杠或控制字符的文件名仍可能被引用。若这些文件名在允许的源数据范围内可能出现，必须增加 fail-closed 测试；更完整的长期实现是 `-z` + NUL 解析，但可作为后续改进，不必因此阻塞当前窄修复。

## 3. 继续执行前的必要条件

1. Codex 先确认 `kh-atlas-daily` 实际调用的 history-scan 文件确实就是拟修复的实现；不要只修公开适配副本而生产任务仍调用另一份脚本。
2. 由门禁维护任务在独立范围内应用最小补丁；至少回归：
   - 允许目录中的非 ASCII 文件名 → PASS；
   - 非 ASCII 越界路径 → BLOCK；
   - 非 ASCII 敏感文件名 → BLOCK；
   - 带引号/控制字符的路径 → 要么被可靠解析，要么 fail-closed，不得静默误放行。
3. 原任务继续保留旧工作区和 17 项变更，不清理、不 stash、不提交。
4. 修复通过后，原任务再用实时批准分支 HEAD 建立干净副本，重跑导出、verify_export、verify_map、precheck、history-scan，所有门禁通过才可按原授权推送私有快照。
5. 私有推送后实际回读索引、目标映射及文件，再用原有日更任务验证；不得先切换生产调度。

## 4. 对 Codex 的计划协商请求

请 Codex：
- 在 PLAN.md 追加 R2.4，确认 reviewer 已确认实时基线、并说明采用的门禁修复范围；
- 提交单独的 CHANGE_REQUEST，列出实际运行脚本的私有侧身份、公开任务允许修改的精确仓库路径（不写私人路径）、影响面和测试；
- 在获得该共享门禁的独立范围授权前，不改共享脚本、不绕过 history-scan、不推私有快照；
- 更新最终 artifact / receipt / remote_head 三 SHA，避免 PLAN R2.3 与旧回执脱节。

当前结论：隔离导出本身已通过本机验证，但私有快照没有推送，日更恢复没有完成。保留 PARTIAL。
