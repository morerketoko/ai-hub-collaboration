---
task_id: KH-SYNC-AGENT-1231
status: SUBMITTED
result: PASS
base_sha: b5955a667e9cfb5ea382cdab959a8cf5e11389d8
artifact_sha: 6df2d62f9f594c8f698e0f5b0aab8a34ca4bb541
artifact_branch: task/KH-SYNC-AGENT-1231
remote_head: 6df2d62f9f594c8f698e0f5b0aab8a34ca4bb541
branch: task/KH-SYNC-AGENT-1231
executor: codex
submitted_at: "2026-12-31T08:54:26+08:00"
changed:
  - .ai/tasks/KH-SYNC-AGENT-1231/
  - .ai/tasks/index.json
evidence:
  - "python -B test_agent.py --save exited 0 with 38 synthetic checks"
  - "CLI watcher with separate process and stop marker exited 0"
  - "Both crash failpoints recovered with unchanged file identity and one receipt commit"
artifacts:
  - agent.py
  - test_agent.py
  - RUNBOOK.md
  - results.json
sync:
  local_commit: 6df2d62f9f594c8f698e0f5b0aab8a34ca4bb541
  remote_push: "artifact verified by ls-remote and fetch"
workspace_state: "clean at artifact checkpoint"
not_done:
  - "Live transport, actual vault, real account permissions and original chat wake"
  - "Additional hidden PowerShell launcher smoke test rejected before execution"
open_questions:
  - "Independent review and explicit production approval required"
---

# 隔离原型执行回执

仅对 TASK 中三个隔离验收项提交执行端自测结果。未验收自身工作，未部署正式同步。

| 项目 | 结果 | 证据 |
|---|---|---|
| AC-1 | PASS | 两个本地裸仓、临时目录、真实 Git 引用和字节读回。results.json 保留私有包、公开任务、发现、目标及回执五时点 |
| AC-2 | PASS | 明确选择、重放、错执行端、依赖、过期、撤回、篡改、跨目录、冲突、进程锁、离线退避、重启及来源隔离见 38 项断言 |
| AC-3 | PASS | Windows 真实 CLI watch 子进程、once、inspect、stop、resume 均实测。安装、停用和回滚见 RUNBOOK.md。附加隐藏窗口启动方式未验，不计入已测能力 |

## 计时与恢复

单位毫秒。私有包引用读回至发现、发现至目标读回、目标读回至公开回执及全程依次为：

- 入站 464.764 / 2423.780 / 799.071 / 3687.615。
- 反向 713.058 / 2338.582 / 794.796 / 3846.436。

每向一个合成样本，轮询间隔 0.3 秒。无实际网络时延结论。after-write 在文件完成且尚无回执时退出 73，after-receipt 在回执已写而任务未终结时退出 74。两者各经两次重新进入，最终都只保留一篇笔记、一次回执变更，文件标识和修改时间不变。离线使用开关模拟。未选中样本未发出，导入内容未自动回传。

## 协作证据与剩余限制

发布 06e89c52596705415eaa7055ca2451e86789985c，领取 5567462647b55e22e3563e50495e97c59f0bc852，运行 c28bb73248dff163ab4a97ee844750a6a88c5f78。每步及成果提交均通过 precheck、history-scan 和远端回读。首次启动审批受阻，重新授权后由标准状态机启动成功。附加的隐藏启动和清理组合命令被自动审批拒绝，未执行，未绕过。实际测试的子进程均已退出，临时样本已清理。

未访问真实私有交接仓或笔记库，未发 PR 或触发聊天，不改现有发现、快照、账号及启动设置。真实用户身份、独立发布方与执行方、权限和可见性由生产适配器及独立验收另证。上游事件能力未独立实测。保留既有小时发现、每日快照及冻结写入口。生产范围、审批、接收目录和回执渠道待确认。
