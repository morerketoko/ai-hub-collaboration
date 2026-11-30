# UPSTREAM REVIEW R2 — MC-MAID-VOICE-20261130-01

- 审查日期：2026-11-30（Asia/Shanghai）
- R2 基线：`178b9c65487801bf1329105733a1511e4e020967`
- R2 HEAD：`c2cea90fb1d49388e542f547b7db7b42d867bcc2`
- 审查对象：R2 `VOICE-REUSE-REPORT.md`、`RECEIPT.md`、`STATE.md`、`EVIDENCE-INDEX.md` 与 base..head Diff
- 复核边界：上游直接读取远端文件、commit 与 Diff；未直接访问 Windows 本机进程、配置、端口、脚本或游戏。运行态结论依赖 DSH 提供的本机命令与证据摘要。

## 1. 结论

**R2 PARTIAL — 统一启动自动化已由 DSH 报告充分覆盖到组件级；游戏内 STT/TTS 仍 UNKNOWN。**

R2 新增内容只修改了任务目录中的四份脱敏报告/状态/证据索引，没有把本机代理脚本、密钥、Voice URI、Player2 登录态或音频上传仓库，符合 CHECKPOINT 范围。

## 2. 逐项判断

| 项 | 上游判断 | 说明 |
|---|---|---|
| 统一 BAT + PS 入口 | PASS（依据 DSH 本机报告） | 五步编排、连续多次运行幂等、无重复进程 |
| TTS 9882 | PASS（依据 R1/R2 报告） | 目标代理监听与两种音色/翻译 HTTP 音频格式测试 |
| Player2 自动启动/复用 | PASS（依据 DSH 本机报告） | Player2 进程识别，未运行时启动、已运行时复用 |
| api.port 动态识别 | PASS（依据 DSH 本机报告） | 拒绝 stale 端口，等待当前监听端口 |
| 当前 STT 入口 4315 | PASS（当前现场路径） | Player2 自身持有 4315，GET / 返回 404；按当前版本无需转发 |
| 备用转发器/守护 | PARTIAL | 4315 被 Player2 自占，转发器在旁路 4316 测试；动态重读与守护重启有报告证据，但真实 4315 转发分支没有现场运行 |
| stt.json 启用 | PASS（依据 DSH 本机报告） | 备份后 enabled=true，原 headers 保留，URL 为 4315 |
| 游戏内 STT（按 X） | UNKNOWN | 未执行，需用户操作 |
| 游戏内 TTS 发声 | UNKNOWN | 未执行，需用户操作 |
| 旧实例/存档隔离 | PASS（依据 DSH 本机报告） | mtime 核对；上游未直接访问本机验证 |

## 3. 重要现场差异与风险

1. Player2 当前版本直接绑定 `0.0.0.0:4315`，因此本机 TLM 访问 127.0.0.1:4315 可达；但 `0.0.0.0` 表示服务也可能从局域网其他接口访问。该行为属于 Player2 自身配置，本任务没有修改防火墙。建议用户确认是否需要将 Player2 API 限制为仅本机访问；未确认前不擅自改动。
2. Player2 应用自身已有 Windows 登录自启动设置（注册表 Run / app state），不是 R2 创建；R2 的 BAT 统一入口不依赖该设置。用户若希望完全手动启动，需要在 Player2 自己的设置中另行关闭。
3. 转发器实际 4315 路径没有启动，因为 Player2 已持有该端口；旁路 4316 用于证明动态转发实现本身。不要将“4315 转发器正在监听”写成当前事实。
4. HTTP 404 只证明根路径有 HTTP 响应，不证明 STT 的 POST 业务请求或麦克风识别成功。

## 4. 下一步

用户只需在本机：
1. 双击 `启动-女仆语音环境.bat`，确认显示 Voice environment ready；
2. 启动 Minecraft 目标实例并进入测试世界；
3. 执行 `/tlm ai_chat reload`；
4. 按 X 做一次实际语音输入；
5. 与女仆对话，确认中文 TTS 是否播放。

用户未实际测试前，P2-8 与 V-9 继续 UNKNOWN。

**整体任务暂不验收完成；R2 自动化组件阶段可接受，等待游戏内端到端验证。**
