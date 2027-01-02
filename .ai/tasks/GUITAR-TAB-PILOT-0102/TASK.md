---
task_id: GUITAR-TAB-PILOT-0102
issuer: chatgpt
executor: codex
objective: "实测电吉他 Solo 和指弹吉他音频转六线谱，找出比单模型更准确或更省校谱时间的可复用方案。"
base_commit: fc0378f6a4bc710e9341f08b84e9a370831096f5
context_refs:
  - https://github.com/morerketoko/ai-hub-collaboration/blob/fc0378f6a4bc710e9341f08b84e9a370831096f5/docs/collab/COLLAB_PROTOCOL_v1.2.md
  - https://github.com/morerketoko/ai-hub-collaboration/blob/43e40dc76be1409ff5f86d81485de76d460b2bc4/.ai/tasks/AH-P12-D/CHATGPT-PROJECT-INSTRUCTIONS.md
  - https://github.com/ErenReyhanlioglu/Guitar-Transcription/tree/ec63f36b3329020211665ae4be18a949647edf8f
  - https://github.com/ErenReyhanlioglu/Guitar-Transcription-Weights/tree/a03b4470a69bffa7799b1926da8eea21b5d3c204
  - https://github.com/spotify/basic-pitch/tree/fa5997af0a8210982619003269994a1be25eddf3
allowed_scope:
  - .ai/tasks/GUITAR-TAB-PILOT-0102/
forbidden_scope:
  - "main、其他任务与分支、强推、合并、改权限或全局配置、收费、私人材料外发"
  - "抓取受保护曲目、扫描个人曲库、公开音视频/谱例/模型文件/原始日志/本机路径"
depends_on: []
deliverables:
  - ".ai/tasks/GUITAR-TAB-PILOT-0102/REPORT.md + metrics.json + 可复现实验脚本及说明（脱敏）"
  - ".ai/tasks/GUITAR-TAB-PILOT-0102/RECEIPT.md，固定成果 SHA、命令、结果、局限"
  - "本机独立实验目录保留可编辑六线谱、试听对照、疑点清单，私下交付"
acceptance:
  - "AC-1 两类样本独立计分，有可追溯真值，区分实录和合成。"
  - "AC-2 同一测试集实际跑通基线、吉他专模和交叉校验，报告增减与失败。"
  - "AC-3 两类均导出真实弦品六线谱、回读校验并提供带时间的校谱提示。"
  - "AC-4 可复现、可独立核验、同一草稿 PR 回执，明确适用边界。"
sync_mode: CHECKPOINT
status: SUBMITTED
result: PASS
branch: task/GUITAR-TAB-PILOT-0102
issue: none
supersedes:
claimed_by: codex
claimed_at: "2027-01-02T14:20:21+08:00"
artifact_sha: d9895b5e2196de8d91c8c36cf412b639a8072a89
receipt_sha: 856c1da1db1dfe2a96359d4094ea49f35ec107b5
remote_head_sha: 856c1da1db1dfe2a96359d4094ea49f35ec107b5
head_sha: d9895b5e2196de8d91c8c36cf412b639a8072a89
updated_at: "2027-01-02T14:34:28+08:00"
---

# 电吉他与指弹六线谱对照实验

用户明确授权本次真实试验。请序（Dot）核对任务、授权、当前头、领取状态、去重记录及实际权限，安排一个合适的 Windows 桌面 Codex 会话执行一次。已有专用会话优先，避免干扰其他工作。请私下回报实际派发或阻塞。执行端可调整技术方案并说明依据。序按原 PR 回执独立抽查、复测和汇报。无需另开任务、部署服务或安装全局 Skill。

## 先做可运行的小实验

