---
task_id: GUITAR-TAB-PILOT-0102
executor: codex
status: SUBMITTED
result: PASS
base_sha: fc0378f6a4bc710e9341f08b84e9a370831096f5
artifact_sha: d9895b5e2196de8d91c8c36cf412b639a8072a89
remote_head: d9895b5e2196de8d91c8c36cf412b639a8072a89
branch: task/GUITAR-TAB-PILOT-0102
submitted_at: "2027-01-02T14:33:17+08:00"
sync:
  local_commit: true
  remote_push: true
workspace_state: clean
---

# GUITAR-TAB-PILOT-0102 实验回执

## 1. 结论

执行端工程自检 PASS，申请签发端独立验收。合成样本中 C 未改善 A，B 表现很弱。没有商业对标、实际省时或真实录音效果结论。

## 2. 验收矩阵

| 条目 | 自检 | 证据 |
|---|---|---|
| AC-1 | PASS | 4 条独奏、3 条指弹，每条 12 秒，封存和评分核验通过。独奏含一对同源音色控制 |
| AC-2 | PASS | 两套独立权重及交叉规则共用同一测试集，另跑受控参考消除前后对比。两组 A/C 音符 F1 0.870、0.674，严格 F1 0.299、0.518 |
| AC-3 | PASS | 本地 21 套 MusicXML TAB 与 MIDI 逐音回读，声道对齐及非静音检查，7 份带秒、小节和拍的提示。未公开成品 |
| AC-4 | PASS | 原草稿 PR #10 的固定成果头、报告和指标对象已读回；提供脚本、来源摘要、锁文件与复跑说明 |

## 3. 改动

仅本任务目录的实验代码、依赖与来源摘要、报告、聚合及分例指标、任务状态和本回执。未改主分支、索引、服务或全局配置。

## 4. 执行与证据

- CPU，Python 3.12，隔离环境。依次执行 fetch.py、signals.py、predict.py、score.py、export_tab.py、verify.py，均退出 0。预测前完成封存。新空副本复跑命令为 `python -B replay.py`，未另做全新环境安装复测。
- 见 [REPORT](REPORT.md) 和 [metrics](metrics.json)。独立复算可从 71cf 入手，A 音符 F1 = 70/78，严格 F1 = 26/78。C 疑点未匹配错误的数量为独奏 88、指弹 136。技巧与连续音高识别未提供，不计为正确。
- 上游可在本地按编号核对原始真值、预测与回读结果。公开分支没有音频、谱例、真实路径、环境、模型或原始日志。

## 5. 成果

固定成果 d9895b5e2196de8d91c8c36cf412b639a8072a89。本回执前远端与之相同。

## 6. 未验证

真实录音、通用盲分离、原训练环境数值等价、人工校谱耗时、制谱软件视觉排版及私人收件均未验证。

## 7. 独立验收建议

按固定脚本重算一例；若可用已授权的本地入口，另查同音异弦的复音和时值。后续实录测试需要有来源和独立指法标注的样本。未批准生产部署。

## 8. 同步

CHECKPOINT。沿用原 PR #10，领取、启动、成果均已推送并回读。Signal 送达和独立验收需序确认。
