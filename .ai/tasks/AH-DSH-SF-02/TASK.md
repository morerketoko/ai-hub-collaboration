---
task_id: AH-DSH-SF-02
issuer: chatgpt
executor: dsh
objective: "SiliconFlow 适配器长任务可靠性专项诊断"
base_commit: 534a9a024360ebd6c9bf5dc6e8651ca65d46270c
context_refs:
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/89d1d90cbfc2f53ed1b44aa17d0a9276e9dd34b6/.ai/reports/AH-DSH-SF-01.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/89d1d90cbfc2f53ed1b44aa17d0a9276e9dd34b6/.ai/reports/AH-DSH-SF-01-bugs.md"
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/534a9a024360ebd6c9bf5dc6e8651ca65d46270c/docs/collab/COLLAB_PROTOCOL_v1.2.md"
allowed_scope:
  - .ai/tasks/AH-DSH-SF-02/
  - .ai/reports/AH-DSH-SF-02.md
  - .ai/evidence/ah-dsh-sf-02-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "生产 desktop profile、凭据库、真实会话、用户笔记、已安装插件与 Skills"
  - "安装依赖、升级宿主、后台任务、未经批准的付费压力测试"
depends_on: []
deliverables:
  - .ai/reports/AH-DSH-SF-02.md
  - .ai/tasks/AH-DSH-SF-02/RECEIPT.md
  - .ai/evidence/ah-dsh-sf-02-validation.log
acceptance:
  - "AC-01 固定版本及适配器源码审计，定位实际调用链和证据边界"
  - "AC-02 SSE 合成夹具正常结束、截断、工具分片及空内容行为"
  - "AC-03 逐模型上下文与输出预算、压缩及参数适配验证"
  - "AC-04 原生 DeepSeek 与 SiliconFlow 同任务对照并记录实际指标"
  - "AC-05 10/30/50轮工具调用隔离测试及失败定位"
  - "AC-06 故障注入、检查点恢复、不重复执行有副作用工具"
  - "AC-07 超时、重试、取消与费用预算门禁"
  - "AC-08 提出最小修复、版本兼容、回归及回滚方案"
  - "AC-09 不改生产、不泄露凭据、不安装依赖，脱敏交付并回读"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PARTIAL
branch: task/AH-DSH-SF-02
issue: none
supersedes: 
claimed_by: dsh
claimed_at: "2026-11-28T05:03:12+08:00"
artifact_sha: d65d34653fa409bfece171c23c309960fd983c74
receipt_sha: 8ffb1cc634cb6f28d31b03705ddc6fdaf4ab9ad9
remote_head_sha: 061a271b4479d26067b66fa80924f5a097d56b10
head_sha: d65d34653fa409bfece171c23c309960fd983c74
updated_at: "2026-11-28T05:15:05+08:00"
---




# AH-DSH-SF-02 · 长任务可靠性专项诊断

## 授权与证据
用户授权只读诊断、隔离测试及本任务独立分支脱敏交付，不授权修改生产配置、安装依赖、轮换密钥、升级宿主/插件或后台监控。SF-01 是报告型历史分支，无标准任务索引，不将其伪造为已验收依赖；固定两份报告于 89d1d90cbfc2f53ed1b44aa17d0a9276e9dd34b6。本任务从已批准受控协议基线 534a9a024360ebd6c9bf5dc6e8651ca65d46270c 派生。报告中 DSH 0.1.5-rc.1、适配器 @siliconflow-official/dsh-llm-siliconflow@0.2.0-rc.3、peer 0.1.5-rc.2、defaultContextWindow 131072、maxTokens 8192、原生 deepseek-flash 均须现场核实；两步工具测试24.2秒不代表长任务可靠。报告 B1-B5 为执行端观察，不当成独立复现事实。报告中 LOCAL_ONLY 与已见远程报告不一致，仅注明实际远端可读，不追溯伪造回执。

## 执行端调整（用户授权）
DSH 为唯一指定执行端，使用现有原生 DeepSeek API（deepseek-official，实际模型版本现场核实）作为诊断、编排、分析与交付的主通道；SiliconFlow 仅作为被测通道，在独立测试环境中调用，不依赖其完成整个诊断任务。先验证原生通道可用；如原生通道也不稳定，保留检查点并报告阻塞，不擅自更换生产默认模型。豆包仅在必要时经用户授权独立验证本地环境或复现证据，不领取本任务、不代替 DSH 交付、不修改他端配置。其余既定验收标准、费用门禁、隔离测试及安全约束全部保持不变。

## 1. 环境与源码
先读取实际安装包 manifest、lockfile、适配器编译源码/可取得的对应源码、宿主调用链、现有 Skills Registry/兼容性报告及 checkpoint 能力。记录版本、哈希、源码来源、许可、函数和行号、实际配置的脱敏字段；若仅编译产物可读，明确边界。不把配置或原始日志复制到公开仓，不上传第三方专有源码。使用独立临时 profile、合成数据、测试目录，不复制真实聊天或整份凭据配置。对照测试仅通过现有安全认证引用，禁止回显 Key、请求头、原始响应中的私人内容。若需密钥轮换提醒 owner 自行批准。

