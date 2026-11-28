---
task_id: KA-P20-01
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: ad7edb4342079b98480453418673d68c085facb2
receipt_sha: 6691e342cf128854f71711557c81c74122fa6763
revision: R5
---
# 独立审查
固定审查头 635bc709eca49d9ab3dfad405cdca0587b4fddce。核对实际私有仓与固定成果头、源码及自测，公开23提交7路径在原任务范围；成果至回执1提交、回执至头1提交且回执未改。实际_dump仅stdout，直接subprocess哨兵验证覆盖成功/拒绝/异常，owner清单独立绑定实现基线、审批头、源码三处blob、单包与目标/哈希；142/142为执行端隔离运行记录，上游未独立复跑。接受R4两项修正及隔离开发阶段，真实owner签名与生产入口未批准，保持只读镜像和禁止反向导入；不宣称真实写入、调度、append或自动恢复通过。已有独立普通新增笔记通道足够正常使用，冻结本候选，不再启动真实试运行或继续基础设施优化，除非用户明确另有目标。
本次连接器API核对实际远端引用、范围和内容；未运行本机PowerShell门禁，不冒充通过。不改main、不强推、不扩大授权。

## 前次审查历史（原文保留）
---
task_id: KA-P20-01
reviewer: chatgpt
verdict: CHANGES_REQUESTED
result_confirmed: PARTIAL
artifact_sha: dc220ef366b6256760f3bac354dc074d3ececc93
receipt_sha: 152065780f181df6ab4fe7ed3af0d289da242178
revision: R4
---
# R4 独立复审：冻结范围，仅修单篇入口的两个放行缺口
审查头 c514ace794d98394e9ada0d413940cc5580cf19f，私有固定成果 90ef9a658195e708367a6a587e0f0d81ec51d4e6，源码 blob 5b99b138b45d14ebe2b986a181ca581280efd301，测试 blob 8bcb5b4fbe05b1e7f254ebf9cb051f54083b5f9a。实际比对 R2 私有 08e7ed56cd89bb416ec9f0257a7fd56443c57d01，只有导入器和测试两文件变化；公开六路径均在任务范围；成果→回执→审查头祖先关系成立且回执 blob 一致，两仓 main 仍为原固定 SHA。128/128 是执行端 Windows 隔离日志，未在上游独立复跑。T99 为 production 模式的合成环境测试，非真实 Vault 写入。
## 接受的改进
单包/禁止 export、commit、push、append；策略同一字节解析与哈希；Windows 祖先句柄重新比对、异常释放与 T29c 实际 rename 拒绝证据；未终结事务停止；真实签名和规则仍未启用。广义恢复、POSIX、自动调度、追加、镜像推送不作为本轮目标，不再扩展。
## 两项最小必修
1. P0 输出绕过写入门禁：scripts/ka_changes.py 2058起 _dump 对任意 json_out mkdir/write_text；main 末尾 except Reject/Exception 仍传 args.json_out，dry-run 拒绝或异常路径可落盘；preflight/validate/plan/verify 也直接传该值；正常 production round 的 json-out 可指向既有笔记，绕过 no-clobber。真实入口及任意 dry-run 的输出全部 stdout，禁止任何 json-out 文件写入（含成功、拒绝、异常、其他动作）；可对所有入口统一 stdout 以最小化实现，但保留合成测试兼容。dry-run 的 verify 不调用可能写报告的校验器，其他动作不得 fetch 或写。不要以测试 helper 自动删除文件掩盖问题：ka_import_selftest.py 232起 Env.run 在返回前读取并 unlink 报告，T90/T90b 的 not e.json.exists() 不能证明没写。增加绕过 helper 的直接 subprocess 断言：预先不存在文件不创建、已有合成哨兵文件字节不变，覆盖成功/拒绝/异常及生产正常调用；全在临时目录。禁止把真实路径用于测试。
2. P0 owner 批准绑定实际实现：_assert_entry_binding(1844起) 仅比较调用方输入与工作区 HEAD；签名 policy/approval binding (404/615起) 无实现 blob/固定审批头，且 T99 使用批准提交后的 HEAD 作为 impl_sha；不能用运行时 rev-parse HEAD 自证批准版本。采用最小 owner 控制的本地核验清单/启动入口（不必新增大型框架）：独立于远程包，固定已审查源码 blob/实现基线，核验实际执行文件字节及审批提交只包含预期签名批准与精确单包，核验已授权目标/包/内容哈希、独占窗口、私有仓及真实根；不得由执行端代签或修改信任根。明确区分实现固定 SHA 与审批后 HEAD；审批后 HEAD 必须与预先由 owner 确认的值相符，源码与审查版本一致。可用 owner 人工核验并执行的逐条命令方案，不强求实现新签名体系。生产 dry-run 还应只读报告 pending journal/reservation/HALT，不在真实入口调用自动恢复；发现异常即停。测试错误源码、审批后额外改动、缺签名/目标不符、pending dry-run，使用合成数据。
## 边界与下一步
不再重构通用同步系统。保持既有 128 项有效回归及上述直接测试；仅限原任务独立分支，真实 Vault/生产锚/调度/main 不动。回执与固定 SHA、实际执行文件哈希和只读审批流程。修复后准备 owner 现场审批，不宣称生产验收。KA-VL-01 准备阶段 ACCEPTED/PARTIAL 保留，首份草案不改写。真实写入仍需确切目标、内容哈希、现行 AGENTS 的专项例外、用户独立批准/签名；不授权代签、修改真实文件或自动调度。若用户希望立即学习，可在现行规则外由用户本人使用 Obsidian 手动新建笔记，不作为自动导入验收，不授权 agent 绕过门禁。
原回执及上一审查历史保留。