1. 查本机可用音频工具、缓存、CPU/GPU 和空间。在独立工作目录与虚拟环境内使用免费依赖、许可明确的公开代码和权重，记录版本与哈希。优先 CPU 可跑方案，避免重训、整库下载与收费 API。不执行未经检查的安装脚本或不安全反序列化。只使用本次明确提供或获准的本地样本。没有样本也直接开始，用可复现的基础练习和非曲目测试信号，预先生成独立弦品、起止时间、连续音高及技巧真值。不得外取受保护音乐或补全任何现有曲目。
2. 两组各至少 3 个独立短例，每例约 10–20 秒。电吉他覆盖快音、推弦/揉弦、滑音及清音与失真对照。指弹覆盖低音与旋律并行、分解和弦与延音、同音异弦。注明标准调弦、变调夹、音色生成方式，真实录音无可靠指法标注时只作定性试听。标注与评测分离，音频文件名和元数据不泄漏答案，预测端只看音频及公开演奏设置。禁止用输入 MIDI 代替转录。真值仅用于封存后的评分。纯合成可完成工程试验，实录泛化仍为未验证。
3. A 基线使用上列 Spotify Basic Pitch（Windows 可优先 ONNX）输出音符，加简单可演奏指法分配，固定规则与参数。B 使用上列 Guitar-Transcription + 匹配的 MIT 权重。参考 extract_features.py、配置和原解码，加载一个固定 fold 的 model_best.pt（只读 state_dict，weights_only=True），把逐帧结果合并成音符，校准无音类别、弦序和时间轴。不要下载整套训练集。C 保留 A/B 独立原始输出，按时刻和音高比对，结合弦冲突、把位移动与持续音检查，导出疑点和候选。仅在证据充分时改谱，按相同指标报告 C 相对 A/B 的收益或退化。不要用乐理猜测填补原音。
4. 任选一个有独立目标轨的合成混合例，对比直接转录混合音和先分轨再转录。已有可用分离器优先，备选 facebookresearch/demucs@e976d93ecc3865e5757426930257e200846a520a 的 htdemucs_6s。单吉他不强制分轨。资源受限可跳过此扩展并说明。备选 JackJamesLoth/Audio2Tab@a14d9988b3d686c381e6a8939795318b36a20afe 可直接出 GP5，外链权重与使用许可须先核实。若专模受阻，先完成基线、可编辑谱和量化评分，明确缺项，不空转。
5. 对每例报告音符 F1（起音 ±50 ms、音高 ±50 cents、一对一匹配，推弦以起音为准），严格弦品事件 F1（起音 ±50 ms 且弦号品号一致），漏音/多音、时值偏差、低音漏检、同弦冲突、运行时间。分组列样本量和均值。推弦、揉弦、滑音单独核对，连续音高与技巧标注分开，未支持项标 N/A。同音异弦的可用替代指法单列。清楚区分疑点数量、实际错误覆盖率、误报和真实人工校谱时间，未计时不声称节省时间。无同样本实测不得声称胜过商业产品。
6. 每组至少一个可回读 MusicXML TAB（含 string/fret 与时值）或 GP5，另附 MIDI、原音与预测回放对齐对照，按时间/小节标出需复听位置及原因。用解析器重开核对音符时间、弦品和复音，检查全静音、漏轨或错八度，报告至少一个有证据的难点。给出两类各自推荐与一条复跑命令。没有提升也可作为有效实验结论。

## 同步与验收

限同仓同分支同目录，按 v1.2 白名单、precheck、历史扫描、远端一致与快进要求同步脱敏脚本和汇总。领取后先同步并固定 SHA 回读，再启动。保留本机素材、权重与成品，仅经已有私下通道交付。先成果、后回执、再更新 TASK，复用原草稿 PR，不合并。部分成功如实列 PARTIAL，受阻写明具体原因与已完成证据。序独立抽算一例并检查谱文件后向用户汇报；没有收件凭据时不重复投递。
| 2027-01-02 14:20 | CLAIMED | codex |  |
| 2027-01-02 14:20 | RUNNING | codex |  |
| 2027-01-02 14:34 | SUBMITTED | codex |  |
