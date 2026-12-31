---
task_id: SKILLS-ADAPTIVE-0101
issuer: chatgpt
executor: codex
objective: "按需加载技能经验，保留必要约束，证据驱动非僵化改进"
base_commit: b924e136c80b1f0121a5aa8e2b0ebc20f7e6af82
context_refs:
  - docs/collab/COLLAB_PROTOCOL_v1.2.md
  - "https://github.com/morerketoko/ai-hub-collaboration/blob/24b62b853b7c18d68a35d525bd6d914241ed5105/.ai/reports/SKILLS-AUDIT-BV-1231.md"
allowed_scope:
  - .ai/tasks/SKILLS-ADAPTIVE-0101/
  - .ai/reports/SKILLS-ADAPTIVE-0101.md
  - .ai/evidence/SKILLS-ADAPTIVE-0101-validation.log
  - .ai/tasks/index.json
forbidden_scope:
  - main
  - "其他任务及自动化、私人内容、凭据、原始日志、绝对路径"
  - "受管及非自有技能、全局配置及权限修改、付费请求"
depends_on: []
deliverables:
  - .ai/reports/SKILLS-ADAPTIVE-0101.md
  - .ai/tasks/SKILLS-ADAPTIVE-0101/RECEIPT.md
  - .ai/evidence/SKILLS-ADAPTIVE-0101-validation.log
acceptance:
  - "AC-1 复用前次实际技能清单及回执，区分已装、启用、模型实际暴露/加载、真实触发及未知"
  - "AC-2 对硬约束、默认建议和条件参考分类，按需加载；保留安全、权限、来源、完整性和验收"
  - "AC-3 至少三项有代表性的自建高频技能隔离对照/消融，覆盖直接命中、显式选择、自然意图、近负例、组合和异常；真实模型与模拟分列"
  - "AC-4 仅有证据且回归通过的自有技能小范围实装，前后哈希和备份可回退；无证据不改"
  - "AC-5 公开脱敏证据、固定提交读回，main不变，其他任务不动"
sync_mode: CHECKPOINT
status: ACCEPTED
result: PASS
branch: task/SKILLS-ADAPTIVE-0101
issue: none
supersedes:
claimed_by: codex
claimed_at: "2027-01-01T05:21:13+08:00"
artifact_sha: 04ea412da3c7f2e91b1ef3f2b2b3cfd8c23a95d8
receipt_sha: 096483e22061b114be52082dec09f8e6ec91e7c3
remote_head_sha: 096483e22061b114be52082dec09f8e6ec91e7c3
head_sha: 04ea412da3c7f2e91b1ef3f2b2b3cfd8c23a95d8
updated_at: "2027-01-01T05:35:37+08:00"
---


# SKILLS-ADAPTIVE-0101 · 按需加载技能经验，保留必要约束，证据驱动非僵化改进

## 目标

按需加载技能经验，保留必要约束，证据驱动非僵化改进

## 范围

- 允许写：.ai/tasks/SKILLS-ADAPTIVE-0101/、.ai/reports/SKILLS-ADAPTIVE-0101.md、.ai/evidence/SKILLS-ADAPTIVE-0101-validation.log、.ai/tasks/index.json
- 禁止写：main、其他任务及自动化、私人内容、凭据、原始日志、绝对路径、受管及非自有技能、全局配置及权限修改、付费请求

## 验收标准

| 编号 | 条目 | 判定方式 |
|---|---|---|
| AC-1 | （见 frontmatter acceptance） | 命令 + 退出码 + 回读 |

## 交付物

- .ai/reports/SKILLS-ADAPTIVE-0101.md
- .ai/tasks/SKILLS-ADAPTIVE-0101/RECEIPT.md
- .ai/evidence/SKILLS-ADAPTIVE-0101-validation.log

## 状态记录

| 时间 | 状态 | 执行端 | 备注 |
|---|---|---|---|

## 单次明确授权与执行边界

手动领取、回读后开工，使用既有 Windows Codex 会话；本轮实际权限须符合用户指定的完全访问、无需审批，否则停止本地业务写入。不加入自动任务队列。当前前置核验结果可复用，不重复盘点无变化的旧成果；任务 id 不变。

用户要求检查技能作为可按需调用的外置经验、思路参考而非僵化流程。先把该经验作为待验证假设，不机械删除 MUST/必须或弱化安全、权限、来源、数据完整性、验收和明确用户要求。分类默认建议、条件参考、必要硬约束；针对任务意图选最少足够技能，允许复杂任务组合，长参考渐进加载，触发描述包含适用边界与近负例。对实际启用、所有权清晰的自建高频技能，依据隔离对照、可验证缺陷和回归结果作有限改进；先副本、逐文件备份、预后哈希、回滚和独立验收。未找到证据不改。以实际模型的原生调用证据与可见/加载字段区分纯静态判断；无真实环境或会产生额外费用时报告未知，不冒充实测。前次教材合订修复保留。

不得改受管、第三方、归属不明的技能；不得修改全局配置、权限、正式笔记或账户数据、其他协作任务或生产同步。既有 Skills 写作模板仅在确认自有且验证有收益时修改。不得向公开仓上传私人 Skill 原文、私有能力名称、安全敏感配置、凭据、绝对路径、截图或会话/原始日志。公开材料仅作脱敏结果；真实安装改动及带私有信息的证据保留本机。只在本任务分支同步，按既有状态机提交回执并核查固定 SHA，不变更 main。
| 2027-01-01 05:21 | CLAIMED | codex |  |
| 2027-01-01 05:22 | RUNNING | codex |  |
| 2027-01-01 05:29 | SUBMITTED | codex |  |
| 2027-01-01 05:35 | ACCEPTED | chatgpt | 独立读取固定 SUBMITTED 头 8e5bfd440f5132d64e06d5642750977b63c48fc0，核对领取、启动、成果、回执、提交五级链及白名单五条变更路径，历史扫描通过、main 未变。独立再读当前三个自有入口和两份新增参考的安装/候选/备份摘要，逐项匹配（新文件原备份不存在）。差异确认活动历史范围显式限定，关键实机权限、任务结束不等于通关、验收与失败防护保留；合书按实际目录行数计页，关键原页及验收约束保留；低干扰改为按任务选择可用入口而非逐级机械试遍，仍保留权限和前台限制。现场只读宿主清单 264 注册、260 启用、0 错误，prompt-input 预览 254 个入口，三目标名称可见，但其描述未出现在本次初始预览；不等同实际模型加载或触发。复制测试与备份至独立目录后复跑备份静态覆盖 2/18、候选 18/18、遮去参考 15/18、现装 18/18；属于设计的文本检查而非真实回答质量、召回率或推理能力评价。隔离安装、幂等、三个逐项恢复、变动拒绝写入均通过；实际合订脚本哈希仍等于前次通过版本，9/9 合成PDF用例再次通过（26册分组正文第4页、无分组第3页，原输入不变）。前后入口字符数34340→29118，减少15.2%；新增参考仍保留经验，总文件内容未同比缩减，不能宣称实际模型上下文或token节约。AC1–AC5 按约定有限修改、隔离验收范围通过，正式接受本轮小范围安装，真实模型自动调用、输出质量、跨会话新版本加载及其他技能不作已验结论；没有付费请求或生产数据写入。 |
