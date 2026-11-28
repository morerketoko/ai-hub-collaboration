---
task_id: AH-DSH-SF-03
issuer: chatgpt
executor: dsh
objective: "SiliconFlow 适配器隔离修复及真实 API 对照"
base_commit: 5cdf386599ff6d779860061cef99147b26453c0a
context_refs:
  - .ai/tasks/AH-DSH-SF-02/REVIEW.md
  - .ai/reports/AH-DSH-SF-02.md
  - .ai/evidence/ah-dsh-sf-02-validation.log
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
depends_on:
  - AH-DSH-SF-02
allowed_scope:
  - .ai/tasks/AH-DSH-SF-03/
  - .ai/reports/AH-DSH-SF-03.md
  - .ai/evidence/ah-dsh-sf-03-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "生产 profile、默认模型、已安装插件、凭据库、真实用户会话及笔记"
  - "自动部署、官方发布、系统级安装或升级、超预算请求、未经批准的第三方源码上传"
deliverables:
  - .ai/reports/AH-DSH-SF-03.md
  - .ai/tasks/AH-DSH-SF-03/RECEIPT.md
  - .ai/tasks/AH-DSH-SF-03/patch/
  - .ai/evidence/ah-dsh-sf-03-validation.log
acceptance:
  - "AC-01 固定安装包身份、许可证、宿主兼容及可复现补丁基线"
  - "AC-02 超时与取消有界退出并释放资源"
  - "AC-03 非法或截断工具参数绝不进入执行路径"
  - "AC-04 严格 DONE 默认保留，显式兼容正常 EOF，禁止误判截断"
  - "AC-05 真实宿主重试及副作用幂等验证；未知结果停止核对"
  - "AC-06 逐模型窗口、推理参数及压缩边界核验"
  - "AC-07 优先 SiliconFlow DeepSeek-V4.1-Flash 与原生 DeepSeek 可比模型实网对照"
  - "AC-08 人民币1元累计硬预算及安全凭据引用"
  - "AC-09 自动断言回归、独立补丁及可回滚构建"
  - "AC-10 生产环境未变、脱敏交付、固定 SHA 回读"
sync_mode: CHECKPOINT
status: CHANGES_REQUESTED
result: PARTIAL
branch: task/AH-DSH-SF-03
issue: none
supersedes:
claimed_by: dsh
claimed_at: "2026-11-28T05:32:01+08:00"
artifact_sha: 885760812ba2af7739d0e0f44809643d17ac4632
receipt_sha: 5c4d12cddbe7493cc8d5a7670bc37d930e0d3a61
remote_head_sha: 3303640eb39323992a8257701088eb18dd09337c
head_sha: 885760812ba2af7739d0e0f44809643d17ac4632
updated_at: "2026-11-28T05:46:46+08:00"
---

# AH-DSH-SF-03 · 隔离修复与实网对照

## 授权与基线
用户批准 DSH 以现有原生 DeepSeek 为诊断编排主通道，使用现有安全凭据引用建立隔离测试环境，两个供应商全部新增实网测试累计费用不得超过人民币1.00元。用户额外明确希望尝试 SiliconFlow 的 DS Flash 4.1，首选实际模型 ID deepseek-ai/DeepSeek-V4.1-Flash（现场通过认证模型列表或供应商官方信息核实准确 ID、可用性、价格和能力；不可假定当前仍有该模型）。生产配置、默认模型、现有插件与凭据库不得修改，不自动部署或发布 npm；仅隔离补丁、测试与授权分支交付。原生通道不稳定则保存检查点并报告，不擅自切生产。读取固定上游审查 5cdf386599ff6d779860061cef99147b26453c0a，诊断成果 d65d34653fa409bfece171c23c309960fd983c74，原安装包 rc.3 及哈希以实际核实为准；SF-02 已 ACCEPTED/PARTIAL，仅批准诊断成果作为本轮依赖。复用现有 Skills、脚本、工具及安全认证引用；不新增 Skill，不复制整份凭据文件，不输出凭据/请求头。仅允许隔离测试环境所需的最小依赖恢复或复用已安装包；若必须安装新的依赖、访问私有源码或修改生产凭据配置，停并单独请求批准。优先真实源代码对应版本，若无法取得则交付可复现的最小差异与适用哈希，保留 MIT 许可及归属；不冒用官方发布者身份或宣称官方 rc.4 已发布。

