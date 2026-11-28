---
task_id: KA-P20-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: 572f8059e3c5fe3468dbaf274f397c811a06c846
receipt_sha: 0eb6c28363942b9513e1a7d717b57e1c41b67f78
revision: R2
---
# R2 独立静态复审
审查头 23bea61e84b028e9e1e8afa45f3e0bf3764a9535；私有成果 9133126ab9a176016f128d5162501d1226b1f12f，源码 blob 22e583c95b9d3128def736d49124316a7b39ede3。对照 R1 固定基线 2bbc8ae13e7228a710158e4e1867560b19ce4642，已核对差异文件清单、回执、84 项日志、关键实现及策略、schema、AGENTS 提案。84/84 属执行端证据，未独立运行 Windows。签名、原子 no-clobber、预留、默认不追加、精确暂存均有改善；以下为静态发现而非现场事故。
## 必修（限定单篇 create，禁止生产）
1. P0 load_policy(204–229)：KA_TRUST_POLICY_SHA 为空即不校验；可变仓内策略决定 synthetic/offline/private/roots；真实模式必须由仓外可信配置明确绑定策略哈希、真实/合成根及仓库身份，缺失即拒，不能仅依赖远程策略自称 synthetic。签名有效期与字段类型强制校验。测试空 pin、篡改 mode/roots、合成策略指向真实库、过期/缺失有效期。
2. P0 apply_plan(884–941)：validate_package 检查父路径后至 os.link 有祖先目录替换窗口；no-clobber 不防父目录 junction 换位。限定 create、已存在且验证的目标目录、独占人工窗口；执行前再次检查根/祖先/包哈希/批准有效性；若无法证明父目录不可变则不得真实写。禁止 append、自动建目录。注入父目录换位、目标并发、包/批准变动。
3. P0 recover_journal(808–883)：恢复先标 committed_recovered 再记账；正常路径也在 reservation/applied 之前标 committed，重启跳过终态可能丢步骤；reserve 后 journal 前崩溃可能永久悬挂；恢复按 journal 任意路径读且按 change_id 归档不同字节包。逐阶段可恢复、绑定 txn/包哈希/目标/批准，先校验账本和路径，冲突持久停机，精确归档；每个中断点故障注入。acquire_lock(703–726) 仅按年龄删除锁，禁止试运行 break-stale，验证活进程。
4. P0 round_run(1157–1226)：任何 apply 错误仍继续 export/commit/push；git_push(1123–1134) 回读失败仅返回布尔，轮次仍 OK；git_commit(1079–1122) 接受白名单内他端预暂存/改动且未检查 staged 命令退出码，预检允许任意本地领先，未绑定固定授权 commit。试运行默认 no-export/no-push，另以合成仓完成导出闭环；实际推送须统一固定 SHA、可见性/身份/授权范围、精确 staged blob、回读失败非成功、任何安全拒绝即停。禁止夹带已有或并发修改。无关镜像不得上传。
5. P1 dry-run 当前可 fetch/创建锁并把含 bytes 的 plan 交给 JSON CLI；明确只允许隔离工作区变动，真实 Vault 零写，预览拒绝不得返回误导性成功。跨目录查重只是标题匹配，不等于语义查重；现场按现有 obsidian-markdown/video-note-exporter 规范人工只读检索。AGENTS 提案未生效，真实库保持禁止写入。
## 裁定与下一步
原任务仅隔离修订，保留全部 84 项回归，新增上述负例、真实 Windows 隔离测试及固定 SHA。真实写入、生产 trust anchor、调度、两仓 main 均不动。用户授权推进学习材料受控试运行，不等同批准绕过签名、正式规则及安全复审。独立试运行任务 KA-VL-01 将提供私有非执行草案；修订通过前仅可读取/合成隔离预览，不得导入真实库或启用生产。真实单篇 create 需要后续 owner 明确批准确切目标与内容哈希及规则例外，独立签名，不得代签。
## 历史
上一版 REVIEW 保留于 23bea61e84b028e9e1e8afa45f3e0bf3764a9535，执行端回执不改。