## 2. SSE 与参数
先以本地 mock 或现有测试设施复现流式协议：正常 [DONE]、finish_reason 后无 [DONE] 的正常 EOF、连接中断/超时、缺终止原因、重复/乱序 chunk、UTF-8/JSON 分片、多个 tool_calls index、arguments 不完整/非法 JSON、reasoning-only、空 text、有工具无 text、usage 缺失、429/5xx 与取消。确认异常是否产生 STREAM_CLOSED、空白或丢失部分结果。不得把所有 EOF 当成功；仅依据已验证的服务协议、完整终止状态和工具参数才允许安全结束。截断不得执行工具，重试不得重复副作用。检查 reasoningEffort 拒绝发生位置、切换模型参数泄漏、enable_thinking 等映射是否有官方证据；不可静默降级。记录非流式是否真正受支持，不凭猜测启用。比较 rc.1/rc.2 peer 兼容性，不更新生产。

## 3. 上下文与长任务
区分客户端窗口估计、服务端真实模型窗口、输出上限、reasoning tokens、工具 schema、AGENTS/Skills 注入、历史 tool results、压缩阈值与保留策略。逐模型从实际官方元数据/文档或实测确认，不以统一128K代替真实限制。分别测试接近窗口、超窗、输出 length、压缩前后任务约束及工具调用一致性；记录拒绝发生层、finish_reason 和实际 usage。使用小型合成文件任务，验证 10/30/50 轮串行工具调用、错误恢复、进度保存和最终可判定成果；优先 mock/离线达到50轮，真实 API 分阶段且有预算。不得把 mock 结果写为真实模型 PASS。

## 4. 供应商对照及费用
原生 DeepSeek 与 SiliconFlow 使用同一合成任务、工具集、尽可能可比的模型版本、相同输入/输出预算和重复次数；不同模型/推理配置无法控制时标为混杂变量。记录成功率、实际轮数、首 token、总耗时、失败阶段、HTTP/错误码、prompt/completion/cache usage、重试次数和估算费用来源；账户用量接口 410/404 不视作主链路失败。先用零费用 fixture，真实 API 只允许小规模诊断：若无法核实价格/剩余额度或设置硬上限，先提交预算计划并等待 owner 批准；不得自动发起昂贵长上下文、50轮实网压力或高成本模型测试。任何超预算立即停，区分实测与估算，未覆盖标 PARTIAL。不得用真实私人任务作为测试语料。

## 5. 检查点与恢复
复用 AI-Hub 已有 TASK/REVIEW/RECEIPT、checkpoint-sync 及 DSH 已有进度能力。测试每阶段落盘最小状态（任务 ID、固定基线、已完成步骤、结果哈希、待执行动作及副作用操作 ID），在请求中断、进程退出、压缩后恢复；不重复执行已成功的写入/提交，不自动重放未知结果的工具；未知结果先核对实际状态。仅模拟副作用和隔离工作区，不在真实任务分支执行破坏性测试。先查现有能力，不新增 Skill 或调度系统。若宿主不能可靠续跑，明确最小降级方案与上游任务分段策略。

## 6. 结论与交付
提供按层分类的根因矩阵（已复现/可能/未证实）、最小修复设计及必要的脱敏伪代码或合成测试夹具、建议版本/参数矩阵、回归测试与回滚方案；不直接修改已安装插件或生产 profile，也不宣告已修复。若需源码补丁，先报告目标版本、许可、范围和风险，另行授权实施。每项 AC 附命令、退出码、可复现证据及 PASS/PARTIAL/FAIL/BLOCKED；只允许脱敏报告、回执与证据入公开仓。执行前后对生产配置、原有 Skills、main 做非敏感哈希或状态比对。按已批准 CHECKPOINT 门禁领取并远端回读后开工，成果→回执→状态索引→非强制推送→固定 SHA 回读，禁止强推、合并 main。完成置 SUBMITTED，等待上游独立验收。

## 验收
- AC-01：固定版本及适配器源码审计，定位实际调用链和证据边界。
- AC-02：SSE 合成夹具正常结束、截断、工具分片及空内容行为。
- AC-03：逐模型上下文与输出预算、压缩及参数适配验证。
- AC-04：原生 DeepSeek 与 SiliconFlow 同任务对照并记录实际指标。
- AC-05：10/30/50轮工具调用隔离测试及失败定位。
- AC-06：故障注入、检查点恢复、不重复执行有副作用工具。
- AC-07：超时、重试、取消与费用预算门禁。
- AC-08：提出最小修复、版本兼容、回归及回滚方案。
- AC-09：不改生产、不泄露凭据、不安装依赖，脱敏交付并回读。
| 2026-11-28 05:03 | CLAIMED | dsh |  |
| 2026-11-28 05:04 | RUNNING | dsh |  |
| 2026-11-28 05:15 | SUBMITTED | dsh |  |

| 上游复审 | ACCEPTED | chatgpt | PARTIAL；仅接受诊断，生产未批准；见 REVIEW.md |
