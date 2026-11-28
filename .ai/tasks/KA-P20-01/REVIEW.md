---
task_id: KA-P20-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 0fd0df443f8694bbc1139944321746e4fc0288a2
receipt_sha: 28375c201a4c5ac6fba53217d47038f8a3e4c2a5
---
审查头：fbec3a27840b3c7465a641cd4919ed7782f23cb7

# R3 独立静态复审（限定单篇 create）
私有固定实现 08e7ed56cd89bb416ec9f0257a7fd56443c57d01；源码 blob 94eaea7c77d55515b4c82b7bea3b74fea12ee4f1。对比上一版 9133126ab9a176016f128d5162501d1226b1f12f，实际仅策略、导入器、测试三文件变化。109/109 为执行端日志，未独立复跑 Windows。已读关键实现、测试日志、回执、差异清单，成果→回执→审查头祖先关系及回执 blob 一致，两仓 main 未变。R2 策略绑定、create-only、no-clobber、远端回读失败抛错均有改进。以下为静态发现，非现场事故。
## 必修：只收敛单篇受控入口，不扩架构
1. round_run(1725起) 遍历全部 plan items，未强制真实模式单篇、指定 change_id/目标/包哈希；clear_halt 在 dry 分支和锁前 unlink + 写账本，违背只读及持久停机。真实模式要求精确单包、独占人工窗口、本地可信启动参数绑定实现和草案，拒绝额外包，禁止 clear-halt/break-stale/export/commit/push/append；所有 dry-run 组合零写（包括 json-out 和 clear-halt 组合），停机人工处置另议。
2. recover_journal(1234起) 只校验相对路径字符串，未检查实际祖先链接或持有 guard；未核对 reservation/approval/ledger 完整绑定；先补账后确认包，冲突后继续处理其他事务；未落盘先标 aborted 再释放预留，崩溃可永久悬挂；failed 状态跳过而写后 hash 不匹配会标 failed。真实单篇试运行最简做法：存在任何非终态/异常 journal、预留、HALT 即停，不自动恢复；保留合成恢复测试，明确不宣称真实自动恢复。若坚持恢复则修正阶段顺序、先校验路径/绑定/包、冲突立即停和每阶段注入。
3. DirGuard(209起) Windows 句柄身份复核针对旧句柄，不是重新打开当前路径比较身份；POSIX 打开目录未 O_NOFOLLOW、持有 fd 不阻止 rename，verify 未比较当前路径 inode；CreateFileW 之外相关 Win32 函数未显式定义 HANDLE argtypes；open_chain 中途抛异常未保证释放已有句柄。限定 Windows 真实单篇，完善句柄生命周期与当前路径身份/不可变根验证；不能证明则拒绝。测试计划后父目录实际替换尝试（不仅预置 junction），记录 Windows x64 真机，POSIX 不作为生产。
4. load_policy 先 parse 再另读 hash，策略与签名校验应使用同一份不可变字节；仓外 anchor/HMAC 是 owner 信任边界，生产锚未签发，不代签；强制审批和仓外配置绑定实际代码/目标/内容、有效期、真实库及仓库，不能依赖远程代码自称安全。git_push 已改善，但 round 的 push_sha 可为空且自动采用新 commit，未绑定事先批准 SHA；真实单篇入口禁用所有推送，广义推送/导出仍待后续专项。不得改生产策略或绕过 AGENTS。
## 测试与范围
保留109项有意义断言，注意 append 语义已改变，不称原测试语义完全保留。增加上述真实入口负面测试（多包、dry+clear、异常 journal、链接/句柄换位、无授权/错哈希、真实模式推送/导出拒绝），仅合成数据和隔离 Windows，保留已批准的既有能力。交付单篇手动入口的明确使用/审批流程；无需继续完善广义双向自动化才可试单篇。现行 AGENTS 禁写、owner 锚/审批及笔记分类尚未获准。真实 Vault 零写、调度禁用、两仓 main 不变。原回执保留。
