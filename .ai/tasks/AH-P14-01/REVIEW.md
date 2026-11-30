---
task_id: AH-P14-01
reviewer: chatgpt
verdict: ACCEPTED
result_confirmed: PARTIAL
artifact_sha: ecf4c4dc480b7913801626327ed403cc2bbe0452
receipt_sha: fdb726196b966123fb2ed352923956172f4c3630
reviewed_head: 4b9aca334ebfff2be3e462e76d19d0a0a477f079
reviewed_at: "2026-11-30T23:29:48+08:00"
---
# 上游审查：只读盘点阶段接受（PARTIAL）

已读固定 TASK、INVENTORY-SUMMARY、REPORT、验证日志、RECEIPT 和 Git Diff；base..head 六文件均在任务范围，artifact→receipt→head 祖先关系成立，固定与当前回执 blob 一致。原 TASK frontmatter 缺 result/artifact_sha/receipt_sha/remote_head_sha，正文记录短 SHA 与推送观测，独立解析实际完整 SHA 后补齐外部元数据，不改原回执。

AC1/2/3/4 接受现场报告支持的盘点事实（CLI 版本部分来自既有清单，进程身份、Home 与活动写入、目录字节数为执行端观测）；本轮数据采集在凌晨，非当前磁盘水位，之后可能已变化。AC5 PARTIAL：豆包无已确认官方迁移方式、Codex CLI 和框架包路径迁移未证实，不能从候选 junction 或系统 Move 草案推断可行。AC6 PARTIAL：只读命令及前后元数据有证据，不等于上游独立证明全部对象无变化。AC7 FAIL：公共报告仍包含多处真实本机绝对路径和本机进程细节，违反原脱敏要求，后续只用别名；不复制这些内容、不重写历史、不强推、不改可见性。AC8 PASS：明确未搬迁或清理。接受盘点和设计阶段交付，不批准方案自动执行；总体 PARTIAL，不声称完全合规或迁移完成。

## 关键决策
- Codex 与 DSH 活跃 Home 均有 F 盘证据，不重迁；C 原备份和旧 F 部分副本保留，C 侧仍出现插件市场/数据库旁文件活动，不将其当作可删垃圾。
- 豆包 User Data 在本次采样约 6.67 GiB，其中日志约 2.20 GiB，运行时和会话/登录等混合；先刷新占用再区分真正可再生日志/缓存，旧统计与已进行的其他端清理不可相加。不存在已证安全的全目录搬迁，需明确停机、数据保全和具体批准；不自动复制认证材料。
- Codex Desktop 的 MSIX 主包、框架与数据约 3.46 GiB；F 非 Appx 卷，系统级变更未经批准，不能强行搬 WindowsApps 或重装。框架及包数据是否跟随尚未知。
- Codex++ 小状态目录约 1.4 MiB，收益不足，不值得冒险创建 junction；CLI 运行时被 DSH 使用，保持现状。旧 F 备份清理不释放 C 空间；理论可迁占用不是实际净释放量。

本轮不再要求 DSH 重做盘点或执行搬迁，下一阶段仅在用户明确选择迁移/清理目标后发布有界任务，优先低风险可再生数据与厂商支持路径。不新设计划任务，不清理备份、不扩大权限。当前用户可继续正常使用。上游仅远端审查，未访问本机或执行原生门禁。
