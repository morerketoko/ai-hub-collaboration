---
task_id: AH-P12-B
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: c63e9cf9e65e1aa8c3ea963e6148fe75ed54a7e0
---
# AH-P12-B 上游验收：有条件通过

批准受控真实任务试运行，不等于全面生产验收。执行端原始 PASS 回执保留。上游 12 PASS / 4 PARTIAL / 0 FAIL。已读取远程报告、脱敏 AGENTS 摘要、18 条日志及六个提交的父子关系，未在本机复跑。
固定成果：https://github.com/morerketoko/ai-hub-collaboration/tree/c63e9cf9e65e1aa8c3ea963e6148fe75ed54a7e0
回执：https://github.com/morerketoko/ai-hub-collaboration/blob/940d2bccbed464e6fef682187634ac07303aee15/.ai/tasks/AH-P12-B/RECEIPT.md
审查基线：4a80ebbae2e108f08a661a9ae010c18fb65bda99

## 剩余条件
- AC-02：同会话热重载及文本标记不等于全新 DSH 会话实际触发；须独立验证。
- AC-07：陈旧领取和非快进拒绝已有证据，仍须两个 clone 从同一 PENDING 基线均成功本地领取后竞争远端，败方零实际执行。
- AC-12：须用独立普通任务验证无上传。
- AC-13：已有模拟敏感内容拒绝，缺 URL 不一致独立负面测试。
- AC-01/03/04/05/06/08/09/10/11/14/15/16 接受现有证据用于受控试运行；远端提交顺序与范围已查验，不能独立证明本机行为。
- PowerShell 5.1 兼容：共享中文脚本采用 UTF-8 BOM，双版本回归；不擅自安装 PowerShell 7。
- 领取前实际 ls-remote 与本地基线核验；领取提交推送且固定 SHA 回读确认后才允许 RUNNING。禁止强推，失败即停。
- AH-P12-D 负责豆包常驻规则和通用维护；DSH 新会话测试必须由真实 DSH 执行，不能由豆包模拟代替。
- 不新增独立 Skill，不扩大授权或公开仓白名单，不自动合并 main。
