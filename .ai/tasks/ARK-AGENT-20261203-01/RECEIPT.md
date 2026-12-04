# ARK-AGENT-20261203-01 · 静态分析交付回执

**SUBMITTED / 待 ChatGPT 独立审查**。已完成任务书要求的一个普通关卡离线纵向切片。没有解锁实机权限、证明自主通关或代替上游验收。

| 字段 | 固定值 |
|---|---|
| 仓库、唯一写入分支 | `morerketoko/ai-hub-collaboration` · `task/ARK-AGENT-20261203-01` |
| 分支基础、原始派单 | `0c803610e3194ab359fa7877750206950064fba0` → `bc8c2356343f057282cb861e2d8b1da4b7d270ed`（已核对父提交） |
| 执行基线 | `905df8032d6772a953d9a8ac6714b40bfde47da1`；READY / Codex，含生态补充和第 9 节；最初没有评审或回执 |
| claim、start（分别推送并远端回读） | `9c18701de2a8e9c2f9eb3fd63158e71d1a6ac9e0`、`67fad4714fc6d8d6146b945a2a6b1276bb726972` |
| 核心实现 | `05ac8f028dc06316b4271f0417671977592f2be9` |
| artifact_sha | `28afc8574f411a79fcdf2f7d8fcc512977f286c5`（含结构化草案、完整研究和最后的 12 项测试） |
| remote_head（写回执前的已验证远端） | `28afc8574f411a79fcdf2f7d8fcc512977f286c5`，非最终提交号；固定最终 HEAD 在外部交接中给出 |
| 环境 | Windows，CPython 3.12.0；可选 schema 验证用 `jsonschema 4.26.0`；未安装新依赖 |

## 验收映射

| 项目 | 直接证据 |
|---|---|
| AC-01 / 工具复用 | 已查 AI-Hub 23 项 Skills 注册表；复用检查点同步，不新建或修改 Skill。现有日常/控制器与离线分析隔离。 |
| AC-02、03 / 来源与证据 | 固定读取游戏数据及 MAA 实现、PRTS Wiki 页面与许可页脚、独立查看器入口；记录 Gacha.gg 未验证，不以替代站冒名。研究事实、推断、未核实项目和真机证据分开，见 `RESEARCH.md`。 |
| AC-04 / 六类 schema | `SCHEMA.md` 定义干员、敌人、地图、生成波次、观测战场和动作。严格区分静态初始参数与当前状态。可执行解析覆盖敌人/地图/生成；JSON Schema 描述干员、战场观测及无执行权的动作草案，并用合成记录校验。 |
| AC-05 / 可复现切片 | Kengxxiao 固定提交 `a4a8be6de10f69f96490c0d3e7282759b8b0941c` 的三个输入，各有路径、字节数、Git OID 和 SHA-256；CPU 离线重建与公共网络重建均成功。归一化 JSON（UTF-8/LF）SHA-256 `22b9eba946e520041a4627e6dc0204b4e678fbffde8aa41b74e28057a5e1e668`。 |
| AC-06 / 分析而非硬编码作业 | 普通 1-7：41 个脚本生成单位、6 种敌人、4 组路线。共有路标且可部署才提出 `(2,3)`；移除共用点时测试要求放弃该方案。输出片段、威胁、条件、确认和中止条件，不声称实机结算。 |
| AC-07 / 测试 | 下表给出真实运行；另从固定 Git 对象独立导出项目八个文件，在干净目录运行全部 12 项测试并从原始输入重建。 |
| AC-08、09 / 架构与安全 | `MVP.md` 列出静态知识、游戏机制、战术、视觉追踪、动作和闭环评估的职责与进入门槛。项目不含游戏写入、收集凭据、账号/截图、注入、绕过保护或调用模型的接口；可选联网只取固定公共数据。 |
| AC-10 / 范围与同步 | 本任务的 11 个成果文件已在 GitHub 固定 artifact 上逐一读取，文本字节和 blob OID 全部匹配；此回执为第 12 个文件。后续仅本分支正常推送和远端核对；不改 `main`、Planner、P0 或运行环境。 |

## 命令与结果

在 `projects/arknights-agent` 中：

- `python -B -m unittest -v` → **12/12，退出 0，无跳过**。非对称坐标、矩阵边界、地形与路线、条件生成、未知 ID/缺字段与真零、版本/难度、占用与禁部署格、分支候选变化、来源哈希及非执行型契约均有断言。
- `python -X utf8 -B stage.py` → 中文静态简报。`python -X utf8 -B stage.py --plan-json` → 3 条带条件的建议（阻挡、支援、技能），`authority=none`、`executable=false`。
- `python -X utf8 -B stage.py --raw <公共源文件临时目录>` → 退出 0，按长度与两种哈希重新构建，与内置切片一致；`--raw ... --plan-json` 从干净 Git 对象独立复测也成功。
- `python -X utf8 -B stage.py --fetch` → 退出 0，直接从固定公开修订重建；默认模式不联网。
- `git diff --check`、显式路径和敏感绝对路径/令牌检查通过。临时公开原始 JSON 与独立测试副本均已删除，不进入 Git；没有私人账号数据。

## 复用决定与限制

保留 Kengxxiao 结构事实、PRTS 人工复核和已有同步 Skill；借鉴 arknights-llm-agent 的感知/证据分类、MaaPilot 的冲突拒绝、arknights-mcp 的工具分界；arknights-skill 只作知识参考，MAA 只作未来受控作业执行参考。没有复制框架、接入第二控制器或把作者演示当独立验收。Gacha.gg 访问受限；PRTS 对六种名称仅交叉匹配五项。两者都不阻塞统一版本机器来源重建，但不能替第六项提供独立实机旁证。

[固定原型](https://github.com/morerketoko/ai-hub-collaboration/tree/28afc8574f411a79fcdf2f7d8fcc512977f286c5/projects/arknights-agent) · [固定研究、schema 与 MVP](https://github.com/morerketoko/ai-hub-collaboration/tree/28afc8574f411a79fcdf2f7d8fcc512977f286c5/.ai/tasks/ARK-AGENT-20261203-01) · [基线到成果 Diff](https://github.com/morerketoko/ai-hub-collaboration/compare/905df8032d6772a953d9a8ac6714b40bfde47da1...28afc8574f411a79fcdf2f7d8fcc512977f286c5)。下一步建议独立审查后使用未参与开发的普通关作静态盲测；这不是实机授权。
