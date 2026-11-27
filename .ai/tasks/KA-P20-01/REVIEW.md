---
task_id: KA-P20-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 00b87286d810fae0f41198254d1d31d421d6a743
---
# R1 — 独立静态审查
私有固定成果 2bbc8ae13e7228a710158e4e1867560b19ce4642；公开审查基线 1e819eb8a5e43c38d64fb4844e2ec143d69f6b7f。已回读60项运行日志及源码，未独立复跑 Windows。原始回执保留。禁止生产启用。
## 必修
1. P0 授权：verify_approval 只验证 HEAD 文件及 approved_by 字符串；同一写权限主体可伪造。建立独立 owner 控制的本地审批或签名验证，信任根不得由远程包/仓库写入者更改；绑定 change_id、目标、操作、内容哈希、追加基线、有效期。测试已提交的伪造 owner 记录、篡改策略、可选空哈希。
2. P0 一次性消费：build_plan 批量验证、apply_plan 不重新消费检查；同一批准可被两项同时使用。执行前在持久事务中原子预留，测试同批重复和恢复后重放。
3. P0 并发：apply_plan 的 exists/hash 检查与 os.replace 间有竞态；create 使用真正 no-clobber；append 若无法对 Obsidian 外部写入提供安全条件更新则禁无人值守直接追加，改待审或独占窗口。测试检查后写入前插入外部保存及链接替换。不得宣称原子 replace 等于 CAS。
4. P0 恢复：round_run 每批共用 txn，journal 文件名可能覆盖前项；mark_journal committed 早于 ledger，恢复记录缺 approval_id/package_sha256。每变更唯一事务，持久保留完整绑定，逐阶段可恢复，账本损坏 fail-closed；dry-run 不应执行有写入的 recover_journal。测试每个中断点、多包、重复授权、活锁超时不得仅凭年龄解除活进程锁。
5. P0 远端闭环：ka_run_task 固定 --offline，round 无 fetch；offline 私有性未通过仍可导入/显式 push，非 task 分支仅警告。生产需可信在线私有验证、固定 SHA fetch、白名单、隔离分支、无凭据日志；offline 仅合成测试或无写预览。远端确认失败非成功；导出失败即停，独立本地编辑产生的镜像变更也须检测，不能仅按 applied 数决定提交。禁止广泛 git add 将拒绝包、秘密或他端暂存内容提交，隔离拒绝内容且不得上传。
6. P1 保留只读镜像与单独变更区；新笔记明确 AI/用户观点/外部证据；核验笔记规范和跨目录查重，现阶段不扩大白名单。AGENTS 提案须明确受控导入例外与现行禁回灌条款如何协调，不擅自生效。
## 验收
保留原60项回归，新增对应负面与故障注入测试。实际 Windows 安全测试；所有未覆盖标 PARTIAL。真实 Vault、生产配置、调度、两仓 main 不动。仅在原授权范围内修订私有和公开原任务分支，脱敏报告、固定 SHA、回执。若不能安全实现自动追加则明确降级。等待用户另行批准生产。
