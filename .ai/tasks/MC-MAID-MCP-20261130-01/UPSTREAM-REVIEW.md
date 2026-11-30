# 上游审查 R1 — MCP CLI 路线阶段性接受（PARTIAL）

固定交付 c04e59c17a381d236f39339df9a1fe0140dd9596；对照提交 bf227313dc6d0ec205acc6fb6b1d603ff8098351，1 commit / 4 files 均在本任务目录。已读报告、STATE、证据索引和 mcp-cli/mcp_cli.mjs。远端记录可验证，不代表上游亲自运行游戏或确认本机配置。报告/STATE 的结束时间晚于用户本轮查收消息时间，现场时间线请下次按真实证据更正，不据此伪造运行时长。

接受执行端实测所支持的 TEST 级结果：MCP1/2 版本/启动有哈希与日志；MCP3 两个高权限闸门拒绝；MCP5/6/7 结构化读取、移动/停止/导航/单会话行为有证；MCP8 PARTIAL，仅一格建造和校验，不等于原理图导入或完整建筑；MCP9 只读女仆实体共存有证，不等于女仆建造；MCP10 仅玩家背包保护证据；MCP11 部署自报；MCP4 BLOCKED，豆包 Desktop STDIO 未建立。SAFE1/2 与 EVD1 按下游证据及差异路径接受限定范围，非本机独立验证。报告称容器内容归还，但有不可还原树木/树叶及自动战斗痕迹，不能宣称所有世界变更已回滚。后续禁止在用户游玩的 UX 世界做破坏性实测，另建可丢弃的临时世界。CLI 通用输出正则仅弱脱敏，异常 stderr 也可含私密内容；不上传原输出。CLI 每次新连接，异步 job 的 start/poll/cancel 必须在同一会话真实核对，不能据旧 job ID 盲操作；不得扩大工具组或权限。

## 上游决定与下一步
CLI 是满足低干扰目标的可用备选，本阶段不强求原生连接器、不抢占桌面，不另开一次测试。接续 MC-MAID-UX-SCHEM-20261130-01 的第二阶段，用现有 CLI 在独立 TEST 临时世界做结构化验证；运行前确认实例身份、loopback/鉴权、play 工具集、paused=false；必要 GUI 和 WorldEdit/Forgematica 正常操作由用户在场完成，不为自动化开启 commands/worldWrite/UI 权限。若确有原生连接器入口且用户希望接入，可按报告参数卡核对实际 node.exe 与 npx-cli.js（不能直接将 JS 文件当可执行文件），以已有路径新增单项；非必要不阻塞 CLI。真实连接器 tools/list + get_status 之前仍 BLOCKED。保留现有产物和测试记录，不改 TARGET/SRC/正式存档。
