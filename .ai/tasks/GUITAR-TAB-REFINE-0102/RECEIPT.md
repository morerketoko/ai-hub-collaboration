---
task_id: GUITAR-TAB-REFINE-0102
executor: codex
status: SUBMITTED
result: PASS
base_sha: 106bf2f5b267da7b3eb8b5b2966e31b26a6d899f
artifact_sha: 0a70d5bda3a4cd1c3bc0e91276d8e27f4a2e51cd
remote_head: 0a70d5bda3a4cd1c3bc0e91276d8e27f4a2e51cd
branch: task/GUITAR-TAB-REFINE-0102
submitted_at: "2027-01-02T15:07:26+08:00"
sync:
  local_commit: true
  remote_push: true
workspace_state: clean
---

# GUITAR-TAB-REFINE-0102 回执

## 1. 结论

合成工程实验自检 PASS，申请序独立验收。相对 A0，两类音符和严格弦品宏 F1 上升，指弹漏音从 13 增至 20，指法置信度仍不可靠。

## 2. 验收

| 条目 | 自检与边界 |
|---|---|
| AC1 | 前轮已验，44 项旧文件哈希不变。7 条旧开发样本逐音复现 A0，另封存 12 条独立基础练习。配置冻结后执行一次留出评分 |
| AC2 | 13 种固定对照和消融，同集同窗。独奏 F1 0.89391→0.99765，指弹 0.68986→0.84836。未外推真实曲目 |
| AC3 | 首选、备选、按时间复听提示。严格 F1 分别 0.52842 和 0.69585。保留复音与技巧误检数据，未测人工工时 |
| AC4 | 已执行上游特征与模型逐帧诊断，专模未强行融合。24 套本地 MusicXML TAB、MIDI、对齐试听均通过解析检查，12 张候选表，交付包 89 项完整性通过 |

## 3. 改动

同任务目录内的脱敏代码、封存摘要、指标、方法、报告、回执与状态。没有公开素材、谱例、权重或原始日志。

## 4. 证据与命令

[报告](REPORT.md) · [方法](METHOD.md) · [指标](metrics.json) · [逐帧诊断](diagnostic.json)。分阶段运行 prepare、reference、holdout、refine dev、assess dev、locked freeze、locked predict、assess test、deliver、audit，最终均退出 0。独立空副本入口为 `python -B reproduce.py <上轮本地目录>`，需要可用的旧版隔离环境和 GitHub 代码只读入口。执行端未在空机重新安装。

## 5. 成果

固定成果 0a70d5bda3a4cd1c3bc0e91276d8e27f4a2e51cd。远端指标文件对象 3dd623adb669808b3746dae0b1c1afa8bbdc9fa2，与本地一致。

## 6. 局限

缺真实录音、专业制谱器显示、商用对标、真人手型验证和私人接收确认。测试只有基础练习。未进行部署。

## 7. 待复核

建议抽算 23b88d00 及 2f680fa6，另在授权本机目录查验候选、保留低音与复音的代价。不要在已评分目录重跑。

## 8. 同步

CHECKPOINT，沿原草稿 PR #11。上述远端头取自回执提交前。未合并，未改索引或其他任务。
