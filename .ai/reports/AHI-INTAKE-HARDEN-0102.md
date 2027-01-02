# AHI-INTAKE-HARDEN-0102 — 即时任务发现与去重验收
日期：2027-01-02（北京时间）。结论：通知 PASS，隔离去重 PASS，生产端到端 PARTIAL。

## 可核实改进
- 原来只订阅独立回执 PR，不会因普通 task 分支 push 唤醒。平台当前支持指定仓库的匹配 PR 事件；普通 push 仍以十分钟扫描兜底。
- 公开协作仓已派任务的 NO-ACTIONS 草稿 PR [#5](https://github.com/morerketoko/ai-hub-collaboration/pull/5) 00:14:14 UTC 创建，00:14:16.716 UTC 接收，延迟约 2.716 秒；原任务已处于 RUNNING，未重复派单；探针关闭、未合并。该数据只证明通知与一次无动作去重，不证明任意新任务从事件到执行的闭环。
- 已在普通 Chat 的 AI-Hub 全局协作指令和 AI Workflow 上游协作项目指令分别追加正式任务 PR 规则，保存后重新打开字段验证存在；保留原有指令和权限设置。版本化规则见同提交的 CHATGPT-PROJECT-INSTRUCTIONS.md。

## 隔离验收
| 项目 | 执行端报告 | 独立复测 |
|---|---|---|
| python -B prove.py | 83 项、8 组竞态、7 次强制退出 | 83 项、8 组竞态、7 次强制退出，45.03 秒，exit 0 |
| 两独立账本，无共享登记 | 反例产生两次模拟发送 | 复现 |
| 共用 SQLite 原子登记 / 独立账本加共享本地 bare Git ref | 至多一次模拟发送 | 复现 |
| 登记后退出、发送回执丢失、同编号换头、历史基线失效、撤销/期限模拟 | 不盲重发 | 复现 |
| 真实 GitHub CAS、实际桌面发送与权限、平台恰好一次交付 | 未测 | UNKNOWN |

复测代码 SHA256：lab.py 9c7f8896afc43242fd87a7e2e2ec80b8e13dc481b95e36e2fa1d5a8903609241；prove.py a69c1a8b1bf21c8fa898916f8dc1d0a657bad2318161c0d32fa4e048300dd2a7。复测使用独立临时实验副本、合成任务和本地 bare Git、原账本代码的隔离复制；无真实生产发送。实验报告与代码保留本机，公开仓只提交此脱敏验收摘要。

## 结论与边界
优先统一现有桌面投递入口，所有首次派发共享一个规范任务编号及原子登记；分离账本不可保证互斥。当前共用审查台账和单协调端可回读保守去重，尚未证明所有生产入口统一原子门禁，不宣称原子机制已部署或必达。登记/发送未知只查原记录和原会话，不重试。即使最后检查成功，任务仍可能换头，接收端须再次核对固定任务。首次真实新任务仍待端到端验证。在未核实真实入口前，不创建私有生产锁、不开新的同步服务、不改变既有知识同步拒绝结论、不调整已有权限。回滚：撤销发布规则的新增段落即可，保留已派任务及去重记录，不重放历史。

## 追加联调：制单、执行、验收及汇报（2027-01-02 08:54 北京）

| 环节 | 独立实际证据 | 判定 |
|---|---|---|
| 普通 Chat 不提示 PR 格式的盲测 | [#6](https://github.com/morerketoko/ai-hub-collaboration/pull/6)，一份合成 TASK，固定 0c0963d6b5f6330a46c55f033f0f590fa551dc79；标题、草稿、同仓分支、固定 SHA 正确。00:40:13Z 创建 → 00:40:14.927Z opened，约 1.927 秒；测试明确禁止执行，未派发，关闭未合并。 | PASS |
| 桌面执行指令加载 | 网页 Codex 全局指令保存回读，但桌面原会话首轮未自动加载，安全停下且无写入；按用户授权补充实际本机全局指令（旧内容保留、已备份）。同一原会话修复后自动加载及独立预览均命中，实际完整访问/never；无重复任务。 | PASS |
| 执行端同一 PR 回执更新 | [#8](https://github.com/morerketoko/ai-hub-collaboration/pull/8)，初始 b04da2476b9577c60777c803bbdef57ee64dc667；00:52:13Z 创建 → 00:52:15.668Z opened。执行端快进合成回执 82961db985aace3094c791ab12f74a2ed158761a；PR 服务端 updated_at 00:52:43Z → 00:52:44.768Z synchronize，约 1.768 秒。固定回执 blob c86d3ea52dee6d84f07865722650b01077bb5713，独立读回仅 TASK/RECEIPT，synthetic:true、dispatch_allowed:false，关闭未合并；未执行业务。 | PASS（合成传输） |
| 真实执行端回执与独立验收 | [#7](https://github.com/morerketoko/ai-hub-collaboration/pull/7) 真实 EDU-DIAG-0102 回执头 6c9da3f0ab8ada93c015a046b8769ece9f807a19；00:44:22Z 创建 → 00:44:25.040Z opened，约 3.040 秒。序实际独立复核 206 题/71 页结构、文件、计分、数值题样本，私下分别交付两包；[固定审查回执](https://github.com/morerketoko/ai-hub-collaboration/blob/6c81ddde4179cd1e2b4c1fc4e8beba26e1f21bdb/.ai/tasks/EDU-DIAG-0102/REVIEW.md) 已写回且独立读回。写回自身触发 #7 synchronize 00:51:09.373Z，证据阶段已终结，未重验、未重派。 | PASS（真实回执、独立验收与汇报） |
| 下一阶段自主推进 | 真实摸底卷任务下一步必须收到考生实际作答，不制造无意义续单。失败修订到再次执行的真实生产闭环尚无合适案例；隔离去重 83 项已通过，仍不声称跨入口生产原子门禁或恰好一次必达。 | PARTIAL |

已将执行端正式回执规则写入网页 Codex 全局指令及实际本机全局指令；生产同 PR 事件增加已知获授权任务回执路由。原十分钟扫描增加有界活跃任务回执对账，使用同一阶段去重；未建立第二轮询器、不更改旧知识同步门禁。测试 PR 均关闭未合并，真实任务相关 PR 保持草稿。本轮未改 main、未公开试题或私人文件。下一次真正需要修复/继续的已授权任务实跑时复核实际续单，不能保证平台绝对实时或无丢事件。
## 09:18 真实 PARTIAL 接棒验证

真实千问原任务 PR #9 的 GrayFace 阶段证据提交 1cfd87bfb3edc39097e7dc3996ac38989510edbb 后，GitHub synchronize 事件于 01:14:19.779Z 送达；随后阶段回执提交 93627ec4a01067b23bc6a5d09a89bf963b7e6277，于 01:14:52.546Z 收到第二事件。原 TASK/旧 RECEIPT 不变，实际新阶段记录位于原任务目录内，按阶段回执 blob 和成果 SHA 去重。

序读回真实证据及本机灰模图，私下交付用户，独立复算中性面部折角与 Blender 禁用自动执行重开检查。阶段判定 PARTIAL，固定 [独立审查](https://github.com/morerketoko/ai-hub-collaboration/blob/b29e1fd25d4c6151f404c4fbad05c094aa737f2c/.ai/tasks/QWEN-REFINE-0101/GrayFace/REVIEW.md) 已同步回读。审核提交自身触发 synchronize（01:17:46.981Z），没有重复审查或派单；保留旧候选。

依据用户已明确授权的有限持续精修，登记唯一下一步，确认原桌面会话空闲、先前真实完整访问/never，单次续接鼻尖与颏底局部修形；读取到真实新 turn inProgress，运行元数据 danger-full-access/never/Astra High 一致。已向用户汇报结果。此为真实有边界的 PARTIAL 回执 → 事件 → 独立评估 → 同一会话续修闭环，验证至后续实际运行，尚无后续修订终态证据。不涉及新人任务首次派发、平台原子必达或任意外部任务权限；后续仍凭实测去重、10分钟对账补漏。
## 09:30 真实续修终态与再验收

上述唯一续单实际完成两个有界候选，执行端同 PR #9 先提交 G7 证据 0bab61ee0da79be4af35bb4ca63f2bc39ba2258b（01:27:44.197Z 自动收到 synchronize），后提交固定 GrayFace-G7 回执 c43959f67a6caac5d10fa81a34d5cce4765da287（01:28:40.347Z 自动收到 synchronize），receipt blob 87cfe541ec4b5cc403a15b6b41ba908376017d01。序独立实图、Blender 安全重开、几何与形态相对位移复核、私下交付图像，正式阶段 PARTIAL 审查 [04ad5c7](https://github.com/morerketoko/ai-hub-collaboration/blob/04ad5c7f0c76e5d051fffded513c916079a5b003/.ai/tasks/QWEN-REFINE-0101/GrayFace/G7/REVIEW.md) 已写回读回。该独立审查写回又触发 01:31:10.106Z synchronize，仅核对，未重验或重派。

真实授权范围内的“执行回执 → 即时接收 → 独立评估 → 原会话一次续修 → 新回执 → 独立结果交付”已完整实跑到续修终态。阶段按两轮边界停止，保留候选，整体还原仍未达成，不制造无收益续单。该真实例子验证流程，不证明所有事件可靠送达、跨入口原子互斥或首次新正式任务的自动派发；保持十分钟补漏与可核验去重。
