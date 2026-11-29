# KL-INIT-01 执行报告（脱敏）

- 任务：部署可持续更新的本地优先学习实验室（独立私有项目 + 正常更新入口 + 实际作答回流）
- 结果：PASS（5 条验收全部有实测证据；2 项如实标注的"非自动"）
- 私有项目：`morerketoko/knowledge-lab`（private，默认与运行分支均为 `lab-live`）
- 固定提交：`e6faa28ca2600ae0faa5e6c4cf310d322dad7af6`（内容层 `f2295d1`，初始 `d4b1767`）

## 1. 落地形态

```
knowledge-lab/            # 站点根，file:// 直接打开，无 CDN / 无请求 / 无端口
├── index.html app.js style.css   # seed 原样复用
├── content/lab-content.json      # 受信任题库源（questions[] + wrong_sources[]）
├── content/cards.json            # 11 张卡片候选（仅来源关联，非 KG 对象）
├── content.js                    # 由 JSON 生成（JSON.stringify 赋值，不 eval）
├── tools/build-content.mjs       # 校验 + 生成
├── tools/collect-attempts.mjs    # 导出文件 → records/attempts.jsonl，按 id 幂等
├── launcher/Start-Lab.ps1        # 检查更新 → 生成内容 → 回收作答 → 打开站点
├── Start-Lab.cmd                 # 双击入口
└── records/                      # 真实作答台账（空，等待本机真实作答）
```

源码、内容、记录三者物理分离；上游只改 `content/` 与代码，`records/` 只由本机回流写入。

## 2. 验收证据摘要

| 编号 | 结论 | 关键证据 |
|---|---|---|
| AC-1 | PASS | 新建 private 仓（同名不存在，未覆盖任何既有仓）；`lab-live` 为首个提交分支并设为默认；远端树 16 blobs，全新 clone 16/16 SHA256 一致；无 main、无强推 |
| AC-2 | PASS | 真实 Chrome（隔离 profile）打开：6 题 + 2 条错题来源；答对/答错反馈正确；刷新后 2 条作答仍在，含用时 3239/1531 ms、信心 4/3、思路、正确性；一键导出 12 字段；比例实验 18%/5% 显示 12.38%；速算 10 题；页面 0 报错 |
| AC-3 | PASS | 全部题目来自已验收入库的 3 篇私有源笔记，未重写题面、未二次研究；6 题答案逐题与源笔记解析对齐（−1.4583、6.25、12.38%、20%、12.5%、48）；2 条原始错误以 wrong_sources 独立保留，原始选择不进入正式题；卡片 11 张仅关联，未标已作答 |
| AC-4 | PASS | 启动即检查更新并快进（d4b1767→f2295d1）；上游一次受控内容变更（revision 1→2）后本地 2 条历史仍在；离线（不可达远端）2.2s 内回退到本地现有版本；回流首次 added=2，重放 duplicate=2，同 id 改内容 conflict=1 且原记录未被覆盖 |
| AC-5 | PASS | 一条日常入口（桌面快捷方式 / Start-Lab.cmd）；固定代码与内容 SHA；自动回流成立范围已写明（见第 4 节） |

## 3. 关键设计取舍

1. **不重造门禁**：沿用 `taskctl` + `precheck` + `history-scan`。`start` 首次因依赖任务目录不在同一工作树而 `E_DEP`（三个依赖各自独立分支、从未合并），改用"物化任务根"（仓库外临时目录，内含依赖 TASK.md 原文）复跑同一校验通过；未在 allowed_scope 外提交任何文件。
2. **测试与真实隔离**：浏览器验证使用独立 `--user-data-dir` 与临时下载目录；回流去重/冲突测试在仓库副本上执行；真实 `records/attempts.jsonl` 保持 0 行，未用测试数据填充。
3. **更新不丢历史**：更新只走 `merge --ff-only`；分叉/失败保留当前版本并写本地日志，不强推、不 reset；站点只改 `content.js`，不动 localStorage 键名。
4. **内容安全边界**：`content.js` 只能由 JSON 生成；页面用 `textContent` 渲染；`content/` 不接受任意 JS。

## 4. 自动程度（如实）

- 自动：启动更新检查、内容生成、导出文件按 id 去重合并、`-Collect -Push` 时提交并推送 `lab-live`。
- 不自动：浏览器下载仍需一次点击（网页不能静默写工作目录）；启动器不常驻、无定时器、无端口、无云端部署。
- 因此"实际作答回流"= **一键导出 + 启动器回收 + 显式推送**，不是静默后台同步。

## 5. 边界与已知限制

- 题库仅覆盖资料分析与数量关系的比例类考点，无申论/综合应用能力题（源库本就 0 篇）。
- 卡片 11 张仍是普通 Markdown 候选，未导入 Knowledge Garden，不含成绩/复习历史/调度。
- 本地存储与站点路径绑定：移动实验室目录会导致历史不可见（可用导出文件恢复）。
- 未做：跨设备同步、公开访问、旧 HTML 迁移、旧数据库导入。
- 旧 HTML 与其云密钥完全未沿用、未执行、未访问；密钥轮换由用户自行处理。

## 6. 待上游决策

1. 是否将 11 张卡片候选导入 Knowledge Garden（需单独授权与 KG 写入门禁）。
2. 真实作答积累后，是否需要把 `records/` 回流并入统一学习证据视图。
