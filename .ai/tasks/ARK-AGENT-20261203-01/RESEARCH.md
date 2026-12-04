# 静态关卡数据与工具审查 · 2026-12-04

目标是理解一个普通关卡，不是重写 MAA，也不是把检索攻略或运行既有作业当成自主解题。本次没有访问账号、运行第三方控制器或安装 Skill。

## 注册表与复用

已查本机 AI-Hub `skills/_registry.json`（23 项，SHA-256 `245ab829352c92840a597a65d1aa84050a4e2b8badd1920b488957ce989a194a`）。没有专门的方舟关卡归一化条目。复用 `github-checkpoint-sync` 的定向推送与回读流程；本机另有 `arknights-daily`，其账号调度与本任务无关，不读取养成笔记、不运行。Python 标准库足以处理三份索引/关卡数据；没有新建全局 Skill。P0 与 Planner 的已提交工作不重复实现。

## 来源比较（区分访问成功与能证明什么）

| 来源 | 直接核验 / 更新和字段稳定性 | 使用决定与限制 |
|---|---|---|
| [Kengxxiao/ArknightsGameData 固定 CN 快照](https://github.com/Kengxxiao/ArknightsGameData/tree/a4a8be6de10f69f96490c0d3e7282759b8b0941c/zh_CN/gamedata) | 读取 Git 对象、普通关索引、地图和敌库。GitHub 当前快照提交于 12-03；地图文件最近两次变更返回 2026-09-04 `cc5bf84b…`、04-08 `a24a8ad1…`。四月样本同为 7 行 11 列，含 `WALK`、`STORY` 枚举。这只是一次跨版本抽查，不是固定发布周期或完整兼容承诺。 | **主输入**。未发现仓库级 SPDX 授权；公开下载不等于可批量再发行。只提交关卡 ID、数值、必要地形/路标等最小事实，不提交整表、图片、敌人文案或游戏资产。仓库不是游戏官方运行时。 |
| [PRTS Wiki 1-7 暴君](https://prts.wiki/w/1-7_暴君) | HTTP 200，页面版本 ID `454766`，标题与五种敌人名称交叉吻合。页面同时讨论普通与突袭。第六种 `持盾刀兵` 的精确名称未在该次页面文本匹配，不拿 Wiki 为该项背书。更新随 Wiki 修订，无法保证与当前数据包同日。 | **人工核对**，不抓取文章/配图。页面页脚标示 CC BY-NC-SA 4.0，不推定其等于游戏资产许可。最终生成数统计来自固定机器数据，不是 Wiki 目测或实机击杀。 |
| [任务所称 Gacha.gg](https://gacha.gg/) | 域名及候选关卡路径返回 HTTP 403；候选子域 TLS 未建立。未确认官方关卡 URL、地图字段、许可、版本或更新周期。未绕过访问限制。 | **不作为数据依据**。不要把其他站点改名为 Gacha.gg。 |
| [独立替代可视化入口](https://awedtan.github.io/stage-viewer/) / [Awedtan 源码](https://github.com/Awedtan/stage-viewer/tree/11b18075e615b0b394b1a9ee52d82113424450ac) | HTTP 200，网页标题 EYESOFPRIESTESS，仓库 homepage 与网址一致；仓库元数据最近 push 2025-08-16，未返回 SPDX。未验证浏览器中成功渲染本关。 | **人工备选**，不引入依赖，不用可视化页面去修补缺失值，不宣称它是 Gacha.gg。 |
| [MAA C++ 实现](https://github.com/MaaAssistantArknights/MaaAssistantArknights/blob/53852593c6b1931cb5fae3abf5c9c5a804da05ff/src/MaaCore/Task/Miscellaneous/BattleProcessTask.cpp) | 仓库 AGPL-3.0；审查了同一提交下 `CopilotTask::set_params/parse_copilot_filename`、`BattleProcessTask::do_action` 等路径；`test` 指向独立 MaaTestSet 子模块。所看提交日期 12-03。 | **执行参考，不复制代码、不链接、不启动**。可消费已知作业不等于能自主求解未知图。其作业契约与游戏数据表不是同一 schema；本项目输出绝不是 MAA 作业。 |

## 生态补充的独立抽查

检查了候选仓库当前默认分支、固定提交、许可元数据、代表性源码和测试/证据入口。以下是静态阅读，未执行任何第三方测试或检验其宣传的视频。提交日期只描述所读版本，不是维护 SLA。

| 候选 / 所读修订 | 可验证的实现与证据强度 | 复用决定 |
|---|---|---|
| [arknights-llm-agent](https://github.com/axdvgnjzxcvbnml/arknights-llm-agent/tree/1d74cec9db612befaf1d015e7878c69be68f0058) · 09-29 · MIT | `agent/decision_loop.py` 有 `PerceptionFrame`、感知/知识接口；`tests/test_agent.py` 有模拟状态、输出校验与置信度测试。README 同时提及 mock、真机并包含视频链接；未核定视频中是否为未见关卡、是否有人接管。 | **借鉴**分层证据和动作契约；不引入训练、端到端代理和执行层。 |
| [MaaPilot](https://github.com/mansicer/MaaPilot/tree/3db57f44ad03d14d1f09b7718668461cc321ae66) · 12-01 · AGPL-3.0 | `maapilot/policy.py` 路由命令；`tests/test_confirm.py` 覆盖日常正在运行或标记未清时拒绝。是权限协调证据，非战术推理基准。 | **借鉴**冲突时放弃执行；不复制调度器，避免再造控制器。 |
| [arknights-mcp](https://github.com/Yum0Rin/arknights-mcp/tree/45dfdb1cb7b274ed868ecf572f2ea8e87c866ae2) · 11-16 · 无已核实 SPDX | `arknights_mcp.py` 有回调、连接、ADB 与截图等接口；`docs/FINDINGS.md` 是作者说明，不是独立实机测试结果。检查到工具与日常脚本，未核实可重复的未知关卡通关测试。 | **只参考**工具读写分类；不安装 MCP、不复制源码、不开放设备控制面。 |
| [arknights-skill](https://github.com/morandot/arknights-skill/tree/f4e58989b7a5d34fd8e9e03226658cc5164c1b89) · 11-01 · MIT | `arknights-skill/SKILL.md` 是知识/工作流入口；`tests/test_memory.py` 验证档案/记忆结构，不是实时战斗验证。 | **保留作人工参考**；不重复安装，不读取玩家档案。 |
| MAA（上表） | 实际作业解析/操作实现比空接口更强，但没有在本任务中运行；其测试仓存在不证明本关成功。 | **未来可选的唯一受控执行出口之一**，需通过独立 P0 集成审批；本轮不使用。 |

## 版本、完整性及已知缺口

三份原始响应的路径、长度、SHA-256、Git blob OID 均在 `projects/arknights-agent/data/source-lock.json`。以 `main_01-07` 精确索引，不按显示代码 `1-7` 模糊选择（普通与突袭共用显示代码、同指一份关卡文件）。关卡内 `levelId`/`mapId` 为 null，通过索引 `Obt/Main/level_main_01-07` 加固定路径关联。仅处理普通关条件；不把 `FOUR_STAR` 修饰应用于普通敌人。

地图矩阵所有 77 个格子都满足此文件的索引规律 `(height-1-display_row)*width+col`；路线端点和地形也核对一致。实际图形有上下对称性，故另设非对称测试，不能用左右截图猜屏幕坐标。敌人 `m_defined=false` 即未知，不把 `m_value` 默认值当真。生成单位、来源时间、推断的堵口和真实击杀是四种不同证据。所有项目均未在本轮提供经本执行端独立验证的未知图自主通关成绩。
