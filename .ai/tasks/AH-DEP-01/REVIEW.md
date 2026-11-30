---
task_id: AH-DEP-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 493b8f33de977d42027ba0d77275bdcfe27080f1
receipt_sha: 199529f26a93be02218369f56fb4f8b29b968bd2
reviewed_head: 0c9a2c4f6735e390883f64b9ea170f117bcda2da
reviewed_at: "2026-12-01T01:07:10+08:00"
---
# 上游审查：候选有价值，部署前必要修订（PARTIAL）

固定 TASK、REPORT、RECEIPT、日志与 taskctl.ps1、validate-remote-deps.ps1 已读。与前运行头 873c96823594d7c8473fd7efc31e887657cc4169 比较，7个改动文件均为允许范围；artifact→receipt→head 祖先关系与回执 blob 一致。DSH 报告新断言27/27、旧回归31/31、真实远端45分支概览（38可读、3无TASK、4解析失败）；上游未本机复跑。旧回归在 PS5.1 BOM 临时副本另有5处 stderr 适配，不能称完全未修改运行；以日志为准。公开报告/日志仍有真实绝对路径，后续只用占位符，不重写历史。

AC1 PARTIAL：远端优先、ID/状态/成果祖先检查存在；但 start 新逻辑直接用可传 -Remote 值，未验证该远端为唯一已批准 fetch/push 目标，不能因指定 origin 即认定身份，实际代码可被其他仓同名 ACCEPTED 任务满足。AC2 PARTIAL：NONE 主体保留；CHECKPOINT -DryRun 新增 fetch 会写 refs/taskctl-dep 与 Git 对象，且长期保留依赖引用，偏离无写入承诺（尤其 dry-run）；测试未覆盖此路径。AC3 PARTIAL：按真实分支读取且 index 不改是正确方向；ls-remote 后 fetch 竞态若旧对象不存在目前会误标 legacy，建议区分无法读取与真正缺 TASK；不因此重建全局索引。AC4 PARTIAL：新增测试有实际价值，但缺批准远端负例、CHECKPOINT dry-run 和脏工作区等关键证据。AC5 PARTIAL：固定提交有效，脱敏偏差已记录；无生产部署证据。

## 下一轮最小修订（DSH，原任务分支）
仅针对两个阻塞项：1) CHECKPOINT start 依赖查询前复用现有批准远端/唯一 URL 核验，实际选中远端不得任意覆盖；隔离测试允许明确的夹具专用批准目标，不加生产绕过开关，错误 remote/不一致 URL 必须拒绝，不产生状态改变。依赖成果使用固定完整 commit SHA，不接受可变 ref 或 base==artifact。2) dry-run 不得在原工作仓写 refs/FETCH_HEAD/对象或任务文件；可用现有已缓存对象或一次性隔离临时 git 目录只读核验远端，若无法保证不写则明确无法验证而不放行，不以陈旧本地状态代替；普通 start 的本地 Git 元数据更新如保留，应明确区别于工作树只读，使用专属 ref 并不触碰其他端。用最小新增负向夹具和原正例验证，记录实际代码及退出码，不扩展重构。补充 overview 读取失败与无 TASK 区分如可局部处理，不为此增加基础设施。旧回归临时 stderr 适配如实记录，不必追求另一套 PS 环境。回执补齐结构化字段，保留原成果，不部署、不合并、不改其他端。用户冲刺期间本修订非紧急，正常安排即可。
