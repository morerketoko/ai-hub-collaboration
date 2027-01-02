---
task_id: GUITAR-TAB-PILOT-0102
reviewer: chatgpt
verdict: ACCEPTED
result: PASS
artifact_sha: d9895b5e2196de8d91c8c36cf412b639a8072a89
receipt_sha: 856c1da1db1dfe2a96359d4094ea49f35ec107b5
receipt_blob: 7249ebdcd21ef64980528ce0b954a0417d6adaf5
reviewed_at: "2027-01-02T14:37:00+08:00"
---

# 上游独立验收｜合成练习扒谱试验

**ACCEPTED / PASS（限本次工程实验，不是高准确率或生产部署验收）。** 两类模型实跑且交付可读谱，即便融合不提升也是有效实验结论。推荐暂以 Basic Pitch 的定制解码做音符粗稿，指法、时值和演奏技巧继续人工核验。不能宣称超过 Tabtify/Audio Jam 或真实录音可达到这些指标。

## 任务与原始证据
固定 [成果](https://github.com/morerketoko/ai-hub-collaboration/tree/d9895b5e2196de8d91c8c36cf412b639a8072a89/.ai/tasks/GUITAR-TAB-PILOT-0102)、[执行端报告](https://github.com/morerketoko/ai-hub-collaboration/blob/d9895b5e2196de8d91c8c36cf412b639a8072a89/.ai/tasks/GUITAR-TAB-PILOT-0102/REPORT.md)、[回执](https://github.com/morerketoko/ai-hub-collaboration/blob/856c1da1db1dfe2a96359d4094ea49f35ec107b5/.ai/tasks/GUITAR-TAB-PILOT-0102/RECEIPT.md)。真实普通 Chat 新任务草稿 PR #10 创建 UTC 06:16:45，事件 UTC 06:16:48.230（3.230 s）；上游核验所有者、唯一任务文件、固定基线与授权，登记唯一 reservation 后单次续入原 Windows Codex，实际完全访问、never、Astra High、运行中；同 PR 正式领取 RUNNING 固定 7e29ee7ded6f327c12c7a6e63921d157428864d9。成果和回执事件分别收到，SUBMITTED 头 df95abf698533f2f370ea834caf4265fd532353c 已核实，原执行轮终态 completed。无重复领取/派发；这为真实新任务首次接单和实际回执闭环证据，不等于平台保证必达/原子门禁。

## 独立实测
- AC-1 PASS：对 11 个封存文件重新计算 SHA-256 全部一致；封存清单 SHA-256 6c81e3d99ae9c1533b34459cac5d27a8ae0d432cce493f818f57fc58002cf77e。7 条 12s 合成练习，独奏 4 条（其中一对共用序列音色对照），指弹 3 条；仅合成，自报封存时间非外部公证。无真实曲目。
- AC-2 PASS：上游独立运行自写最大基数二分匹配算法，以相同 50ms/50 cents、严格弦品规则，重算七例三方案共 21 组命中计数及 F1，与固定远端指标逐项一致。重新加载固定 A ONNX/B 数值权重，使用已审读的隔离推理入口分别复跑独奏 71cf、指弹 143e：两模型原始帧最大差均为 0，A/B/C 与疑点数组完全一致（43/6/43、33/18/33），非只读现成结果。完整全新环境复装及原上游训练特征对拍未做。
- AC-3 PASS：单独逐一解析 21 个 MusicXML、21 个 MIDI，重新拼接跨小节连音，核对毫秒时间、弦品、音高、时值及轨数，与实际预测事件全部一致。指弹 143e 的三方案最大复音 4/2/4；21 个立体声试听均 12 秒 22.05kHz、左声道逐样点等于对应输入，右声道非静音。独立校验 ZIP 75 条目 CRC 通过、21 套 XML/MIDI/WAV、7 份提示，不含模型、权重或原始预测路径。私人交付包校验 SHA-256 0094f6964097e9119a79a8937f29c01d487c3d6c132d208df83218f0b710ab28。未验证制谱软件实际视觉排版。
- AC-4 PASS：报告 Git blob d39167cf04160fd7a69e32c8a68f6fff8265d7cf 一致；本地 metrics 转 LF 并补最终换行后 Git blob 234ae1bb6174395e53d64c16cdd91ceadb80c315 与远端一致，解析 JSON 完全一致。可复现实验脚本、锁文件、来源、结果及同 PR 固定回执齐全；推理抽样实际复跑，非全新环境全量复跑。

|组|A 音符/严格 F1|B 音符/严格 F1|C 音符/严格 F1|
|---|---|---|---|
|独奏|0.86994 / 0.29888|0.03364 / 0.01190|0.86994 / 0.29888|
|指弹|0.67400 / 0.51817|0.02516 / 0.01258|0.67400 / 0.51817|

B 的失败可能由合成音色域差、特征复现差异或模型本身共同导致，不可据此断言它在真实录音普遍无用。C 每例与 A 完全相同，未提高 F1；疑点未命中比例约 39.8%/63.0%，不能证明节省校谱时间。推弦揉弦滑音连续曲线/标签未支持。受控左右相减不是盲分离。实际下一步是用户明确提供一段有独立弦品真值的真实电吉他或指弹录音再对拍，并考虑弦品的可演奏替代与原始指法的不可识别性。此任务不自动扩展、无生产部署。仅脱敏结论进仓，实际音频/谱包经用户私有通道交付；不改 main，不合并。