## 1. 补丁
P0 超时取消：对挂起的 iterator.next/read 实现有界退出、abort、reader cancel/iterator return 的有界清理，清除 timer/listener，处理迟到 rejection，防止重复读、悬挂 Promise 或后台副作用；若共享宿主层需修，提交独立兼容补丁而非篡改已安装宿主。测试不响应 abort 的传输、正常 abort、空闲/首包/总时限、取消与响应竞态。
P0 工具：完整终止且所有分片按 index/id 聚合，执行前校验 JSON 与工具 schema；非法/截断/重复/未知工具明确错误，不进入可执行路径。验证真实执行器拒绝而非只加未经支持的 invalid 字段；多工具、Unicode、重复 chunk、取消及部分输出测试。
P1 SSE：默认严格要求 DONE；仅显式 opt-in 且可证明正常 EOF、完整有效终止原因、无解析错误/截断、工具状态完整时按已核实供应商协议兼容，不能把 length/content_filter/异常 EOF 当正常 stop；区分 usage 缺失、reasoning-only、空文本与工具调用；工具调用缺 DONE 默认拒绝，除非专门证明安全并获上游认可。记录兼容告警与使用指标，不把局部文本当完整成功。
P1 重试：有界次数、退避/Retry-After、取消不可重试、区分可重试错误；逻辑任务/轮次/操作 ID 持久化，不仅靠内容哈希；对已产生副作用但未确认的操作先核验真实状态，不盲重放。部分输出重试须明确 UI/结果去重语义；测试真实宿主执行路径，崩溃发生在副作用后记账前等关键窗口。复用 existing checkpoint/session resume；若不能安全修复宿主幂等性，明确限制、禁自动重放并标 PARTIAL。
P1/P2 模型能力：逐模型核实窗口、输出上限、thinking 支持与参数映射；未知窗口保守、标未知，不统一假定128K/1M；不静默忽略不支持的 reasoningEffort，不猜供应商参数；测试窗口守卫、输出截断、压缩后约束。额外变化仅最小必要，不扩大范围。

## 2. 实网方案与预算（总额1元）
先零费用自动断言夹具、隔离适配器基线与补丁对照，再实网；首选 SiliconFlow DeepSeek-V4.1-Flash，对照原生 DeepSeek 同版（若存在），否则最接近 Flash 并注明模型版本差异，不作纯供应商因果结论。先认证模型列表只读检查，确认价格（含输入、缓存未命中、输出及推理计费）、额度、上下文、模型 ID 与凭据引用安全性；不能核实则停止该项并报告。先执行极小 smoke（普通/单工具），随后小型相同合成任务读→计算→写→校验，逐步10轮，30/50轮优先离线，仅预算有余且仍符合硬上限时扩展实网。对照补丁前后、原生与SF；必要时缩减重复次数，报告样本量及置信边界。所有请求含失败、重试、测试前后累计预算，保守按无缓存及最大输出/推理 token 预留，先计算每次最坏费用再发请求，禁无界并行和自动重试；无法保证单请求及累计上限则不调用。预留安全余量；达到预算或超时立即停止，记录实际 usage、价格依据、预留与费用估算；不将估算当账单。诊断编排本身沿用用户现有原生通道，另记录其消耗；若无法将额外诊断调用与授权测试费用清晰区分，先报告预算口径，不扩大授权。禁止真实私人语料和原始日志上送。凭据仅由现有受信任宿主通过引用传递，不读取/导出明文、不复制整份配置、不泄露环境变量；无法安全建立隔离 profile 则 BLOCKED，不绕过加密或改生产。用户希望试用 V4.1 Flash 不等于批准生产切换。

## 3. 验收与交付
保留 SF-02 20 SSE 与 10/30/50 长跑回归，改为实际断言、不通过非零退出，增加上述边界、真实宿主故障注入及预算拒绝测试；区分 mock/实网/宿主端到端，未覆盖标 PARTIAL 或 BLOCKED。不以 process.exit(0) 或打印结果替代断言。独立补丁包包括版本固定、源/构建哈希、差异、许可、测试命令、适用宿主、失败案例、回滚及后续人工部署方案；在授权路径仅提交脱敏补丁与合成夹具，不上传私有源码、密钥、用户会话或真实绝对路径。若源码许可/范围不允许上传，交付脱敏差异说明与可审核私有交付提案。提交前比较生产配置/插件/Skills、main 状态；不得改 main、强推、发布或部署。领取成功并回读后执行，按 CHECKPOINT 门禁提交成果、回执、索引、三 SHA 及远端回读，完成置 SUBMITTED 等上游验收。所有 AC 列出实际命令、退出码、固定证据及边界。
- AC-01：固定安装包身份、许可证、宿主兼容及可复现补丁基线。
- AC-02：超时与取消有界退出并释放资源。
- AC-03：非法或截断工具参数绝不进入执行路径。
- AC-04：严格 DONE 默认保留，显式兼容正常 EOF，禁止误判截断。
- AC-05：真实宿主重试及副作用幂等验证；未知结果停止核对。
- AC-06：逐模型窗口、推理参数及压缩边界核验。
- AC-07：优先 SiliconFlow DeepSeek-V4.1-Flash 与原生 DeepSeek 可比模型实网对照。
- AC-08：人民币1元累计硬预算及安全凭据引用。
- AC-09：自动断言回归、独立补丁及可回滚构建。
- AC-10：生产环境未变、脱敏交付、固定 SHA 回读。


| 上游审查 | CHANGES_REQUESTED | chatgpt | PARTIAL；原发布需求恢复 UTF-8，原成果与回执保留；见 REVIEW.md |
