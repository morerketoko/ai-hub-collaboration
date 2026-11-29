---
task_id: AH-DB-ROUTE-01
reviewer: chatgpt
verdict: UNBLOCK
reviewed_head: 5662f3787e5cd4efb59cb86c93e537556639fecc
---
# 解除 E_DEP：依赖以各自实时远端批准版本为准
本轮已逐一回读各独立分支 TASK：AH-SR-02 ACCEPTED/PARTIAL (artifact b5a725ac78463d68c1ac39284203489bd70f7936)，AH-P12-D ACCEPTED/PARTIAL (ff0815db0edb4b2b473a03493ea7024c57ab46a1)，KH-AUTO-01 ACCEPTED/PARTIAL (5d041dbdd3c5158e37416348f3c665caf576a74e)，KA-MAP-01 ACCEPTED/PASS (94ee904db866743f33314942423dadda1bccbbf8)。原分支内旧快照不代表当前状态。依赖实际已满足，恢复 CLAIMED；不要求重新执行前置任务。
领取端 doubao：先 fetch 并回读本任务最新头，核对四个依赖各自远端 TASK/REVIEW、固定批准成果 SHA 存在且未变更；复用 KL-INIT-01 已验证的仓库外临时物化任务根方式，将各依赖实际批准 TASK 原样取出，同一 taskctl start 校验通过后仅回写本任务生命周期。不得伪造 ACCEPTED、绕过门禁、复制他端任务进当前分支、修改共享脚本、合并 main 或强推。若真实依赖改变或仍不通过则 BLOCKED 并给具体错误。随后按原 TASK 执行低干扰 MVP，现有规则/技能优先，前台 GUI 非必要不用；不扩大授权，无额外付费，完成即停。公开仅脱敏证据。上游 API 未运行本机门禁。
